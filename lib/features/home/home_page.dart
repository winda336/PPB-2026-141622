import 'package:flutter/material.dart';
import '../../core/item_filter.dart';
import '../../models/item_model.dart';
import '../../services/item_repository.dart';
import '../../widgets/item_card.dart';
import '../../widgets/search_filter_bar.dart';
import '../../widgets/state_views.dart';
import '../detail/item_detail_page.dart';

/// Beranda: daftar laporan hilang & ditemukan dari Firestore.
/// Pencarian + filter (jenis, kategori, fakultas, pos, laporan lama)
/// ditangani oleh [ItemFilter] dan [SearchFilterBar].
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.repository});
  final ItemRepository? repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Stream<List<ItemModel>> _stream =
      (widget.repository ?? ItemRepository()).watchItems();

  ItemFilter _filter = const ItemFilter();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: StreamBuilder<List<ItemModel>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(error: snap.error!);
          if (!snap.hasData) return const LoadingView();

          // Yang sudah selesai tidak tampil di beranda.
          // Laporan lama (> 14 hari) tetap tampil, diberi penanda di kartu.
          final semua = snap.data!.where((i) => !i.isSelesai).toList();
          final hasil = _filter.apply(semua);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SearchFilterBar(
                  filter: _filter,
                  allItems: semua,
                  onChanged: (f) => setState(() => _filter = f),
                ),
              ),
              if (_filter.isActive)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${hasil.length} laporan ditemukan',
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                ),
              const SizedBox(height: 4),
              Expanded(
                child: hasil.isEmpty
                    ? const EmptyView(
                        message: 'Belum ada laporan yang cocok.')
                    : ListView.builder(
                        itemCount: hasil.length,
                        itemBuilder: (_, i) => ItemCard(
                          item: hasil[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ItemDetailPage(item: hasil[i]),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}