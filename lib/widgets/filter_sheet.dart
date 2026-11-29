import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/item_filter.dart';
import '../models/item_model.dart';

/// Membuka panel filter. Mengembalikan filter baru, atau null kalau ditutup
/// tanpa menekan "Terapkan".
/// Pilihan kategori / fakultas / pos diambil dari data yang ada, jadi tidak
/// perlu daftar tetap.
Future<ItemFilter?> showFilterSheet(
  BuildContext context, {
  required ItemFilter current,
  required List<ItemModel> allItems,
}) {
  return showModalBottomSheet<ItemFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _FilterSheet(current: current, allItems: allItems),
  );
}

class _FilterSheet extends StatefulWidget {
  final ItemFilter current;
  final List<ItemModel> allItems;
  const _FilterSheet({required this.current, required this.allItems});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ItemFilter _f = widget.current;

  List<String> get _kategori => (widget.allItems
          .map((e) => e.kategori)
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList()
        ..sort());

  List<String> get _fakultas => (widget.allItems
          .map((e) => e.fakultas)
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList()
        ..sort());

  /// idPos -> namaPos
  Map<String, String> get _pos {
    final m = <String, String>{};
    for (final i in widget.allItems) {
      if (i.idPos != null && i.idPos!.isNotEmpty) {
        m[i.idPos!] = i.namaPos ?? i.idPos!;
      }
    }
    return m;
  }

  Widget _grup<T>({
    required String judul,
    required Map<T, String> opsi,
    required T? terpilih,
    required void Function(T?) onPilih,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: opsi.entries.map((e) {
              final aktif = terpilih == e.key;
              return ChoiceChip(
                label: Text(e.value),
                selected: aktif,
                // tap lagi pada pilihan yang aktif = hapus filter
                onSelected: (_) => onPilih(aktif ? null : e.key),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = _pos;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter laporan',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    _grup<String>(
                      judul: 'Jenis laporan',
                      opsi: const {
                        AppConst.tipeHilang: 'Hilang',
                        AppConst.tipeDitemukan: 'Ditemukan',
                      },
                      terpilih: _f.tipe,
                      onPilih: (v) => setState(() => _f = _f.copyWith(tipe: v)),
                    ),
                    if (_kategori.isNotEmpty)
                      _grup<String>(
                        judul: 'Kategori',
                        opsi: {for (final k in _kategori) k: k},
                        terpilih: _f.kategori,
                        onPilih: (v) =>
                            setState(() => _f = _f.copyWith(kategori: v)),
                      ),
                    if (_fakultas.isNotEmpty)
                      _grup<String>(
                        judul: 'Fakultas',
                        opsi: {for (final k in _fakultas) k: k},
                        terpilih: _f.fakultas,
                        onPilih: (v) =>
                            setState(() => _f = _f.copyWith(fakultas: v)),
                      ),
                    if (pos.isNotEmpty)
                      _grup<String>(
                        judul: 'Pos satpam',
                        opsi: pos,
                        terpilih: _f.idPos,
                        onPilih: (v) =>
                            setState(() => _f = _f.copyWith(idPos: v)),
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                          'Hanya laporan lama (> ${AppConst.batasHariLaporanLama} hari)'),
                      value: _f.hanyaLama,
                      onChanged: (v) =>
                          setState(() => _f = _f.copyWith(hanyaLama: v)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _f = ItemFilter(
                            keyword: _f.keyword, // kata kunci dipertahankan
                          )),
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, _f),
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
