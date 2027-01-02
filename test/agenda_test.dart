import 'package:flutter_test/flutter_test.dart';
import 'package:dailyplan/agenda.dart';
import 'package:dailyplan/store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late Store store;
  final day = DateTime(2026, 12, 28);
  final task = Agenda(date: day, title: 'Praktikum', start: 480, end: 540);
  setUp(() async {
    store = await Store.open(path: inMemoryDatabasePath);
  });
  tearDown(() async => store.db.close());
  test('Jam bersambung tidak bentrok', () {
    expect(task.overlaps(task.change({'start': 540, 'finish': 580})), false);
  });
  test('Tolak waktu terbalik dan nama kosong', () {
    for (final fields in [
      {'finish': 400},
      {'title': ' '},
      {'start': -1},
      {'reminder': 3},
      {'priority': 10},
    ]) {
      expect(() => task.change(fields).validate(), throwsA(isA<String>()));
    }
  });
  test('Rutinitas lintas tahun hanya hari kerja', () {
    final list = task.repeat({1, 2, 3, 4, 5}, shift(day, 6));
    expect(list.length, 5);
    expect(keyOf(list.last.date), '2027-01-01');
  });
  test('Hari tertentu dan seri identik', () {
    final list = task.repeat({2, 3}, shift(day, 6));
    expect(list.length, 2);
    expect(list.first.series, list.last.series);
  });
  test('Konflik membatalkan seluruh transaksi', () async {
    await store.save([
      task.change({'day': keyOf(shift(day, 2))}),
    ]);
    await expectLater(
      store.save(task.repeat({1, 2, 3}, shift(day, 3))),
      throwsA(isA<String>()),
    );
    expect(await store.between(day, shift(day, 6)), hasLength(1));
  });
  test('CRUD dan barang bawaan', () async {
    await store.save([task]);
    final saved = (await store.between(day, day)).single;
    await store.save([
      saved.change({'title': 'Lab', 'items': '{"Buku":true}'}),
    ]);
    final result = (await store.between(day, day)).single;
    expect(result.title, 'Lab');
    expect(result.items['Buku'], isTrue);
    await store.remove(saved, false);
    expect(await store.between(day, day), isEmpty);
  });
  test('Hapus sisa seri mempertahankan riwayat', () async {
    await store.save(task.repeat({1, 2, 3}, shift(day, 3)));
    await store.remove((await store.between(day, shift(day, 2)))[1], true);
    expect(await store.between(day, shift(day, 6)), hasLength(1));
  });
  test('Terlewat wajib menyebutkan alasan', () {
    expect(() => task.change({'status': 2}).validate(), throwsA(isA<String>()));
  });
  test('Refleksi tidak berpindah hari', () async {
    await store.journal(day, ['A', 'B', 'C']);
    expect((await store.readJournal(day)).first, 'A');
    expect((await store.readJournal(shift(day, 1))).first, '');
    await store.journal(day, ['', '', '']);
    expect((await store.readJournal(day)).first, '');
  });
  test('API hari libur tersimpan setelah permintaan pertama', () async {
    int calls = 0;
    final client = MockClient((r) async {
      calls++;
      return Response(
        '[{"holiday_date":"2026-1-1","is_national_holiday":true,"holiday_name":"Tahun Baru"}]',
        200,
      );
    });
    await store.holidays(2026, client: client);
    expect(
      (await store.holidays(2026, client: client))['2026-01-01'],
      'Tahun Baru',
    );
    expect(calls, 1);
  });
  test('Gangguan API tidak menghalangi agenda', () async {
    expect(
      await store.holidays(
        2027,
        client: MockClient((_) async => Response('', 500)),
      ),
      isEmpty,
    );
    await store.save([task]);
    expect(await store.between(day, day), hasLength(1));
  });
}
