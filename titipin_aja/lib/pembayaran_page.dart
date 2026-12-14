
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'kode_penitipan_page.dart';

class PembayaranPage extends StatefulWidget {
  final int storageRequestId;

  const PembayaranPage({
    super.key,
    required this.storageRequestId,
  });

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  Map<String, dynamic>? paymentData;

  bool loading = true;
  bool processing = false;
  bool paymentSuccess = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    buatTagihan();
  }

  // MEMBUAT TAGIHAN QRIS DARI LARAVEL
  Future<void> buatTagihan() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.createPayment(
        storageRequestId: widget.storageRequestId,
      );

      if (!mounted) return;

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Data tagihan tidak ditemukan.');
      }

      setState(() {
        paymentData = Map<String, dynamic>.from(data);
        paymentSuccess = paymentData!['status'] == 'paid';
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString();
      });
    }
  }

  // SIMULASI PEMBAYARAN BERHASIL
 
Future<void> konfirmasiPembayaran() async {
  if (paymentData == null) return;

  final paymentId = int.tryParse(
    paymentData!['id'].toString(),
  );

  if (paymentId == null) {
    tampilkanPesan('ID pembayaran tidak valid.');
    return;
  }

  setState(() {
    processing = true;
  });

  try {
    final response =
        await ApiService.simulatePaymentSuccess(
      paymentId: paymentId,
    );

    if (!mounted) return;

    final data = response['data'];

    if (data is! Map) {
      throw Exception('Data pembayaran tidak ditemukan.');
    }

    final storageRequest = data['storage_request'];

    if (storageRequest is! Map) {
      throw Exception('Data penitipan tidak ditemukan.');
    }

    // Menuju halaman kode penitipan
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => KodePenitipanPage(
          storageRequest:
              Map<String, dynamic>.from(storageRequest),
        ),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    setState(() {
      processing = false;
    });

    tampilkanPesan('Pembayaran gagal: $e');
  }
}



  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  String rupiah(dynamic nominal) {
    final angka = int.tryParse(nominal.toString()) ?? 0;
    final teks = angka.toString();
    final hasil = StringBuffer();

    for (int i = 0; i < teks.length; i++) {
      hasil.write(teks[i]);

      final sisa = teks.length - i - 1;

      if (sisa > 0 && sisa % 3 == 0) {
        hasil.write('.');
      }
    }

    return 'Rp$hasil';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF202124),
        elevation: 0,
      ),
      body: SafeArea(
        child: loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF1F7A5A),
                ),
              )
            : errorMessage != null
                ? _tampilanError()
                : paymentData == null
                    ? const Center(
                        child: Text('Tagihan tidak tersedia.'),
                      )
                    : _tampilanPembayaran(),
      ),
    );
  }

  Widget _tampilanError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat tagihan pembayaran',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: buatTagihan,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F7A5A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tampilanPembayaran() {
    final amount = paymentData!['amount'];
    final paymentCode =
        paymentData!['payment_code']?.toString() ?? '-';
    final status =
        paymentData!['status']?.toString() ?? 'pending';

    final statusLunas =
        paymentSuccess || status == 'paid';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 8),

        // JUDUL
        const Text(
          'Pembayaran penuh',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF202124),
          ),
        ),

        const SizedBox(height: 16),

        // TOTAL PEMBAYARAN
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total pembayaran (100%)',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                rupiah(amount),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202124),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bayar lunas melalui QRIS sebelum '
                'persetujuan akhir.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // METODE PEMBAYARAN
        const Text(
          'Metode pembayaran',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2EC),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: const Color(0xFF1F7A5A),
            ),
          ),
          child: const Text(
            'QRIS',
            style: TextStyle(
              color: Color(0xFF1F7A5A),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // AREA QRIS
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                statusLunas
                    ? Icons.check_circle
                    : Icons.qr_code_2,
                size: 100,
                color: statusLunas
                    ? const Color(0xFF1F7A5A)
                    : const Color(0xFF202124),
              ),
              const SizedBox(height: 12),
              Text(
                statusLunas
                    ? 'Pembayaran Berhasil'
                    : 'QRIS TitipinAja',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                statusLunas
                    ? 'Pembayaran telah dikonfirmasi.'
                    : 'QR pembayaran demo',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              if (!statusLunas) ...[
                const SizedBox(height: 12),
                const Text(
                  'QRIS aktif akan ditampilkan setelah '
                  'integrasi payment gateway.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.deepOrange,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // INFORMASI TRANSAKSI
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kode transaksi',
                    style: TextStyle(color: Colors.grey),
                  ),
                  Flexible(
                    child: Text(
                      paymentCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Status pembayaran',
                    style: TextStyle(color: Colors.grey),
                  ),
                  Text(
                    statusLunas
                        ? 'Lunas'
                        : 'Menunggu pembayaran',
                    style: TextStyle(
                      color: statusLunas
                          ? const Color(0xFF1F7A5A)
                          : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // TOMBOL PEMBAYARAN
        if (!statusLunas)
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed:
                  processing ? null : konfirmasiPembayaran,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F7A5A),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: processing
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      'Konfirmasi Pembayaran',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

        if (statusLunas)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.verified,
                  color: Color(0xFF1F7A5A),
                  size: 36,
                ),
                SizedBox(height: 8),
                Text(
                  'Pembayaran Lunas!',
                  style: TextStyle(
                    color: Color(0xFF1F7A5A),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Permohonan penitipan telah disetujui.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),

        const SizedBox(height: 20),
      ],
    );
  }
}
