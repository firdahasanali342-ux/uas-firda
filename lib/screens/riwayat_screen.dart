// ============================================================
// SCREEN: Riwayat Peminjaman  (#5 Local Storage - SQLite READ)
// Menampilkan data peminjaman yang tersimpan PERMANEN di SQLite.
// Bukti persistensi: data tetap ada walau app ditutup & dibuka lagi.
// Widget: FutureBuilder, ListView.builder, Card, Dismissible.
// ============================================================

import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/peminjaman_model.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  static const Color _primary = Color(0xFF2E4057);
  late Future<List<Peminjaman>> _future;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  void _muat() {
    setState(() => _future = DbService.instance.semuaPeminjaman());
  }

  Future<void> _hapus(int id) async {
    await DbService.instance.hapusPeminjaman(id);
    _muat();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data peminjaman dihapus dari database')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _muat,
          ),
        ],
      ),
      body: FutureBuilder<List<Peminjaman>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _pesan('\u26a0\ufe0f Gagal membaca database',
                '${snapshot.error}');
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return _pesan('\ud83d\udcc2 Belum ada data',
                'Ajukan peminjaman lewat tab "Pinjam", datanya akan tersimpan di sini.');
          }
          return Column(
            children: [
              Container(
                width: double.infinity,
                color: _primary.withOpacity(0.08),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text(
                  '\ud83d\udcbe ${list.length} data tersimpan permanen di SQLite',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold, color: _primary),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  itemBuilder: (context, i) => _kartu(list[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kartu(Peminjaman p) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              backgroundColor: _primary,
              child: Icon(Icons.menu_book, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.judul,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('${p.nama}  \u00b7  ${p.nim}',
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _chip(Icons.timer, p.durasi),
                      _chip(Icons.event, p.tanggal.split('T').first),
                    ],
                  ),
                  if (p.catatan.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Catatan: ${p.catatan}',
                        style: const TextStyle(
                            fontSize: 12, fontStyle: FontStyle.italic)),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: p.id == null ? null : () => _hapus(p.id!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: _primary),
            const SizedBox(width: 4),
            Text(text,
                style: const TextStyle(fontSize: 11, color: _primary)),
          ],
        ),
      );

  Widget _pesan(String judul, String sub) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(judul,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(sub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
}
