// ============================================================
// MODEL: Peminjaman (dipakai untuk #5 Local Storage / SQLite)
// Merepresentasikan satu baris data di tabel SQLite `peminjaman`.
// ============================================================

class Peminjaman {
  final int? id;
  final String nama;
  final String nim;
  final String judul;
  final String durasi;
  final String catatan;
  final String tanggal; // ISO string waktu pengajuan

  const Peminjaman({
    this.id,
    required this.nama,
    required this.nim,
    required this.judul,
    required this.durasi,
    this.catatan = '',
    required this.tanggal,
  });

  // Ubah objek -> Map untuk disimpan ke SQLite.
  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'nim': nim,
        'judul': judul,
        'durasi': durasi,
        'catatan': catatan,
        'tanggal': tanggal,
      };

  // Buat objek dari Map hasil query SQLite.
  factory Peminjaman.fromMap(Map<String, Object?> map) => Peminjaman(
        id: map['id'] as int?,
        nama: (map['nama'] ?? '') as String,
        nim: (map['nim'] ?? '') as String,
        judul: (map['judul'] ?? '') as String,
        durasi: (map['durasi'] ?? '') as String,
        catatan: (map['catatan'] ?? '') as String,
        tanggal: (map['tanggal'] ?? '') as String,
      );
}
