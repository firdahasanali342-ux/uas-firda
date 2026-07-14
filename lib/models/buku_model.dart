// ============================================================
// MODEL: Buku
// Merepresentasikan satu data buku di perpustakaan
// ============================================================

class Buku {
  final int id;
  final String judul;
  final String penulis;
  final String kategori;
  final String deskripsi;
  final int tahunTerbit;
  final int jumlahHalaman;
  final String status; // 'Tersedia' atau 'Dipinjam'
  final String emoji;
  final double rating;

  const Buku({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.kategori,
    required this.deskripsi,
    required this.tahunTerbit,
    required this.jumlahHalaman,
    required this.status,
    required this.emoji,
    required this.rating,
  });
}

// ============================================================
// DATA DUMMY: Daftar Buku
// ============================================================
final List<Buku> daftarBuku = [
  const Buku(
    id: 1,
    judul: 'Laskar Pelangi',
    penulis: 'Andrea Hirata',
    kategori: 'Novel',
    deskripsi: 'Kisah inspiratif tentang sepuluh anak Belitung yang berjuang mendapatkan pendidikan di tengah keterbatasan.',
    tahunTerbit: 2005,
    jumlahHalaman: 529,
    status: 'Tersedia',
    emoji: '🌈',
    rating: 4.8,
  ),
  const Buku(
    id: 2,
    judul: 'Bumi Manusia',
    penulis: 'Pramoedya Ananta Toer',
    kategori: 'Novel Sejarah',
    deskripsi: 'Kisah Minke, seorang pemuda pribumi yang hidup di masa penjajahan Belanda, penuh perjuangan dan cinta.',
    tahunTerbit: 1980,
    jumlahHalaman: 535,
    status: 'Dipinjam',
    emoji: '🌏',
    rating: 4.9,
  ),
  const Buku(
    id: 3,
    judul: 'Atomic Habits',
    penulis: 'James Clear',
    kategori: 'Self-Help',
    deskripsi: 'Panduan praktis untuk membangun kebiasaan baik dan menghilangkan kebiasaan buruk melalui perubahan kecil.',
    tahunTerbit: 2018,
    jumlahHalaman: 320,
    status: 'Tersedia',
    emoji: '⚛️',
    rating: 4.7,
  ),
  const Buku(
    id: 4,
    judul: 'Sapiens',
    penulis: 'Yuval Noah Harari',
    kategori: 'Sejarah',
    deskripsi: 'Sejarah singkat umat manusia dari zaman batu hingga era modern yang mengubah cara pandang kita tentang dunia.',
    tahunTerbit: 2011,
    jumlahHalaman: 443,
    status: 'Tersedia',
    emoji: '🦴',
    rating: 4.6,
  ),
  const Buku(
    id: 5,
    judul: 'Harry Potter and the Sorcerer\'s Stone',
    penulis: 'J.K. Rowling',
    kategori: 'Fantasi',
    deskripsi: 'Petualangan Harry Potter, seorang anak yatim piatu yang menemukan dirinya adalah seorang penyihir.',
    tahunTerbit: 1997,
    jumlahHalaman: 309,
    status: 'Dipinjam',
    emoji: '⚡',
    rating: 4.9,
  ),
  const Buku(
    id: 6,
    judul: 'Clean Code',
    penulis: 'Robert C. Martin',
    kategori: 'Teknologi',
    deskripsi: 'Panduan lengkap menulis kode yang bersih, mudah dibaca, dan mudah dipelihara oleh programmer profesional.',
    tahunTerbit: 2008,
    jumlahHalaman: 431,
    status: 'Tersedia',
    emoji: '💻',
    rating: 4.5,
  ),
  const Buku(
    id: 7,
    judul: 'The Alchemist',
    penulis: 'Paulo Coelho',
    kategori: 'Novel',
    deskripsi: 'Kisah Santiago, seorang gembala muda dari Spanyol yang bermimpi menemukan harta karun di Piramida Mesir.',
    tahunTerbit: 1988,
    jumlahHalaman: 208,
    status: 'Tersedia',
    emoji: '✨',
    rating: 4.7,
  ),
  const Buku(
    id: 8,
    judul: 'Filosofi Teras',
    penulis: 'Henry Manampiring',
    kategori: 'Self-Help',
    deskripsi: 'Penerapan filsafat Stoa dalam kehidupan modern untuk menghadapi tantangan dan mencapai ketenangan batin.',
    tahunTerbit: 2018,
    jumlahHalaman: 268,
    status: 'Tersedia',
    emoji: '🏛️',
    rating: 4.6,
  ),
  const Buku(
    id: 9,
    judul: 'Rich Dad Poor Dad',
    penulis: 'Robert Kiyosaki',
    kategori: 'Keuangan',
    deskripsi: 'Pelajaran tentang uang dan investasi yang tidak diajarkan di sekolah, dari sudut pandang dua ayah yang berbeda.',
    tahunTerbit: 1997,
    jumlahHalaman: 336,
    status: 'Dipinjam',
    emoji: '💰',
    rating: 4.4,
  ),
  const Buku(
    id: 10,
    judul: 'Dune',
    penulis: 'Frank Herbert',
    kategori: 'Sci-Fi',
    deskripsi: 'Epik fiksi ilmiah tentang planet gurun Arrakis, sumber rempah paling berharga di alam semesta.',
    tahunTerbit: 1965,
    jumlahHalaman: 688,
    status: 'Tersedia',
    emoji: '🏜️',
    rating: 4.8,
  ),
];