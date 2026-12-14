
import 'package:flutter/material.dart';

class SyaratKetentuanPage extends StatelessWidget {
  const SyaratKetentuanPage({super.key});

  static const Color primaryGreen = Color(0xFF1F7A5A);
  static const Color accentYellow = Color(0xFFF5B700);
  static const Color backgroundColor = Color(0xFFF3F4F6);

  static const List<Map<String, dynamic>> ketentuan = [
    {
      'judul': '1. Ketentuan Umum',
      'isi':
          'TitipinAja merupakan layanan penitipan barang yang menghubungkan pengguna dengan lokasi penyimpanan yang tersedia. Pengguna wajib memberikan informasi yang benar dan lengkap mengenai identitas serta barang yang akan dititipkan.',
    },
    {
      'judul': '2. Pengajuan Penitipan',
      'isi':
          '• Pengguna wajib mengisi informasi barang, meliputi nama barang, kategori, jumlah, deskripsi, serta informasi tambahan yang diminta pada formulir.\n'
          '• Pengguna wajib memilih lokasi penyimpanan dan slot yang tersedia.\n'
          '• Pengguna harus menentukan tanggal mulai dan tanggal selesai penitipan.\n'
          '• Pengajuan penitipan bergantung pada ketersediaan slot di lokasi yang dipilih.\n'
          '• Pengguna bertanggung jawab atas kebenaran informasi yang dimasukkan.',
    },
    {
      'judul': '3. Barang yang Dilarang',
      'isi':
          'Pengguna dilarang menitipkan barang yang melanggar hukum, mudah terbakar, mudah meledak, beracun, berbahaya, narkotika, senjata terlarang, maupun barang lain yang dapat membahayakan petugas, pengguna lain, dan fasilitas penyimpanan.\n\n'
          'Pengelola berhak menolak barang yang tidak sesuai dengan ketentuan keamanan dan kebijakan layanan.',
    },
    {
      'judul': '4. Biaya dan Pembayaran',
      'isi':
          '• Biaya penitipan dihitung berdasarkan ketentuan tarif yang berlaku pada lokasi penyimpanan serta informasi penitipan yang dimasukkan pengguna.\n'
          '• Pengguna dapat melihat estimasi biaya sebelum melanjutkan pengajuan.\n'
          '• Pembayaran dilakukan secara penuh (100%) melalui metode QRIS.\n'
          '• Pengguna wajib menyelesaikan pembayaran sesuai tagihan yang ditampilkan dalam aplikasi.\n'
          '• Status pembayaran akan diperbarui setelah pembayaran dinyatakan berhasil oleh sistem.\n'
          '• Kode penitipan digunakan untuk membantu proses identifikasi transaksi dan barang.',
    },
    {
      'judul': '5. Penyerahan dan Pengambilan Barang',
      'isi':
          '• Pengguna wajib menunjukkan kode penitipan kepada petugas saat menyerahkan atau mengambil barang.\n'
          '• Pengguna disarankan memeriksa kondisi barang bersama petugas pada saat penyerahan dan pengambilan.\n'
          '• Barang hanya dapat diambil oleh pengguna atau pihak yang mendapatkan izin sesuai prosedur pengelola.\n'
          '• Pengambilan barang harus mengikuti tanggal dan ketentuan penitipan yang telah disepakati.\n'
          '• Pengguna wajib memastikan barang telah diambil sesuai masa penitipan yang tercatat.',
    },
    {
      'judul': '6. Keamanan dan Tanggung Jawab',
      'isi':
          '• Pengguna bertanggung jawab atas kebenaran informasi dan kondisi barang yang dititipkan.\n'
          '• Pengguna wajib memastikan barang yang dititipkan tidak termasuk barang terlarang atau berbahaya.\n'
          '• Pengelola bertanggung jawab menjalankan proses penerimaan, penyimpanan, dan penyerahan barang sesuai prosedur operasional.\n'
          '• Apabila terjadi kerusakan, kehilangan, atau permasalahan selama penitipan, penyelesaian dilakukan berdasarkan hasil pemeriksaan dan ketentuan tanggung jawab yang berlaku.\n'
          '• Pengguna wajib menjaga kerahasiaan akun dan kode penitipan.',
    },
    {
      'judul': '7. Data dan Privasi',
      'isi':
          '• Data pengguna digunakan untuk keperluan pendaftaran, pengajuan penitipan, pembayaran, komunikasi, dan pengelolaan layanan.\n'
          '• Pengguna wajib menjaga keamanan informasi akun yang digunakan untuk mengakses aplikasi.\n'
          '• Data pengguna hanya boleh diakses dan digunakan untuk kepentingan operasional layanan sesuai kewenangan.\n'
          '• Pengelola wajib menjaga kerahasiaan data pengguna dan tidak menggunakannya untuk tujuan yang tidak berkaitan dengan layanan tanpa dasar yang sah.',
    },
    {
      'judul': '8. Perubahan Ketentuan',
      'isi':
          'TitipinAja dapat melakukan perubahan terhadap syarat dan ketentuan apabila diperlukan untuk menyesuaikan pengembangan aplikasi maupun kebijakan layanan. Setiap perubahan akan diinformasikan melalui aplikasi atau saluran komunikasi resmi.',
    },
    {
      'judul': '9. Persetujuan',
      'isi':
          'Dengan menekan tombol "Saya Mengerti" dan melanjutkan penggunaan aplikasi, pengguna menyatakan telah membaca, memahami, dan menyetujui seluruh syarat dan ketentuan penggunaan layanan TitipinAja.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: true,
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PELANGGAN',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Syarat & Ketentuan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202938),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications,
              color: accentYellow,
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Syarat & Ketentuan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202938),
                ),
              ),
            ),

            // Kartu pengantar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F4EF),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFFC9E5D9),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ketentuan penggunaan TitipinAja',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202938),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Dengan menggunakan layanan TitipinAja, '
                    'pengguna dianggap telah membaca, memahami, '
                    'dan menyetujui seluruh syarat dan ketentuan '
                    'yang berlaku dalam penggunaan layanan penitipan barang.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Daftar ketentuan
            ...ketentuan.map((item) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['judul'],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item['isi'],
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.6,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              child: Text(
                'Catatan: Ketentuan mengenai tarif, pembatalan, '
                'pengembalian dana, dan penanganan klaim perlu '
                'ditetapkan secara resmi oleh pengelola sebelum '
                'layanan digunakan secara operasional.',
                style: TextStyle(
                  fontSize: 10,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Tombol persetujuan
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentYellow,
                  foregroundColor: const Color(0xFF202938),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Saya Mengerti',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
