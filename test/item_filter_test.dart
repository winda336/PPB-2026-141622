import 'package:flutter_test/flutter_test.dart';
import 'package:campus_lost_found/core/constants.dart';
import 'package:campus_lost_found/core/item_filter.dart';
import 'package:campus_lost_found/models/item_model.dart';

ItemModel buat({
  required String id,
  required String nama,
  String tipe = AppConst.tipeDitemukan,
  String kategori = 'Dompet',
  String fakultas = 'FTI',
  String? idPos = 'pos1',
  String status = AppConst.statusAktif,
  int umurHari = 0,
}) {
  final t = DateTime.now().subtract(Duration(days: umurHari));
  return ItemModel(
    id: id,
    tipe: tipe,
    nama: nama,
    kategori: kategori,
    fakultas: fakultas,
    tanggalKejadian: t,
    catatanTambahan: '',
    idPos: idPos,
    namaPos: idPos == null ? null : 'Pos $idPos',
    status: status,
    idPelapor: 'u1',
    namaPelapor: 'Tester',
    createdAt: t,
    diperbaruiPada: t,
  );
}

void main() {
  final data = [
    buat(id: '1', nama: 'Dompet Kulit Hitam', umurHari: 20),
    buat(id: '2', nama: 'Kunci Motor', kategori: 'Kunci', fakultas: 'FEB', idPos: 'pos2', umurHari: 3),
    buat(id: '3', nama: 'Tas Biru', tipe: AppConst.tipeHilang, kategori: 'Tas', idPos: null),
    buat(id: '4', nama: 'Dompet Lama Selesai', status: AppConst.statusSelesai, umurHari: 30),
  ];

  group('Pencarian', () {
    test('kata kunci cocok (tidak peka huruf besar/kecil)', () {
      final r = const ItemFilter(keyword: 'dOmPeT').apply(data);
      expect(r.map((e) => e.id), ['1', '4']);
    });

    test('kata kunci tidak ada -> kosong', () {
      expect(const ItemFilter(keyword: 'zzz').apply(data), isEmpty);
    });

    test('kata kunci kosong -> semua', () {
      expect(const ItemFilter().apply(data).length, 4);
    });
  });

  group('Filter', () {
    test('jenis', () {
      final r = const ItemFilter(tipe: AppConst.tipeHilang).apply(data);
      expect(r.map((e) => e.id), ['3']);
    });

    test('kategori + fakultas', () {
      final r = const ItemFilter(kategori: 'Kunci', fakultas: 'FEB').apply(data);
      expect(r.map((e) => e.id), ['2']);
    });

    test('pos satpam', () {
      final r = const ItemFilter(idPos: 'pos2').apply(data);
      expect(r.map((e) => e.id), ['2']);
    });

    test('gabungan kata kunci + filter', () {
      final r = const ItemFilter(keyword: 'dompet', idPos: 'pos1').apply(data);
      expect(r.map((e) => e.id), ['1', '4']);
    });

    test('copyWith(null) menghapus filter', () {
      final f = const ItemFilter(kategori: 'Tas').copyWith(kategori: null);
      expect(f.kategori, isNull);
      expect(f.activeCount, 0);
    });
  });

  group('Laporan lama', () {
    test('> batas hari dan belum selesai -> lama', () {
      expect(data[0].isLaporanLama, isTrue);
    });
    test('di bawah batas -> bukan lama', () {
      expect(data[1].isLaporanLama, isFalse);
    });
    test('sudah selesai -> bukan lama', () {
      expect(data[3].isLaporanLama, isFalse);
    });
    test('filter hanyaLama', () {
      final r = const ItemFilter(hanyaLama: true).apply(data);
      expect(r.map((e) => e.id), ['1']);
    });
  });
}
