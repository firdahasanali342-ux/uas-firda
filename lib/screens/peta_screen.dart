// ============================================================
// SCREEN 8: Peta Screen  (#9 GPS & Location)
// Package: flutter_map + latlong2 + geolocator
// Fitur:
//   - Menampilkan lokasi perpustakaan di peta + marker.
//   - Tombol GPS: ambil LOKASI ASLI perangkat (geolocator),
//     tampilkan marker biru + koordinat, lalu pindah kamera.
// Tile map: CARTO (basemaps.cartocdn.com) - gratis, tanpa 403.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class PetaScreen extends StatefulWidget {
  const PetaScreen({super.key});

  @override
  State<PetaScreen> createState() => _PetaScreenState();
}

class _PetaScreenState extends State<PetaScreen> {
  static const Color _primary = Color(0xFF2E4057);

  // Lokasi perpustakaan (ganti sesuai kebutuhan).
  static const LatLng _lokasiPerpus =
      LatLng(-6.251963493208709, 107.00268816629193);

  // Host tile CARTO. Bagian {z}/{x}/{y} dipisah agar URL tidak rusak.
  static const String _tileHost = 'basemaps.cartocdn.com';
  String get _tileUrl {
    const zxy = '{z}/{x}/{y}';
    return 'https://$_tileHost/rastertiles/voyager/$zxy.png';
  }

  final MapController _mapController = MapController();

  LatLng? _lokasiSaya;
  bool _loadingGps = false;

  void _kePusat() => _mapController.move(_lokasiPerpus, 16);

  // ── #9 Ambil lokasi ASLI perangkat via GPS ────────────────
  Future<void> _ambilLokasiSaya() async {
    setState(() => _loadingGps = true);
    try {
      bool aktif = await Geolocator.isLocationServiceEnabled();
      if (!aktif) {
        _snack('Layanan lokasi (GPS) sedang mati. Aktifkan dulu.');
        return;
      }

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        _snack('Izin lokasi ditolak. Tidak bisa mengambil GPS.');
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      final titik = LatLng(pos.latitude, pos.longitude);
      if (mounted) {
        setState(() => _lokasiSaya = titik);
        _mapController.move(titik, 16);
        _snack(
            'Lokasi ditemukan: ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}',
            warna: _primary);
      }
    } catch (e) {
      _snack('Gagal mengambil lokasi: $e');
    } finally {
      if (mounted) setState(() => _loadingGps = false);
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
    final markers = <Marker>[
      Marker(
        point: _lokasiPerpus,
        width: 60,
        height: 60,
        alignment: Alignment.topCenter,
        child: const Icon(Icons.location_on, color: _primary, size: 48),
      ),
      if (_lokasiSaya != null)
        Marker(
          point: _lokasiSaya!,
          width: 60,
          height: 60,
          alignment: Alignment.topCenter,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 42),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi Perpustakaan \ud83d\uddfa\ufe0f',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _lokasiPerpus,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrl,
                userAgentPackageName: 'com.example.perpustakaan',
              ),
              MarkerLayer(markers: markers),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors, CARTO'),
                ],
              ),
            ],
          ),
          if (_lokasiSaya != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.my_location, color: Colors.blue),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Lokasi saya (GPS):\n${_lokasiSaya!.latitude.toStringAsFixed(6)}, ${_lokasiSaya!.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'gps',
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            onPressed: _loadingGps ? null : _ambilLokasiSaya,
            icon: _loadingGps
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.gps_fixed),
            label: const Text('Lokasi Saya'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'pusat',
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            onPressed: _kePusat,
            child: const Icon(Icons.location_city),
          ),
        ],
      ),
    );
  }
}
