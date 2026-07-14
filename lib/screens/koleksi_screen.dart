// ============================================================
// SCREEN 5: Koleksi Screen
// Widget: AppBar, ListView.separated, Card, ListTile, Chip
// List Data: Semua buku dengan status 'Tersedia'
// ============================================================

import 'package:flutter/material.dart';
import '../models/buku_model.dart';
import 'detail_buku_screen.dart';

class KoleksiScreen extends StatelessWidget {
  const KoleksiScreen({super.key});

  static const Color _primary = Color(0xFF2E4057);

  List<Buku> get _tersedia =>
      daftarBuku.where((b) => b.status == 'Tersedia').toList();

  List<Buku> get _dipinjam =>
      daftarBuku.where((b) => b.status == 'Dipinjam').toList();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F0),
        appBar: AppBar(
          title: const Text('Koleksi Buku 📖',
              style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: '✅ Tersedia'),
              Tab(text: '🔴 Dipinjam'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(context, _tersedia),
            _buildList(context, _dipinjam),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Buku> list) {
    if (list.isEmpty) {
      return const Center(
          child: Text('Tidak ada buku',
              style: TextStyle(color: Colors.grey)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final buku = list[index];
        final tersedia = buku.status == 'Tersedia';
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 2,
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => DetailBukuScreen(buku: buku)),
            ),
            leading: Container(
              width: 52,
              height: 64,
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                  child: Text(buku.emoji,
                      style: const TextStyle(fontSize: 28))),
            ),
            title: Text(buku.judul,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(buku.penulis,
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 4),
                Chip(
                  label: Text(buku.status,
                      style: TextStyle(
                          fontSize: 10,
                          color: tersedia ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold)),
                  backgroundColor: tersedia
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  padding: EdgeInsets.zero,
                  labelPadding:
                      const EdgeInsets.symmetric(horizontal: 6),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
            trailing:
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ),
        );
      },
    );
  }
}