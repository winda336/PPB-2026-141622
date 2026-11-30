import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

/// Operasi untuk halaman Laporan Saya (laporan milik pengguna sendiri).
class LaporanSayaService {
  LaporanSayaService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  /// Semua laporan buatan [uid], terbaru di atas.
  /// Diurutkan di aplikasi (bukan di query) supaya tidak butuh index baru.
  Stream<List<ItemModel>> watchLaporanSaya(String uid) {
    return _db
        .collection('items')
        .where('idPelapor', isEqualTo: uid)
        .snapshots()
        .map((s) {
      final list = s.docs.map(ItemModel.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Edit laporan hilang milik sendiri (hanya selama status masih aktif).
  Future<void> editHilang({
    required String itemId,
    required String nama,
    required String kategori,
    required String fakultas,
    required DateTime tanggalKejadian,
    required String catatanTambahan,
  }) {
    return _db.collection('items').doc(itemId).update({
      'nama': nama.trim(),
      'kategori': kategori,
      'fakultas': fakultas,
      'tanggalKejadian': Timestamp.fromDate(tanggalKejadian),
      'catatanTambahan': catatanTambahan.trim(),
      'diperbaruiPada': FieldValue.serverTimestamp(),
    });
  }

  /// Tandai laporan hilang sebagai selesai / sudah ditemukan.
  /// Dokumen TIDAK dihapus, hanya status yang berubah.
  Future<void> tandaiSelesai(String itemId) {
    return _db.collection('items').doc(itemId).update({
      'status': 'selesai',
      'diperbaruiPada': FieldValue.serverTimestamp(),
    });
  }

  /// Hapus laporan hilang milik sendiri.
  Future<void> hapus(String itemId) {
    return _db.collection('items').doc(itemId).delete();
  }
}