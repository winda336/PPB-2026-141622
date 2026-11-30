import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/item_model.dart';
import '../../services/auth_service.dart';
import '../../services/item_repository.dart';

/// Halaman Profil: identitas akun, ringkasan laporan milik sendiri,
/// info aplikasi, dan tombol keluar (dengan konfirmasi).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.repository});
  final ItemRepository? repository;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final Stream<List<ItemModel>> _stream =
      (widget.repository ?? ItemRepository()).watchItems();

  Future<void> _konfirmasiKeluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu akan keluar dari akun ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ya == true) await AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '-';
    final nama = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : (email.contains('@') ? email.split('@').first : 'Pengguna');
    final inisial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                inisial,
                style: text.headlineLarge
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(nama, style: text.titleLarge)),
          Center(
            child: Text(email,
                style: text.bodyMedium?.copyWith(color: scheme.outline)),
          ),
          const SizedBox(height: 24),

          // Ringkasan laporan milik akun ini
          StreamBuilder<List<ItemModel>>(
            stream: _stream,
            builder: (context, snap) {
              final uid = user?.uid;
              final milikku = (snap.data ?? const <ItemModel>[])
                  .where((i) => uid != null && i.idPelapor == uid)
                  .toList();
              final siap = snap.hasData;
              String angka(int n) => siap ? '$n' : '-';
              final selesai = milikku.where((i) => i.isSelesai).length;
              return Row(
                children: [
                  _Stat(label: 'Laporan dibuat', nilai: angka(milikku.length)),
                  const SizedBox(width: 8),
                  _Stat(
                      label: 'Aktif',
                      nilai: angka(milikku.length - selesai)),
                  const SizedBox(width: 8),
                  _Stat(label: 'Selesai', nilai: angka(selesai)),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: _konfirmasiKeluar,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error),
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.nilai});
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(nilai, style: text.headlineSmall),
              const SizedBox(height: 2),
              Text(label,
                  style: text.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}