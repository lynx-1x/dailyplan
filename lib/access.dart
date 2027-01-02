import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Access {
  static const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const key = 'daily.credentials.v2';
  Future<bool> exists() => storage.containsKey(key: key);
  Future<List<int>> derive(String pin, List<int> salt) async {
    final hash = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 120000,
      bits: 256,
    ).deriveKey(secretKey: SecretKey(utf8.encode(pin)), nonce: salt);
    return hash.extractBytes();
  }

  Future<String> enter(String name, String pin) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) throw 'Gunakan PIN enam angka.';
    final value = await storage.read(key: key);
    if (value == null) {
      if (name.trim().length < 2 || name.trim().length > 32)
        throw 'Nama harus terdiri dari 2–32 karakter.';
      final rng = Random.secure();
      final salt = List.generate(16, (_) => rng.nextInt(256));
      final digest = await derive(pin, salt);
      await storage.write(
        key: key,
        value: jsonEncode({'name': name.trim(), 'salt': salt, 'hash': digest}),
      );
      return name.trim();
    }
    final data = jsonDecode(value);
    int wait = (data['until'] ?? 0) - DateTime.now().millisecondsSinceEpoch;
    if (wait > 0) throw 'Coba lagi dalam ${(wait / 1000).ceil()} detik.';
    final digest = await derive(pin, List<int>.from(data['salt']));
    int difference = 0;
    for (int i = 0; i < digest.length; i++) {
      difference |= digest[i] ^ (data['hash'][i] as int);
    }
    if (difference != 0) {
      final attempts = (data['attempts'] ?? 0) + 1;
      data['attempts'] = attempts;
      if (attempts >= 5)
        data['until'] = DateTime.now().millisecondsSinceEpoch + 60000;
      await storage.write(key: key, value: jsonEncode(data));
      throw attempts >= 5
          ? 'Tunggu satu menit sebelum mencoba lagi.'
          : 'PIN belum sesuai.';
    }
    data.remove('attempts');
    data.remove('until');
    await storage.write(key: key, value: jsonEncode(data));
    return data['name'];
  }
}
