
import 'package:flutter/material.dart';
import 'api_service.dart';

import 'titip_barang_page.dart';
import 'login_page.dart';
import 'customer_main_page.dart';
import 'riwayat_page.dart';
import 'titipin_page.dart';
import 'profil_page.dart';
import 'penyedia_dashboard_page.dart';

// ======================================
// WARNA UTAMA APLIKASI
// ======================================

const Color primaryGreen = Color(0xFF1F7A5A);
const Color accentYellow = Color(0xFFF5B700);
const Color backgroundColor = Color(0xFFF3F4F6);

// ======================================
// MAIN
// ======================================

void main() {
  runApp(const TitipinAja());
}

class TitipinAja extends StatelessWidget {
  const TitipinAja({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TitipinAja',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
        ),
      ),

      // HALAMAN PERTAMA ADALAH LOGIN
      home: const LoginPage(),

      // TUJUAN SETELAH LOGIN BERHASIL
      routes: {
        // HALAMAN PELANGGAN
        '/home': (context) => const CustomerMainPage(
              homePage: HomePage(),
              riwayatPage: RiwayatPage(),
              titipanPage: TitipanPage(),
              profilPage: ProfilPage(),
            ),

        // HALAMAN PENYEDIA
        '/penyedia': (context) =>
            const PenyediaDashboardPage(),
      },
    );
  }
}

// ======================================
// HALAMAN BERANDA PELANGGAN
// ======================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Map<String, dynamic>>> _futureTitipan;

  @override
  void initState() {
    super.initState();
    _futureTitipan = _ambilTitipanAktif();
  }

  Future<List<Map<String, dynamic>>> _ambilTitipanAktif() async {
    final hasil = await ApiService.getMyRequests();
    dynamic data = hasil['data'];

    if (data is Map && data['data'] is List) {
      data = data['data'];
    }

    if (data is! List) return <Map<String, dynamic>>[];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((item) {
          final status = (item['status'] ?? '').toString().toLowerCase();
          return ['pending', 'approved', 'checked_in'].contains(status);
        })
        .toList();
  }

  String _hitungSisaHari(dynamic tanggalAkhir) {
    final akhir = DateTime.tryParse(tanggalAkhir?.toString() ?? '');
    if (akhir == null) return 'Tanggal selesai belum tersedia';

    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final tanggal = DateTime(akhir.year, akhir.month, akhir.day);
    final sisa = tanggal.difference(hariIni).inDays;

    if (sisa < 0) return 'Masa penitipan telah berakhir';
    if (sisa == 0) return 'Berakhir hari ini';
    return '$sisa hari tersisa';
  }

  @override
  Widget build(BuildContext context) {
    final namaPengguna =
        ApiService.user?['name']?.toString().trim().isNotEmpty == true
            ? ApiService.user!['name'].toString()
            : 'Pelanggan';
    return Scaffold(
      // HEADER APLIKASI
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'TitipinAja',
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Icon(
            Icons.notifications_none,
            color: primaryGreen,
          ),
          SizedBox(width: 16),
        ],
      ),

      // ISI HALAMAN
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PELANGGAN',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Halo, $namaPengguna 👋',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Butuh tempat untuk barangmu?',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),

              const SizedBox(height: 20),

              // KARTU PROMOSI
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Titip barang dengan aman.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Harga transparan, status tercatat, '
                      'dan bisa dijemput.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 18),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentYellow,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const TitipBarangPage(),
                          ),
                        );

                        if (!mounted) return;
                        setState(() {
                          _futureTitipan = _ambilTitipanAktif();
                        });
                      },
                      child: const Text(
                        'Titip Barang →',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Titipan aktif',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              // TITIPAN AKTIF DARI AKUN YANG SEDANG LOGIN
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _futureTitipan,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: CircularProgressIndicator(color: primaryGreen),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _kartuStatusTitipan(
                      'Gagal memuat titipan',
                      snapshot.error.toString(),
                    );
                  }

                  final daftar = snapshot.data ?? [];
                  if (daftar.isEmpty) {
                    return _kartuStatusTitipan(
                      'Belum ada titipan aktif',
                      'Permohonan penitipanmu akan muncul di sini.',
                    );
                  }

                  final item = daftar.first;
                  final namaBarang =
                      item['item_name']?.toString() ?? 'Barang titipan';
                  final kode =
                      item['request_code']?.toString() ?? '-';
                  final status =
                      item['status']?.toString().toLowerCase() ?? '';
                  final statusLabel = status == 'pending'
                      ? 'Menunggu pembayaran'
                      : status == 'approved'
                          ? 'Disetujui'
                          : 'Sedang dititipkan';

                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFE6F4EE),
                          child: Text('📦'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                namaBarang,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                kode,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _hitungSisaHari(item['end_date']),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            statusLabel,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              color: primaryGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              // MENU RIWAYAT DAN BANTUAN
              Row(
                children: [
                  Expanded(
                    child: _menuCard(
                      Icons.receipt_long,
                      'Riwayat',
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _menuCard(
                      Icons.chat_bubble_outline,
                      'Bantuan',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // INFORMASI LAYANAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi layanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Buka setiap hari · 08.00–20.00',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    Text(
                      'Penitipan di ruang penyimpanan Titipin Aja.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================
  // WIDGET KARTU MENU
  // ======================================

  Widget _kartuStatusTitipan(String judul, String deskripsi) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(deskripsi, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          if (judul == 'Gagal memuat titipan')
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _futureTitipan = _ambilTitipanAktif();
                  });
                },
                child: const Text('Coba lagi'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _menuCard(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: primaryGreen,
          ),

          const SizedBox(width: 8),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
