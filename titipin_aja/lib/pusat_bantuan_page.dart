
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PusatBantuanPage extends StatelessWidget {
  const PusatBantuanPage({super.key});

  static const Color primaryGreen = Color(0xFF1F7A5A);
  static const Color accentYellow = Color(0xFFF5B700);
  static const Color backgroundColor = Color(0xFFF3F4F6);

  // Ganti dengan nomor WhatsApp admin yang sebenarnya.
  // Format: 628xxxxxxxxxx
  static const String nomorAdmin = '6281234567890';

  final List<Map<String, dynamic>> topikBantuan = const [
    {
      'icon': Icons.inventory_2_outlined,
      'judul': 'Informasi layanan dan tarif',
      'deskripsi':
          'Sampaikan kode penitipan jika pertanyaan berkaitan dengan transaksi.',
      'detail':
          'Kamu dapat menanyakan informasi layanan penitipan, jenis barang yang dapat dititipkan, lokasi penyimpanan, ketersediaan slot, serta rincian tarif penitipan.',
    },
    {
      'icon': Icons.search,
      'judul': 'Status permohonan atau barang titipan',
      'deskripsi':
          'Sampaikan kode penitipan jika pertanyaan berkaitan dengan transaksi.',
      'detail':
          'Jika ingin mengetahui status permohonan, proses persetujuan, atau keberadaan barang titipan, siapkan kode penitipan agar admin dapat membantu melakukan pengecekan.',
    },
    {
      'icon': Icons.credit_card,
      'judul': 'Pembayaran dan transaksi',
      'deskripsi':
          'Sampaikan kode penitipan jika pertanyaan berkaitan dengan transaksi.',
      'detail':
          'Hubungi admin apabila mengalami kendala pembayaran QRIS, status pembayaran belum berubah, atau terdapat ketidaksesuaian informasi transaksi.',
    },
    {
      'icon': Icons.calendar_month_outlined,
      'judul': 'Perubahan jadwal atau pengambilan barang',
      'deskripsi':
          'Sampaikan kode penitipan jika pertanyaan berkaitan dengan transaksi.',
      'detail':
          'Hubungi admin untuk menanyakan perubahan jadwal penitipan atau pengambilan barang. Perubahan jadwal mengikuti ketersediaan dan ketentuan operasional.',
    },
    {
      'icon': Icons.security_outlined,
      'judul': 'Kendala akun dan keamanan data',
      'deskripsi':
          'Sampaikan kode penitipan jika pertanyaan berkaitan dengan transaksi.',
      'detail':
          'Laporkan kendala login, perubahan informasi akun, atau dugaan penggunaan akun tanpa izin. Jangan pernah membagikan kata sandi atau kode OTP kepada siapa pun.',
    },
    {
      'icon': Icons.help_outline,
      'judul': 'Kendala penggunaan aplikasi',
      'deskripsi':
          'Bantuan terkait fitur dan penggunaan aplikasi TitipinAja.',
      'detail':
          'Jika mengalami aplikasi tidak merespons, halaman tidak terbuka, atau fitur tidak berjalan sebagaimana mestinya, jelaskan kendala yang dialami kepada admin.',
    },
  ];

  // ==========================================
  // HUBUNGI ADMIN WHATSAPP
  // ==========================================

  Future<void> hubungiAdmin(
    BuildContext context,
    String pesan,
  ) async {
    final encodedMessage = Uri.encodeComponent(pesan);

    final url = Uri.parse(
      'https://wa.me/$nomorAdmin?text=$encodedMessage',
    );

    try {
      final berhasil = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WhatsApp tidak dapat dibuka.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Terjadi kesalahan saat membuka WhatsApp.',
            ),
          ),
        );
      }
    }
  }

  // ==========================================
  // BUILD HALAMAN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // APP BAR: HANYA SATU, DENGAN TOMBOL KEMBALI
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        leadingWidth: 56,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: primaryGreen,
          ),
          onPressed: () {
            Navigator.of(context).maybePop();
          },
        ),

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PELANGGAN',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Pusat Bantuan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202332),
              ),
            ),
          ],
        ),

        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(
              Icons.notifications_none,
              color: accentYellow,
              size: 28,
            ),
          ),
        ],
      ),

      // BODY
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          const Text(
            'Pusat Bantuan',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF202332),
            ),
          ),

          const SizedBox(height: 14),

          // BANNER WHATSAPP
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.chat_bubble,
                  color: Colors.white,
                  size: 30,
                ),

                const SizedBox(height: 16),

                const Text(
                  'Butuh bantuan?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Admin Titipin Aja dapat membantu pertanyaan seputar penitipan, pembayaran, kode penitipan, dan kendala akun.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () {
                      hubungiAdmin(
                        context,
                        'Halo Admin TitipinAja, saya membutuhkan bantuan.',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentYellow,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Chat admin via WhatsApp ↗',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // DAFTAR TOPIK BANTUAN
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(
                    left: 2,
                    bottom: 8,
                  ),
                  child: Text(
                    'Topik bantuan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202332),
                    ),
                  ),
                ),

                ...topikBantuan.map((topik) {
                  return ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 2,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      55,
                      0,
                      5,
                      12,
                    ),

                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3CD),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        topik['icon'] as IconData,
                        color: primaryGreen,
                        size: 21,
                      ),
                    ),

                    title: Text(
                      topik['judul'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202332),
                      ),
                    ),

                    subtitle: Text(
                      topik['deskripsi'] as String,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),

                    children: [
                      Text(
                        topik['detail'] as String,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            hubungiAdmin(
                              context,
                              'Halo Admin TitipinAja, saya ingin bertanya '
                              'tentang ${topik['judul']}.',
                            );
                          },
                          icon: const Icon(
                            Icons.chat_outlined,
                            size: 16,
                          ),
                          label: const Text(
                            'Hubungi admin',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: primaryGreen,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
