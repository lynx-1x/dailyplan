import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'access.dart';
import 'agenda.dart';
import 'planner.dart';
import 'reminders.dart';
import 'store.dart';
part 'dashboard.dart';
part 'editor.dart';

const forest = Color(0xff104E46),
    lime = Color(0xffCEFA83),
    coral = Color(0xffFFAC82);
const gap = SizedBox(height: 16);
String dateLabel(DateTime d, [String pattern = 'EEEE, d MMMM']) =>
    DateFormat(pattern, 'id_ID').format(d);
TextStyle type(double size, [Color? color]) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w700,
  color: color,
  letterSpacing: -.4,
);
void message(BuildContext c, Object error) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          error is String ? error : 'Ada kendala penyimpanan. Coba lagi.',
        ),
      ),
    );
}

Future<void> guard(BuildContext c, Future<void> Function() fn) async {
  try {
    await fn();
  } catch (e) {
    if (c.mounted) message(c, e);
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DailyPlan());
}

class DailyPlan extends StatefulWidget {
  const DailyPlan({super.key});
  @override
  State<DailyPlan> createState() => _App();
}

class _App extends State<DailyPlan> {
  Planner? active;
  bool dark = false;
  Future<void> login(String name) async {
    final db = await Store.open();
    final planner = Planner(db, name, Reminders());
    final mode = await db.get('theme');
    await planner.start();
    if (!mounted) {
      planner.dispose();
      return;
    }
    setState(() {
      dark = mode == 'dark';
      active = planner;
    });
  }

  void logout() {
    final old = active;
    setState(() => active = null);
    old?.dispose();
  }

  ThemeData theme(Brightness b) {
    final colors = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: b,
    ).copyWith(primary: b == Brightness.dark ? lime : forest);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: b == Brightness.dark
          ? const Color(0xff101C1C)
          : const Color(0xffF5F6F1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 54),
          textStyle: type(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'DailyPlan+',
    locale: const Locale('id', 'ID'),
    supportedLocales: const [Locale('id', 'ID')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: active == null
        ? Gate(login)
        : Dashboard(active!, logout, (v) {
            setState(() => dark = v);
            unawaited(active!.db.put('theme', v ? 'dark' : 'light'));
          }),
  );
}

class Gate extends StatefulWidget {
  final Future<void> Function(String) login;
  const Gate(this.login, {super.key});
  @override
  State<Gate> createState() => _Gate();
}

class _Gate extends State<Gate> {
  final auth = Access(),
      name = TextEditingController(),
      pin = TextEditingController(),
      confirm = TextEditingController();
  bool? exists;
  bool busy = false, failed = false;
  @override
  void initState() {
    super.initState();
    check();
  }

  Future<void> check() async {
    try {
      final v = await auth.exists();
      if (mounted) setState(() => exists = v);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    name.dispose();
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    setState(() => busy = true);
    await guard(context, () async {
      if (exists == false && confirm.text != pin.text)
        throw 'Kedua PIN harus sama.';
      final n = await auth.enter(name.text, pin.text);
      if (mounted) {
        pin.clear();
        confirm.clear();
        setState(() => exists = true);
        await widget.login(n);
      }
    });
    if (mounted) setState(() => busy = false);
  }

  Widget secret(TextEditingController ctrl, String label) => TextField(
    controller: ctrl,
    obscureText: true,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(6),
    ],
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock_outline_rounded),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: forest,
                    borderRadius: BorderRadius.circular(34),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.event_available_rounded,
                        color: lime,
                        size: 56,
                      ),
                      gap,
                      Text('DailyPlan+', style: type(38, Colors.white)),
                      const Text(
                        'Atur waktu, sisakan ruang untuk diri sendiri.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                if (exists == null) ...[
                  if (failed)
                    TextButton(
                      onPressed: check,
                      child: const Text('Buka ulang penyimpanan aman'),
                    )
                  else
                    const LinearProgressIndicator(),
                ] else ...[
                  Text(
                    exists!
                        ? 'Selamat datang kembali'
                        : 'Buat profil di perangkat ini',
                    style: type(23),
                  ),
                  gap,
                  if (!exists!) ...[
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Nama panggilan',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    gap,
                  ],
                  secret(pin, 'PIN 6 angka'),
                  gap,
                  if (!exists!) ...[secret(confirm, 'Ulangi PIN'), gap],
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(
                      busy
                          ? 'Sebentar…'
                          : exists!
                          ? 'Masuk'
                          : 'Mulai merencanakan',
                    ),
                  ),
                  gap,
                  const Text(
                    'Satu profil lokal. Agenda tersimpan di ponsel ini. Simpan PIN dengan baik karena tidak ada pemulihan lewat email.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
