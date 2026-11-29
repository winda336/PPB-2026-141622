import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/item_filter.dart';
import '../models/item_model.dart';
import 'filter_sheet.dart';

/// Kolom pencarian + tombol filter + chip filter yang sedang aktif.
/// Dipakai di Beranda. Dikendalikan dari luar lewat [filter] dan [onChanged].
class SearchFilterBar extends StatefulWidget {
  final ItemFilter filter;
  final List<ItemModel> allItems; // sumber pilihan kategori/fakultas/pos
  final ValueChanged<ItemFilter> onChanged;

  const SearchFilterBar({
    super.key,
    required this.filter,
    required this.allItems,
    required this.onChanged,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  late final TextEditingController _c =
      TextEditingController(text: widget.filter.keyword);

  @override
  void didUpdateWidget(covariant SearchFilterBar old) {
    super.didUpdateWidget(old);
    // sinkron kalau filter di-reset dari luar
    if (widget.filter.keyword != _c.text) {
      _c.text = widget.filter.keyword;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _bukaFilter() async {
    final hasil = await showFilterSheet(
      context,
      current: widget.filter,
      allItems: widget.allItems,
    );
    if (hasil != null) widget.onChanged(hasil);
  }

  List<Widget> _chipAktif() {
    final f = widget.filter;
    final pos = {
      for (final i in widget.allItems)
        if (i.idPos != null) i.idPos!: i.namaPos ?? i.idPos!,
    };

    Widget chip(String label, ItemFilter Function() hapus) => InputChip(
          label: Text(label),
          onDeleted: () => widget.onChanged(hapus()),
        );

    return [
      if (f.tipe != null)
        chip(f.tipe == AppConst.tipeHilang ? 'Hilang' : 'Ditemukan',
            () => f.copyWith(tipe: null)),
      if (f.kategori != null)
        chip(f.kategori!, () => f.copyWith(kategori: null)),
      if (f.fakultas != null)
        chip(f.fakultas!, () => f.copyWith(fakultas: null)),
      if (f.idPos != null)
        chip(pos[f.idPos] ?? 'Pos', () => f.copyWith(idPos: null)),
      if (f.hanyaLama)
        chip('Laporan lama', () => f.copyWith(hanyaLama: false)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.filter;
    final chips = _chipAktif();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _c,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari nama barang, kategori, atau pos',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _c.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _c.clear();
                            widget.onChanged(f.copyWith(keyword: ''));
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
                onChanged: (v) => widget.onChanged(f.copyWith(keyword: v)),
              ),
            ),
            const SizedBox(width: 8),
            Badge(
              isLabelVisible: f.activeCount > 0,
              label: Text('${f.activeCount}'),
              child: IconButton.filledTonal(
                tooltip: 'Filter',
                icon: const Icon(Icons.tune),
                onPressed: _bukaFilter,
              ),
            ),
          ],
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 0, children: chips),
        ],
      ],
    );
  }
}
