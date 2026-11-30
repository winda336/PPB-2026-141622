import 'dart:convert';
import 'package:flutter/material.dart';

/// Menampilkan foto laporan. Mendukung:
///  - kosong/null  -> placeholder
///  - data:image/...;base64,...  -> Image.memory
///  - http(s)://...  -> Image.network
class ItemPhoto extends StatelessWidget {
  const ItemPhoto({super.key, required this.fotoUrl, this.fit = BoxFit.cover});
  final String? fotoUrl;
  final BoxFit fit;

  Widget _placeholder() => Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(Icons.image_outlined, size: 32, color: Colors.grey),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final url = fotoUrl;
    if (url == null || url.isEmpty) return _placeholder();

    if (url.startsWith('data:')) {
      try {
        final bytes = base64Decode(url.substring(url.indexOf(',') + 1));
        return Image.memory(
          bytes,
          fit: fit,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }
}