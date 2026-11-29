import '../models/item_model.dart';

const Object _unset = Object();

/// Menyimpan kata kunci + semua filter, dan tahu cara menyaring daftar barang.
/// Murni Dart (tanpa UI) supaya gampang diuji.
class ItemFilter {
  final String keyword;
  final String? tipe; // AppConst.tipeHilang / AppConst.tipeDitemukan
  final String? kategori;
  final String? fakultas;
  final String? idPos;
  final bool hanyaLama; // hanya laporan lama (> 14 hari)

  const ItemFilter({
    this.keyword = '',
    this.tipe,
    this.kategori,
    this.fakultas,
    this.idPos,
    this.hanyaLama = false,
  });

  /// Jumlah filter aktif (kata kunci tidak dihitung).
  int get activeCount =>
      (tipe != null ? 1 : 0) +
      (kategori != null ? 1 : 0) +
      (fakultas != null ? 1 : 0) +
      (idPos != null ? 1 : 0) +
      (hanyaLama ? 1 : 0);

  bool get isActive => keyword.trim().isNotEmpty || activeCount > 0;

  /// Untuk mengosongkan field nullable, kirim `null` secara eksplisit.
  ItemFilter copyWith({
    String? keyword,
    Object? tipe = _unset,
    Object? kategori = _unset,
    Object? fakultas = _unset,
    Object? idPos = _unset,
    bool? hanyaLama,
  }) {
    return ItemFilter(
      keyword: keyword ?? this.keyword,
      tipe: identical(tipe, _unset) ? this.tipe : tipe as String?,
      kategori: identical(kategori, _unset) ? this.kategori : kategori as String?,
      fakultas: identical(fakultas, _unset) ? this.fakultas : fakultas as String?,
      idPos: identical(idPos, _unset) ? this.idPos : idPos as String?,
      hanyaLama: hanyaLama ?? this.hanyaLama,
    );
  }

  bool _cocokKataKunci(ItemModel i) {
    final k = keyword.trim().toLowerCase();
    if (k.isEmpty) return true;
    return i.nama.toLowerCase().contains(k) ||
        i.kategori.toLowerCase().contains(k) ||
        i.catatanTambahan.toLowerCase().contains(k) ||
        i.fakultas.toLowerCase().contains(k) ||
        (i.namaPos ?? '').toLowerCase().contains(k);
  }

  bool matches(ItemModel i) {
    if (!_cocokKataKunci(i)) return false;
    if (tipe != null && i.tipe != tipe) return false;
    if (kategori != null && i.kategori != kategori) return false;
    if (fakultas != null && i.fakultas != fakultas) return false;
    if (idPos != null && i.idPos != idPos) return false;
    if (hanyaLama && !i.isLaporanLama) return false;
    return true;
  }

  List<ItemModel> apply(List<ItemModel> items) =>
      items.where(matches).toList();
}
