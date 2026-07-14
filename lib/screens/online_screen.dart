// ============================================================
// SCREEN: Online  (#7 REST API  &  #10 Security API Call)
// Tab 1: REST API      -> cari buku dari Open Library (internet)
// Tab 2: Security API  -> panggil API pakai header Bearer token
// Widget: TabBar, TextField, ListView.builder, FutureBuilder pattern.
// ============================================================

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class OnlineScreen extends StatelessWidget {
  const OnlineScreen({super.key});

  static const Color _primary = Color(0xFF2E4057);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F0),
        appBar: AppBar(
          title: const Text('Online / API',
              style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.cloud_download), text: 'REST API'),
              Tab(icon: Icon(Icons.lock), text: 'Secure API'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _RestTab(),
            _SecureTab(),
          ],
        ),
      ),
    );
  }
}

// ── TAB 1: REST API (Open Library) ─────────────────────────
class _RestTab extends StatefulWidget {
  const _RestTab();
  @override
  State<_RestTab> createState() => _RestTabState();
}

class _RestTabState extends State<_RestTab> {
  static const Color _primary = Color(0xFF2E4057);
  final _controller = TextEditingController(text: 'Harry Potter');
  bool _loading = false;
  String? _error;
  List<BukuOnline> _hasil = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _cari() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.cariBuku(_controller.text.trim());
      if (mounted) setState(() => _hasil = data);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _cari(),
                  decoration: InputDecoration(
                    hintText: 'Cari buku di internet...',
                    prefixIcon: const Icon(Icons.search, color: _primary),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _loading ? null : _cari,
                  child: const Icon(Icons.arrow_forward),
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Sumber: Open Library REST API (openlibrary.org)',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Builder(
            builder: (context) {
              if (_loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_error != null) {
                return _info('\u26a0\ufe0f $_error\n\nPastikan ada koneksi internet.');
              }
              if (_hasil.isEmpty) {
                return _info('Ketik judul lalu tekan tombol cari.');
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _hasil.length,
                itemBuilder: (context, i) {
                  final b = _hasil[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: _primary,
                        child: Icon(Icons.book, color: Colors.white, size: 18),
                      ),
                      title: Text(b.judul,
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${b.penulis}${b.tahun != null ? '  \u00b7  ${b.tahun}' : ''}'),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _info(String text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey)),
        ),
      );
}

// ── TAB 2: Security API Call ───────────────────────────────
class _SecureTab extends StatefulWidget {
  const _SecureTab();
  @override
  State<_SecureTab> createState() => _SecureTabState();
}

class _SecureTabState extends State<_SecureTab> {
  static const Color _primary = Color(0xFF2E4057);
  bool _loading = false;
  HasilApiAman? _hasil;

  Future<void> _panggil({required bool pakaiToken}) async {
    setState(() => _loading = true);
    try {
      final r = await ApiService.panggilApiAman(pakaiToken: pakaiToken);
      if (mounted) setState(() => _hasil = r);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('\ud83d\udd10 Security API Call',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text(
                      'Memanggil endpoint terproteksi (httpbin.org/bearer) memakai header Authorization: Bearer <token>. Tanpa token akan ditolak (401), dengan token akan diterima (200).',
                      style: TextStyle(fontSize: 12, color: Colors.black87)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _loading ? null : () => _panggil(pakaiToken: false),
              icon: const Icon(Icons.lock_open),
              label: const Text('Panggil TANPA Token (401)'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _loading ? null : () => _panggil(pakaiToken: true),
              icon: const Icon(Icons.verified_user),
              label: const Text('Panggil DENGAN Token (200)'),
            ),
          ),
          const SizedBox(height: 20),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (!_loading && _hasil != null) _hasilCard(_hasil!),
        ],
      ),
    );
  }

  Widget _hasilCard(HasilApiAman r) {
    final ok = r.berhasil;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ok ? Icons.check_circle : Icons.cancel,
                    color: ok ? Colors.green : Colors.red),
                const SizedBox(width: 8),
                Text('HTTP ${r.statusCode}  ${ok ? '(Authorized)' : '(Unauthorized)'}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ok ? Colors.green : Colors.red)),
              ],
            ),
            if (r.token != null) ...[
              const SizedBox(height: 8),
              Text('Token dikirim: ${r.token}',
                  style: const TextStyle(fontSize: 12)),
            ],
            const SizedBox(height: 8),
            const Text('Respons server:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                r.body.isEmpty ? '(kosong)' : r.body,
                style: const TextStyle(
                    color: Color(0xFF9CDCFE),
                    fontFamily: 'monospace',
                    fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
