
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'detail_titipan_page.dart';

class KodePenitipanPage extends StatelessWidget {
  final Map<String, dynamic> storageRequest;

  const KodePenitipanPage({
    super.key,
    required this.storageRequest,
  });

  void salinKode(BuildContext context) {
    final kode = storageRequest['request_code']?.toString() ?? '';

    if (kode.isEmpty) return;

    Clipboard.setData(ClipboardData(text: kode));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kode penitipan berhasil disalin!'),
        backgroundColor: Color(0xFF1F7A5A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kode = storageRequest['request_code']?.toString() ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          'Kode Penitipan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF202124),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.check_circle,
              color: Color(0xFF1F7A5A),
              size: 65,
            ),

            const SizedBox(height: 16),

            const Text(
              'Pembayaran Lunas!\nPermohonan Disetujui!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202124),
              ),
            ),

            const SizedBox(height: 24),

            // KARTU KODE PENITIPAN
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8DB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text(
                    'KODE PENITIPAN',
                    style: TextStyle(
                      color: Color(0xFF70757A),
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 8),

                  SelectableText(
                    kode,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Color(0xFF202124),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ILUSTRASI QR KODE
                  Container(
                    width: 150,
                    height: 150,
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.qr_code_2,
                      size: 130,
                      color: Color(0xFF202124),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // TOMBOL SALIN KODE
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => salinKode(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1F7A5A),
                        side: const BorderSide(
                          color: Color(0xFF1F7A5A),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Salin Kode',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Tunjukkan kode penitipan ini saat '
              'menyerahkan atau mengambil barang.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF70757A),
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 28),

            // TOMBOL DETAIL TITIPAN
            SizedBox(
              height: 52,
              child: ElevatedButton(
               onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetailTitipanPage(
        storageRequest: storageRequest,
      ),
    ),
  );
},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1F7A5A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Lihat Detail Titipan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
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
