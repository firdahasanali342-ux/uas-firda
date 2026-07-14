// ============================================================
// SCREEN 6: Pinjam Screen - FORM Peminjaman Buku
// #6 Widget Form  +  #5 Local Storage (SQLite)
// Widget: Form, TextFormField, DropdownButtonFormField,
//         ElevatedButton, OutlinedButton
// Data hasil form DISIMPAN PERMANEN ke SQLite (DbService),
// dan bisa dilihat kembali di layar Riwayat.
// ============================================================

import 'package:flutter/material.dart';
import '../models/peminjaman_model.dart';
import '../services/db_service.dart';
import 'riwayat_screen.dart';

class PinjamScreen extends StatefulWidget {
  const PinjamScreen({super.key});

  @override
  State<PinjamScreen> createState() => _PinjamScreenState();
}

class _PinjamScreenState extends State<PinjamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _judulController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedDurasi = '7 Hari';
  bool _isLoading = false;

  static const Color _primary = Color(0xFF2E4057);

  final List<String> _durasiOptions = [
    '3 Hari', '7 Hari', '14 Hari', '30 Hari'
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _judulController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('\u26a0\ufe0f Lengkapi semua data peminjaman!'),
            backgroundColor: Colors.red),
      );
      return;
    }
    setState(() => _isLoading = true);

    // ── #5 SIMPAN KE SQLITE ──
    try {
      final data = Peminjaman(
        nama: _namaController.text.trim(),
        nim: _nimController.text.trim(),
        judul: _judulController.text.trim(),
        durasi: _selectedDurasi,
        catatan: _notesController.text.trim(),
        tanggal: DateTime.now().toIso8601String(),
      );
      await DbService.instance.tambahPeminjaman(data);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal menyimpan ke database: $e'),
              backgroundColor: Colors.red),
        );
      }
      return;
    }

    setState(() => _isLoading = false);
    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('\u2705 Permohonan Tersimpan!'),
          content: Text(
              'Peminjaman buku "${_judulController.text}" atas nama ${_namaController.text} berhasil disimpan ke database (SQLite).'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _reset();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RiwayatScreen()),
                );
              },
              child: const Text('Lihat Riwayat'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: _primary, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context);
                _reset();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _namaController.clear();
    _nimController.clear();
    _judulController.clear();
    _notesController.clear();
    setState(() => _selectedDurasi = '7 Hari');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        title: const Text('Form Peminjaman \ud83d\udccb',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Riwayat Peminjaman',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatScreen()),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Data Peminjam ──────────────────────────────
              _sectionCard('\ud83d\udc64 Data Peminjam', [
                _label('Nama Lengkap *'),
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _deco('Masukkan nama lengkap', Icons.person),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                _label('NIM / ID Anggota *'),
                TextFormField(
                  controller: _nimController,
                  keyboardType: TextInputType.number,
                  decoration:
                      _deco('Contoh: 20210001', Icons.badge),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'NIM wajib diisi' : null,
                ),
              ]),
              const SizedBox(height: 14),

              // ── Data Buku ─────────────────────────────────
              _sectionCard('\ud83d\udcda Data Buku', [
                _label('Judul Buku yang Dipinjam *'),
                TextFormField(
                  controller: _judulController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _deco('Masukkan judul buku', Icons.menu_book),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Judul buku wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                _label('Durasi Peminjaman *'),
                DropdownButtonFormField<String>(
                  value: _selectedDurasi,
                  decoration: _deco('Pilih durasi', Icons.timer),
                  items: _durasiOptions
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedDurasi = v!),
                ),
                const SizedBox(height: 12),
                _label('Catatan (opsional)'),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: _deco(
                      'Contoh: kondisi buku, permintaan khusus...',
                      Icons.note_alt),
                ),
              ]),
              const SizedBox(height: 24),

              // ── Tombol ───────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.save),
                  label: Text(
                    _isLoading ? 'Menyimpan...' : 'Simpan Peminjaman',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primary,
                    side: const BorderSide(color: _primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset Form'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primary)),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87)),
      );

  InputDecoration _deco(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        prefixIcon: Icon(icon, color: _primary, size: 20),
        filled: true,
        fillColor: const Color(0xFFF5F5F0),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFD0D0D0))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      );
}
