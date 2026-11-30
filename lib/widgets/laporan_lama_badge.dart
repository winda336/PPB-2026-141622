import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/item_model.dart';

/// Penanda untuk barang di pos yang sudah lebih dari 14 hari tanpa pembaruan.
/// Tidak menampilkan apa-apa kalau barangnya belum tergolong lama.
class LaporanLamaBadge extends StatelessWidget {
  final ItemModel item;
  const LaporanLamaBadge({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    if (!item.isLaporanLama) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule, size: 14, color: scheme.onTertiaryContainer),
          const SizedBox(width: 4),
          Text(
            'Lebih dari ${AppConst.batasHariLaporanLama} hari',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: scheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
