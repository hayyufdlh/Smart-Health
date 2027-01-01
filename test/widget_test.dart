import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:posyanduku/database/database_helper.dart';
import 'package:posyanduku/models/kegiatan_model.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUp(() async {
    await DatabaseHelper.instance.close();
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
  });

  test('Kegiatan toMap dan fromMap mempertahankan data', () {
    final kegiatan = Kegiatan(
      id: 7,
      namaKegiatan: 'Imunisasi Balita',
      jenisKegiatan: 'Imunisasi',
      lokasi: 'Posyandu Mawar',
      penanggungJawab: 'Siti',
      tanggal: '2026-12-24',
      waktu: '09:30',
      keterangan: 'Bawa buku KIA',
    );

    final hasil = Kegiatan.fromMap(kegiatan.toMap());

    expect(hasil.id, 7);
    expect(hasil.namaKegiatan, 'Imunisasi Balita');
    expect(hasil.jenisKegiatan, 'Imunisasi');
    expect(hasil.lokasi, 'Posyandu Mawar');
    expect(hasil.penanggungJawab, 'Siti');
    expect(hasil.tanggal, '2026-12-24');
    expect(hasil.waktu, '09:30');
    expect(hasil.keterangan, 'Bawa buku KIA');
  });

  test('Database mendukung create, read, update, dan delete', () async {
    await DatabaseHelper.instance.close();
    final db = await DatabaseHelper.instance.database;
    await db.delete('kegiatan');

    final kegiatan = Kegiatan(
      namaKegiatan: 'Pemeriksaan Lansia',
      jenisKegiatan: 'Posyandu Lansia',
      lokasi: 'Balai Desa',
      penanggungJawab: 'Budi',
      tanggal: '2026-12-25',
      waktu: '08:00',
    );

    final id = await DatabaseHelper.instance.tambahKegiatan(kegiatan);
    expect(id, greaterThan(0));

    var daftar = await DatabaseHelper.instance.getSemuaKegiatan();
    expect(daftar, hasLength(1));
    expect(daftar.first.namaKegiatan, 'Pemeriksaan Lansia');

    final diperbarui = Kegiatan(
      id: id,
      namaKegiatan: 'Pemeriksaan Lansia Bulanan',
      jenisKegiatan: 'Posyandu Lansia',
      lokasi: 'Puskesmas',
      penanggungJawab: 'Dewi',
      tanggal: '2026-12-26',
      waktu: '10:00',
      keterangan: 'Diubah',
    );

    await DatabaseHelper.instance.updateKegiatan(diperbarui);
    daftar = await DatabaseHelper.instance.getSemuaKegiatan();
    expect(daftar.first.namaKegiatan, 'Pemeriksaan Lansia Bulanan');
    expect(daftar.first.lokasi, 'Puskesmas');

    await DatabaseHelper.instance.hapusKegiatan(id);
    daftar = await DatabaseHelper.instance.getSemuaKegiatan();
    expect(daftar, isEmpty);
  });
}
