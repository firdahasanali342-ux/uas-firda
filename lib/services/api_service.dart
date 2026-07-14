// ============================================================
// SERVICE: ApiService  (#7 REST API  &  #10 Security API Call)
//
// #7  REST API      -> Open Library (https, publik, tanpa API key)
//                       mencari data buku dari internet.
// #10 Security API  -> request dengan header Authorization Bearer
//                       token ke httpbin.org/bearer:
//                        - tanpa token  => 401 Unauthorized
//                        - dengan token => 200 authenticated
//
// URL dibangun pakai Uri.https(host, path) agar aman & rapi.
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;

// Model ringan hasil pencarian buku online.
class BukuOnline {
  final String judul;
  final String penulis;
  final int? tahun;
  const BukuOnline({required this.judul, required this.penulis, this.tahun});
}

// Hasil pemanggilan Security API (dipakai di UI).
class HasilApiAman {
  final int statusCode;
  final bool berhasil;
  final String body;
  final String? token;
  const HasilApiAman({
    required this.statusCode,
    required this.berhasil,
    required this.body,
    this.token,
  });
}

class ApiService {
  // ── #7 REST API ─────────────────────────────────────────
  static Future<List<BukuOnline>> cariBuku(String query) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query.isEmpty ? 'flutter' : query,
      'limit': '15',
    });

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat data (kode ${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final docs = (data['docs'] as List<dynamic>? ?? <dynamic>[]);
    return docs.map((d) {
      final m = d as Map<String, dynamic>;
      final authors = m['author_name'] as List<dynamic>?;
      return BukuOnline(
        judul: (m['title'] ?? '-') as String,
        penulis: (authors != null && authors.isNotEmpty)
            ? authors.first as String
            : 'Tidak diketahui',
        tahun: m['first_publish_year'] as int?,
      );
    }).toList();
  }

  // ── #10 Security API Call ───────────────────────────────
  static Future<HasilApiAman> panggilApiAman({required bool pakaiToken}) async {
    final uri = Uri.https('httpbin.org', '/bearer');
    const token = 'BUKUKU-SECRET-2301111110023';

    final headers = <String, String>{};
    if (pakaiToken) {
      headers['Authorization'] = 'Bearer $token';
    }

    final res = await http.get(uri, headers: headers);
    return HasilApiAman(
      statusCode: res.statusCode,
      berhasil: res.statusCode == 200,
      body: res.body,
      token: pakaiToken ? token : null,
    );
  }
}
