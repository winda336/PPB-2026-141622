import 'package:flutter/material.dart';

/// Tampilan kosong yang dipakai bersama (hasil pencarian, daftar kosong, dll).
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String? keterangan;
  final String? labelTombol;
  final VoidCallback? onTombol;

  const EmptyState({
    super.key,
    this.icon = Icons.search_off,
    required this.judul,
    this.keterangan,
    this.labelTombol,
    this.onTombol,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(judul, style: text.titleMedium, textAlign: TextAlign.center),
            if (keterangan != null) ...[
              const SizedBox(height: 4),
              Text(keterangan!,
                  style: text.bodyMedium, textAlign: TextAlign.center),
            ],
            if (labelTombol != null && onTombol != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onTombol, child: Text(labelTombol!)),
            ],
          ],
        ),
      ),
    );
  }
}
