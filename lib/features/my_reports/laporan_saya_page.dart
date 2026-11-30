import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/utils.dart';
import '../../models/item_model.dart';
import '../../services/laporan_saya_service.dart';
import '../../widgets/item_photo.dart';
import '../../widgets/status_chip.dart';
import '../detail/item_detail_page.dart';
import 'edit_laporan_hilang_page.dart';

/// Halaman Laporan Saya: semua laporan buatan pengguna + statusnya.
/// Laporan HILANG bisa diedit, ditandai selesai, dan dihapus.
class LaporanSayaPage extends StatefulWidget {
  const LaporanSayaPage({super.key, this.service});
  final LaporanSayaService? service;

  @override
  State<LaporanSayaPage> createState() => _LaporanSayaPageState();
}

class _LaporanSayaPageState extends State<LaporanSayaPage> {
  late final LaporanSayaService _service =
      widget.service ?? LaporanSayaService();
  Stream<List<ItemModel>>? _stream;
  String _filter = 'semua'; // semua | aktif | selesai

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) _stream = _service.watchLaporanSaya(uid);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<bool> _konfirmasi(String judul, String isi, String tombol) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tombol),
          ),
        ],
      ),
    );
    return ya == true;
  }

  Future<void> _edit(ItemModel item) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditLaporanHilangPage(item: item)),
    );
    if (berhasil == true) _snack('Perubahan disimpan.');
  }

  Future<void> _tandaiSelesai(ItemModel item) async {
    final ya = await _konfirmasi(
      'Tandai sudah ditemukan?',
      'Laporan "${item.nama}" akan ditandai selesai dan tidak bisa diedit lagi.',
      'Ya, sudah ditemukan',
    );
    if (!ya) return;
    try {
      await _service.tandaiSelesai(item.id);
      _snack('Laporan ditandai selesai.');
    } catch (e) {
      _snack('Gagal menandai selesai: $e');
    }
  }

  Future<void> _hapus(ItemModel item) async {
    final ya = await _konfirmasi(
      'Hapus laporan?',
      'Laporan "${item.nama}" akan dihapus permanen.',
      'Hapus',
    );
    if (!ya) return;
    try {
      await _service.hapus(item.id);
      _snack('Laporan dihapus.');
    } catch (e) {
      _snack('Gagal menghapus: $e');
    }
  }

  List<ItemModel> _saring(List<ItemModel> semua) {
    switch (_filter) {
      case 'aktif':
        return semua.where((i) => !i.isSelesai).toList();
      case 'selesai':
        return semua.where((i) => i.isSelesai).toList();
      default:
        return semua;
    }
  }

  Widget _filterChip(String nilai, String label) => ChoiceChip(
        label: Text(label),
        selected: _filter == nilai,
        onSelected: (_) => setState(() => _filter = nilai),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Saya')),
      body: _stream == null
          ? const Center(child: Text('Kamu harus login dulu.'))
          : StreamBuilder<List<ItemModel>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Gagal memuat: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final semua = snap.data!;
                final tampil = _saring(semua);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        children: [
                          _filterChip('semua', 'Semua (${semua.length})'),
                          const SizedBox(width: 8),
                          _filterChip('aktif', 'Aktif'),
                          const SizedBox(width: 8),
                          _filterChip('selesai', 'Selesai'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: tampil.isEmpty
                          ? Center(
                              child: Text(
                                semua.isEmpty
                                    ? 'Kamu belum membuat laporan.'
                                    : 'Tidak ada laporan di filter ini.',
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 16),
                              itemCount: tampil.length,
                              itemBuilder: (context, i) {
                                final item = tampil[i];
                                return _LaporanCard(
                                  item: item,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ItemDetailPage(item: item),
                                    ),
                                  ),
                                  onEdit: () => _edit(item),
                                  onSelesai: () => _tandaiSelesai(item),
                                  onHapus: () => _hapus(item),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _LaporanCard extends StatelessWidget {
  const _LaporanCard({
    required this.item,
    required this.onTap,
    required this.onEdit,
    required this.onSelesai,
    required this.onHapus,
  });
  final ItemModel item;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onSelesai;
  final VoidCallback onHapus;

  /// Penjelasan status dalam kalimat.
  String get _keteranganStatus {
    if (item.isHilang) {
      return item.isSelesai ? 'Sudah ditemukan' : 'Belum ditemukan';
    }
    return item.isSelesai
        ? 'Sudah diserahkan'
        : 'Dititipkan di ${item.namaPos ?? '-'}';
  }

  @override
  Widget build(BuildContext context) {
    final jenis = item.isHilang ? 'Barang hilang' : 'Barang temuan';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: ItemPhoto(fotoUrl: item.fotoUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(item: item),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('$jenis | ${item.fakultas}',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      '$_keteranganStatus | ${waktuRelatif(item.createdAt)}',
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Menu aksi: hanya untuk laporan HILANG milik sendiri.
              if (item.isHilang)
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'selesai') onSelesai();
                    if (v == 'hapus') onHapus();
                  },
                  itemBuilder: (_) => [
                    if (!item.isSelesai)
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    if (!item.isSelesai)
                      const PopupMenuItem(
                          value: 'selesai',
                          child: Text('Tandai sudah ditemukan')),
                    const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}