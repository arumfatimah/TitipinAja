
import 'package:flutter/material.dart';

class DetailTitipanPage extends StatelessWidget {
  final Map<String, dynamic> storageRequest;

  const DetailTitipanPage({
    super.key,
    required this.storageRequest,
  });

  String formatTanggal(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString());

      return '${date.day.toString().padLeft(2, '0')} '
          '${_namaBulan(date.month)} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  String _namaBulan(int bulan) {
    const bulanList = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    return bulanList[bulan - 1];
  }

  int hitungSisaHari() {
    final endDate = DateTime.tryParse(
      storageRequest['end_date']?.toString() ?? '',
    );

    if (endDate == null) return 0;

    final sekarang = DateTime.now();

    final hariIni = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    );

    final tanggalAkhir = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    );

    final sisa = tanggalAkhir.difference(hariIni).inDays;

    return sisa < 0 ? 0 : sisa;
  }

  @override
  Widget build(BuildContext context) {
    final namaBarang =
        storageRequest['item_name']?.toString() ?? '-';

    final kode =
        storageRequest['request_code']?.toString() ?? '-';

    final tempat = storageRequest['storage_place'];

    final namaTempat = tempat is Map
        ? tempat['name']?.toString() ?? '-'
        : '-';

    final tanggalMulai =
        storageRequest['start_date'];

    final tanggalSelesai =
        storageRequest['end_date'];

    final sisaHari = hitungSisaHari();

    final status =
        storageRequest['status']?.toString() ?? 'approved';

    final sudahDisimpan = [
      'stored',
      'active',
      'in_storage',
    ].contains(status);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          'Detail Titipan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF202124),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Detail titipan',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // INFORMASI BARANG
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3D0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF1F7A5A),
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaBarang,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          kode,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      sudahDisimpan ? 'Tersimpan' : 'Disetujui',
                      style: const TextStyle(
                        color: Color(0xFF9A7100),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // SISA DURASI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sisa durasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$sisaHari hari',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: 1,
                      minHeight: 9,
                      backgroundColor: Colors.grey.shade300,
                      color: const Color(0xFF1F7A5A),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '${formatTanggal(tanggalMulai)} - '
                    '${formatTanggal(tanggalSelesai)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // INFORMASI TEMPAT DAN BARANG
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi penitipan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _barisInfo(
                    'Tempat penyimpanan',
                    namaTempat,
                  ),

                  _barisInfo(
                    'Kategori barang',
                    storageRequest['item_category'],
                  ),

                  _barisInfo(
                    'Jumlah barang',
                    storageRequest['quantity'],
                  ),

                  _barisInfo(
                    'Berat barang',
                    storageRequest['estimated_weight'] == null
                        ? '-'
                        : '${storageRequest['estimated_weight']} kg',
                  ),

                  _barisInfo(
                    'Tanggal mulai',
                    formatTanggal(tanggalMulai),
                  ),

                  _barisInfo(
                    'Tanggal selesai',
                    formatTanggal(tanggalSelesai),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // TIMELINE
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Timeline',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 18),

                  _timeline(
                    'Permohonan dikirim',
                    true,
                  ),

                  _timeline(
                    'Pembayaran 100% terkonfirmasi (lunas)',
                    true,
                  ),

                  _timeline(
                    'Barang dicek dan tersimpan',
                    sudahDisimpan,
                  ),

                  _timeline(
                    'Menunggu pengambilan',
                    false,
                    last: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _barisInfo(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value?.toString() ?? '-',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeline(
    String label,
    bool selesai, {
    bool last = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            selesai
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: selesai
                ? const Color(0xFF1F7A5A)
                : Colors.grey,
            size: 19,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: selesai
                    ? const Color(0xFF202124)
                    : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
