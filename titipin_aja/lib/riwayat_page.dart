
import 'package:flutter/material.dart';
import 'api_service.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final Color primaryGreen = const Color(0xFF1F7A5A);

  String filterAktif = 'Semua';
  bool isLoading = true;
  String? errorMessage;

  List<dynamic> daftarTitipan = [];

  @override
  void initState() {
    super.initState();
    ambilRiwayat();
  }

  Future<void> ambilRiwayat() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final hasil = await ApiService.getMyRequests();

      final data = hasil['data'];

      if (data is List) {
        daftarTitipan = data;
      } else if (data is Map && data['data'] is List) {
        daftarTitipan = data['data'];
      } else {
        daftarTitipan = [];
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  String statusTitipan(dynamic status) {
    final value = status?.toString().trim().toLowerCase() ?? '';

    switch (value) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Disetujui';
      case 'paid':
        return 'Dibayar';
      case 'checked_in':
        return 'Sedang Dititipkan';
      case 'checked_out':
      case 'completed':
      case 'complete':
      case 'selesai':
        return 'Selesai';
      case 'cancelled':
      case 'canceled':
      case 'dibatalkan':
        return 'Dibatalkan';
      case 'rejected':
        return 'Ditolak';
      default:
        return value.isEmpty ? 'Tidak diketahui' : value;
    }
  }

  bool cocokFilter(dynamic item) {
    final status = item['status']?.toString().trim().toLowerCase() ?? '';

    if (filterAktif == 'Semua') return true;

    if (filterAktif == 'Selesai') {
      return [
        'checked_out',
        'completed',
        'complete',
        'selesai',
      ].contains(status);
    }

    if (filterAktif == 'Dibatalkan') {
      return [
        'cancelled',
        'canceled',
        'dibatalkan',
      ].contains(status);
    }

    return true;
  }

  String formatTanggal(dynamic tanggal) {
    if (tanggal == null) return '-';

    try {
      final date = DateTime.parse(tanggal.toString());

      const bulan = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];

      return '${date.day} ${bulan[date.month - 1]} ${date.year}';
    } catch (_) {
      return tanggal.toString();
    }
  }

  Color warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
      case 'sedang dititipkan':
        return Colors.green;
      case 'dibatalkan':
      case 'ditolak':
        return Colors.red;
      case 'menunggu':
        return Colors.orange;
      default:
        return primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataFilter = daftarTitipan
        .where((item) => cocokFilter(item))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          'Riwayat Titipan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: ambilRiwayat,
        color: primaryGreen,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  filterButton('Semua'),
                  const SizedBox(width: 8),
                  filterButton('Selesai'),
                  const SizedBox(width: 8),
                  filterButton('Dibatalkan'),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                      ),
                    )
                  : errorMessage != null
                      ? ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 100),
                            const Icon(
                              Icons.cloud_off_outlined,
                              size: 55,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            const Center(
                              child: Text(
                                'Gagal memuat riwayat titipan',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Text(
                                errorMessage!,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: ElevatedButton(
                                onPressed: ambilRiwayat,
                                child: const Text('Coba Lagi'),
                              ),
                            ),
                          ],
                        )
                      : dataFilter.isEmpty
                          ? ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 110),
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 65,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 15),
                                Center(
                                  child: Text(
                                    'Belum Ada Riwayat Titipan',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 6),
                                Center(
                                  child: Text(
                                    'Riwayat penitipan barang kamu akan muncul di sini.',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: dataFilter.length,
                              itemBuilder: (context, index) {
                                final item = dataFilter[index];

                                final namaBarang =
                                    item['item_name']?.toString() ??
                                        'Barang titipan';

                                final kode =
                                    item['request_code']?.toString() ??
                                        '-';

                                final status =
                                    statusTitipan(item['status']);

                                final tanggal = formatTanggal(
                                  item['created_at'],
                                );

                                final harga =
                                    item['total_price']?.toString() ??
                                        '0';

                                return Container(
                                  margin: const EdgeInsets.only(
                                    bottom: 12,
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding:
                                                const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: primaryGreen
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Icon(
                                              Icons.inventory_2_outlined,
                                              color: primaryGreen,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  namaBarang,
                                                  style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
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
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: warnaStatus(status)
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                color: warnaStatus(status),
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 25),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Tanggal pemesanan',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            tanggal,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Total biaya',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            'Rp $harga',
                                            style: TextStyle(
                                              color: primaryGreen,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget filterButton(String label) {
    final aktif = filterAktif == label;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            filterAktif = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: aktif ? primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: aktif ? primaryGreen : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: aktif ? Colors.white : Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}