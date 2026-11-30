import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../models/item_model.dart';
import '../../services/laporan_saya_service.dart';

/// Edit laporan barang HILANG milik sendiri.
class EditLaporanHilangPage extends StatefulWidget {
  const EditLaporanHilangPage({super.key, required this.item, this.service});
  final ItemModel item;
  final LaporanSayaService? service;

  @override
  State<EditLaporanHilangPage> createState() => _EditLaporanHilangPageState();
}

class _EditLaporanHilangPageState extends State<EditLaporanHilangPage> {
  final _formKey = GlobalKey<FormState>();
  late final LaporanSayaService _service =
      widget.service ?? LaporanSayaService();
  late final TextEditingController _namaC;
  late final TextEditingController _catatanC;
  String? _kategori;
  String? _fakultas;
  late DateTime _tanggal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _namaC = TextEditingController(text: i.nama);
    _catatanC = TextEditingController(text: i.catatanTambahan);
    _kategori = AppConst.kategori.contains(i.kategori) ? i.kategori : null;
    _fakultas = AppConst.fakultas.contains(i.fakultas) ? i.fakultas : null;
    _tanggal = i.tanggalKejadian.isAfter(DateTime.now())
        ? DateTime.now()
        : i.tanggalKejadian;
  }

  @override
  void dispose() {
    _namaC.dispose();
    _catatanC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _service.editHilang(
        itemId: widget.item.id,
        nama: _namaC.text,
        kategori: _kategori!,
        fakultas: _fakultas!,
        tanggalKejadian: _tanggal,
        catatanTambahan: _catatanC.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan perubahan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit laporan hilang')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaC,
              decoration: const InputDecoration(labelText: 'Nama barang'),
              validator: (v) {
                final n = v?.trim().length ?? 0;
                return (n < 2 || n > 120) ? 'Isi 2-120 karakter' : null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final k in AppConst.kategori)
                  DropdownMenuItem(value: k, child: Text(k)),
              ],
              onChanged: (v) => setState(() => _kategori = v),
              validator: (v) => v == null ? 'Pilih kategori' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _fakultas,
              decoration: const InputDecoration(labelText: 'Lokasi hilang'),
              items: [
                for (final f in AppConst.fakultas)
                  DropdownMenuItem(value: f, child: Text(f)),
              ],
              onChanged: (v) => setState(() => _fakultas = v),
              validator: (v) => v == null ? 'Pilih fakultas' : null,
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal kejadian',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(formatTanggal(_tanggal)),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _catatanC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan tambahan (detail lokasi)',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v?.length ?? 0) > 1000 ? 'Maksimal 1000 karakter' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _simpan,
              child: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}