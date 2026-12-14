
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'detail_titipan_page.dart';

class TitipanPage extends StatefulWidget {
  const TitipanPage({super.key});

  @override
  State<TitipanPage> createState() => _TitipanPageState();
}

class _TitipanPageState extends State<TitipanPage> {
  static const Color hijau = Color(0xFF1F7A5A);

  bool isLoading = true;
  String? errorMessage;
  List<dynamic> daftarTitipan = [];

  @override
  void initState() {
    super.initState();
    ambilTitipan();
  }

  Future<void> ambilTitipan() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final hasil = await ApiService.getMyRequests();
      final data = hasil['data'];

      List<dynamic> hasilData = [];

      if (data is List) {
        hasilData = data;
      } else if (data is Map && data['data'] is List) {
        hasilData = data['data'];
      }

      // Hanya tampilkan penitipan yang masih berjalan.
      daftarTitipan = hasilData.where((item) {
        if (item is! Map) return false;

        final status =
            item['status']?.toString().toLowerCase() ?? '';

        return [
          'pending',
          'approved',
          'checked_in',
          'stored',
          'active',
          'in_storage',
        ].contains(status);
      }).toList();
    } catch (e) {
      errorMessage = e.toString();
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  String namaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Disetujui';
      case 'checked_in':
        return 'Sudah Dititipkan';
      case 'stored':
      case 'active':
      case 'in_storage':
        return 'Tersimpan';
      default:
        return status;
    }
  }

  Color warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return hijau;
      case 'checked_in':
      case 'stored':
      case 'active':
      case 'in_storage':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String formatTanggal(dynamic value) {
    if (value == null) return '-';

    try {
      final tanggal = DateTime.parse(value.toString());
      const bulan = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];

      return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
    } catch (_) {
      return value.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Titipan Saya',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: ambilTitipan,
            icon: const Icon(
              Icons.refresh,
              color: hijau,
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: hijau,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 55,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal memuat data titipan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: ambilTitipan,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: ambilTitipan,
                  color: hijau,
                  child: daftarTitipan.isEmpty
                      ? ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 120),
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 70,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 15),
                            Center(
                              child: Text(
                                'Belum Ada Titipan Aktif',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            SizedBox(height: 8),
                            Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 35,
                                ),
                                child: Text(
                                  'Barang yang sedang kamu titipkan akan muncul di sini.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          itemCount: daftarTitipan.length,
                          itemBuilder: (context, index) {
                            final item = Map<String, dynamic>.from(
                              daftarTitipan[index],
                            );

                            final namaBarang =
                                item['item_name']?.toString() ??
                                    'Barang titipan';

                            final kode =
                                item['request_code']?.toString() ??
                                    '-';

                            final status =
                                item['status']?.toString() ??
                                    'pending';

                            final tanggalMulai =
                                formatTanggal(item['start_date']);

                            final tanggalSelesai =
                                formatTanggal(item['end_date']);

                            final harga =
                                item['total_price']?.toString() ??
                                    '0';

                            return Container(
                              margin: const EdgeInsets.only(
                                bottom: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DetailTitipanPage(
                                        storageRequest: item,
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFFE6F4EE,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.inventory_2_outlined,
                                              color: hijau,
                                              size: 26,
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
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right,
                                            color: Colors.grey.shade500,
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 25),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Status penitipan',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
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
                                              namaStatus(status),
                                              style: TextStyle(
                                                color: warnaStatus(status),
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      _info(
                                        'Tanggal mulai',
                                        tanggalMulai,
                                      ),
                                      const SizedBox(height: 7),
                                      _info(
                                        'Tanggal selesai',
                                        tanggalSelesai,
                                      ),
                                      const SizedBox(height: 7),
                                      _info(
                                        'Total biaya',
                                        'Rp $harga',
                                      ),
                                      const SizedBox(height: 15),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    DetailTitipanPage(
                                                  storageRequest: item,
                                                ),
                                              ),
                                            );
                                          },
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: hijau,
                                            side: const BorderSide(
                                              color: hijau,
                                            ),
                                          ),
                                          child: const Text(
                                            'Lihat Detail Titipan',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
    );
  }

  Widget _info(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
