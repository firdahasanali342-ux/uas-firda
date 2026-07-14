// ============================================================
// SCREEN 7: Kamera Screen  (#8 Camera: Picture + Video)
// Foto: image_picker.pickImage -> Image.memory (cross-platform)
// Video: image_picker.pickVideo -> video_player (VideoPlayer)
//
// CROSS-PLATFORM:
//  - Foto pakai bytes (Image.memory) -> jalan di web & mobile.
//  - Video pakai conditional import (video_factory_io / _web):
//      mobile/desktop -> VideoPlayerController.file
//      web            -> VideoPlayerController.networkUrl (blob)
// ============================================================

import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

// Conditional import: pilih implementasi sesuai platform.
import '../services/video_factory_io.dart'
    if (dart.library.html) '../services/video_factory_web.dart';

class KameraScreen extends StatefulWidget {
  const KameraScreen({super.key});

  @override
  State<KameraScreen> createState() => _KameraScreenState();
}

class _KameraScreenState extends State<KameraScreen> {
  static const Color _primary = Color(0xFF2E4057);
  static const Color _accent = Color(0xFF048A81);

  final ImagePicker _picker = ImagePicker();

  // Foto
  Uint8List? _fotoBytes;
  bool _loadingFoto = false;

  // Video
  VideoPlayerController? _videoController;
  bool _loadingVideo = false;
  bool _adaVideo = false;

  bool get _kameraDidukung {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  // ── FOTO ───────────────────────────────────────
  Future<void> _ambilGambar(ImageSource source) async {
    ImageSource sumber = source;
    if (source == ImageSource.camera && !_kameraDidukung) {
      sumber = ImageSource.gallery;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Kamera tidak tersedia di perangkat ini, membuka galeri...'),
            backgroundColor: Color(0xFF048A81),
          ),
        );
      }
    }
    try {
      setState(() => _loadingFoto = true);
      final XFile? hasil = await _picker.pickImage(
        source: sumber,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (hasil != null) {
        final Uint8List bytes = await hasil.readAsBytes();
        if (mounted) setState(() => _fotoBytes = bytes);
      }
    } catch (e) {
      _snack('Gagal mengambil gambar: $e');
    } finally {
      if (mounted) setState(() => _loadingFoto = false);
    }
  }

  void _hapusFoto() => setState(() => _fotoBytes = null);

  // ── VIDEO (#8) ──────────────────────────────────
  Future<void> _ambilVideo(ImageSource source) async {
    ImageSource sumber = source;
    if (source == ImageSource.camera && !_kameraDidukung) {
      sumber = ImageSource.gallery;
      _snack('Kamera video tidak tersedia, membuka galeri...',
          warna: _accent);
    }
    try {
      setState(() => _loadingVideo = true);
      final XFile? hasil = await _picker.pickVideo(
        source: sumber,
        maxDuration: const Duration(minutes: 2),
      );
      if (hasil == null) return;

      // Buang controller lama.
      await _videoController?.dispose();
      final controller = buatVideoController(hasil);
      await controller.initialize();
      controller.setLooping(true);
      if (mounted) {
        setState(() {
          _videoController = controller;
          _adaVideo = true;
        });
        controller.play();
      }
    } catch (e) {
      _snack('Gagal memuat video: $e');
    } finally {
      if (mounted) setState(() => _loadingVideo = false);
    }
  }

  void _togglePlay() {
    final c = _videoController;
    if (c == null) return;
    setState(() {
      c.value.isPlaying ? c.pause() : c.play();
    });
  }

  Future<void> _hapusVideo() async {
    await _videoController?.dispose();
    if (mounted) {
      setState(() {
        _videoController = null;
        _adaVideo = false;
      });
    }
  }

  void _snack(String msg, {Color warna = Colors.red}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: warna),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        title: const Text('Kamera \ud83d\udcf7',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _judul('\ud83d\uddbc\ufe0f Foto Sampul Buku'),
            const SizedBox(height: 8),
            // ── Preview foto ──
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: Container(
                height: 300,
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                child: _fotoBytes == null
                    ? _placeholder(Icons.photo_camera_outlined,
                        'Belum ada foto',
                        'Ambil foto sampul buku dengan kamera\natau pilih dari galeri')
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(_fotoBytes!, fit: BoxFit.cover),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            if (_loadingFoto)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
            Row(
              children: [
                Expanded(
                  child: _btn('Kamera', Icons.camera_alt, _primary,
                      _loadingFoto ? null : () => _ambilGambar(ImageSource.camera)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _btn('Galeri', Icons.photo_library, _accent,
                      _loadingFoto ? null : () => _ambilGambar(ImageSource.gallery)),
                ),
              ],
            ),
            if (_fotoBytes != null) ...[
              const SizedBox(height: 10),
              _btnOutline('Hapus Foto', Icons.delete_outline, _hapusFoto),
            ],

            const SizedBox(height: 28),
            _judul('\ud83c\udfa5 Video (Kamera / Galeri)'),
            const SizedBox(height: 8),
            // ── Preview video ──
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: Container(
                height: 300,
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                child: (_adaVideo &&
                        _videoController != null &&
                        _videoController!.value.isInitialized)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AspectRatio(
                              aspectRatio:
                                  _videoController!.value.aspectRatio,
                              child: VideoPlayer(_videoController!),
                            ),
                            IconButton(
                              iconSize: 56,
                              icon: Icon(
                                _videoController!.value.isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_fill,
                                color: Colors.white70,
                              ),
                              onPressed: _togglePlay,
                            ),
                          ],
                        ),
                      )
                    : _placeholder(Icons.videocam_outlined, 'Belum ada video',
                        'Rekam video dengan kamera\natau pilih dari galeri'),
              ),
            ),
            const SizedBox(height: 12),
            if (_loadingVideo)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
            Row(
              children: [
                Expanded(
                  child: _btn('Rekam Video', Icons.videocam, _primary,
                      _loadingVideo ? null : () => _ambilVideo(ImageSource.camera)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _btn('Galeri', Icons.video_library, _accent,
                      _loadingVideo ? null : () => _ambilVideo(ImageSource.gallery)),
                ),
              ],
            ),
            if (_adaVideo) ...[
              const SizedBox(height: 10),
              _btnOutline('Hapus Video', Icons.delete_outline, _hapusVideo),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _judul(String t) => Align(
        alignment: Alignment.centerLeft,
        child: Text(t,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: _primary)),
      );

  Widget _placeholder(IconData icon, String judul, String sub) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: _primary.withOpacity(0.4)),
          const SizedBox(height: 12),
          Text(judul,
              style: const TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(sub,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      );

  Widget _btn(String label, IconData icon, Color color, VoidCallback? onTap) =>
      SizedBox(
        height: 50,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold)),
        ),
      );

  Widget _btnOutline(String label, IconData icon, VoidCallback onTap) =>
      SizedBox(
        height: 46,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label),
        ),
      );
}
