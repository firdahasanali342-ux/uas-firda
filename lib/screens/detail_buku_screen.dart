// ============================================================
// SCREEN 4: Detail Buku Screen
// Widget: SliverAppBar, NestedScrollView, Card, Row, Column,
//         Icon, Text, ElevatedButton, Divider
// Navigation: Dibuka dari Home/Koleksi via Navigator.push
// ============================================================

import 'package:flutter/material.dart';
import '../models/buku_model.dart';

class DetailBukuScreen extends StatefulWidget {
  final Buku buku;
  const DetailBukuScreen({super.key, required this.buku});

  @override
  State<DetailBukuScreen> createState() => _DetailBukuScreenState();
}

class _DetailBukuScreenState extends State<DetailBukuScreen> {
  bool _isBookmarked = false;
  static const Color _primary = Color(0xFF2E4057);

  @override
  Widget build(BuildContext context) {
    final buku = widget.buku;
    final tersedia = buku.status == 'Tersedia';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(
                  _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: _isBookmarked ? Colors.amber : Colors.white,
                ),
                onPressed: () {
                  setState(() => _isBookmarked = !_isBookmarked);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(_isBookmarked
                        ? '"${buku.judul}" ditambahkan ke koleksi!'
                        : 'Dihapus dari koleksi'),
                    duration: const Duration(seconds: 1),
                  ));
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2E4057), Color(0xFF048A81)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    Text(buku.emoji, style: const TextStyle(fontSize: 80)),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        buku.judul,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(buku.penulis,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info cepat
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _infoCol(Icons.star, '${buku.rating}', 'Rating',
                              Colors.amber),
                          _divV(),
                          _infoCol(Icons.menu_book, '${buku.jumlahHalaman}',
                              'Halaman', _primary),
                          _divV(),
                          _infoCol(Icons.calendar_today, '${buku.tahunTerbit}',
                              'Terbit', _primary),
                          _divV(),
                          _infoCol(
                            tersedia
                                ? Icons.check_circle
                                : Icons.cancel,
                            buku.status,
                            'Status',
                            tersedia ? Colors.green : Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kategori chip
                  Row(
                    children: [
                      Chip(
                        label: Text(buku.kategori,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        backgroundColor: _primary,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Deskripsi
                  const Text('📝 Deskripsi',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(buku.deskripsi,
                      style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.5)),
                  const SizedBox(height: 24),

                  // Tombol pinjam
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            tersedia ? _primary : Colors.grey.shade400,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: tersedia
                          ? () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('✅ Berhasil Dipinjam!'),
                                  content: Text(
                                      '"${buku.judul}" berhasil dipinjam. Kembalikan dalam 7 hari.'),
                                  actions: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: _primary,
                                          foregroundColor: Colors.white),
                                      onPressed: () =>
                                          Navigator.pop(context),
                                      child: const Text('OK'),
                                    )
                                  ],
                                ),
                              );
                            }
                          : null,
                      icon: Icon(
                          tersedia ? Icons.library_add : Icons.block),
                      label: Text(
                        tersedia ? 'Pinjam Buku Ini' : 'Sedang Dipinjam',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCol(IconData icon, String val, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(val,
            style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }

  Widget _divV() =>
      Container(width: 1, height: 44, color: Colors.grey.shade200);
}