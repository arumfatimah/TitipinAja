
import 'package:flutter/material.dart';
import 'api_service.dart';

class LaporanUsahaPenyediaPage extends StatefulWidget {
  const LaporanUsahaPenyediaPage({super.key});

  @override
  State<LaporanUsahaPenyediaPage> createState() =>
      _LaporanUsahaPenyediaPageState();
}

class _LaporanUsahaPenyediaPageState
    extends State<LaporanUsahaPenyediaPage> {
  static const Color hijau = Color(0xFF1F7A57);
  static const Color latar = Color(0xFFF2F5F3);
  static const Color abu = Color(0xFF6B7A72);

  bool loading = true;
  String? error;

  List<Map<String, dynamic>> requests = [];

  int tahunDipilih = DateTime.now().year;

  final List<String> namaBulan = [
    'Jan', 'Feb', 'Mar', 'Apr',
    'Mei', 'Jun', 'Jul', 'Agu',
    'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  void initState() {
    super.initState();
    ambilLaporan();
  }

  // ==========================================
  // AMBIL DATA DARI API LARAVEL
  // ==========================================

  Future<void> ambilLaporan() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await ApiService.getOwnerHistory();
      final dynamic data = response['data'];

      if (data is! List) {
        throw Exception('Format data laporan tidak sesuai.');
      }

      final hasil = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      final tahunTersedia = <int>{DateTime.now().year};

      for (final request in hasil) {
        final tanggalRequest = _parseTanggal(request['created_at']);

        if (tanggalRequest != null) {
          tahunTersedia.add(tanggalRequest.year);
        }

        final payment = request['payment'];

        if (payment is Map &&
            payment['status']?.toString().toLowerCase() == 'paid') {
          final tanggalBayar = _parseTanggal(payment['paid_at']);

          if (tanggalBayar != null) {
            tahunTersedia.add(tanggalBayar.year);
          }
        }
      }

      setState(() {
        requests = hasil;

        if (!tahunTersedia.contains(tahunDipilih)) {
          tahunDipilih = tahunTersedia.reduce(
            (a, b) => a > b ? a : b,
          );
        }

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  DateTime? _parseTanggal(dynamic value) {
    if (value == null) return null;

    return DateTime.tryParse(value.toString())?.toLocal();
  }

  // ==========================================
  // DATA LAPORAN BERDASARKAN TAHUN
  // ==========================================

  List<Map<String, dynamic>> get requestsTahun {
    return requests.where((request) {
      final tanggal = _parseTanggal(request['created_at']);

      return tanggal != null && tanggal.year == tahunDipilih;
    }).toList();
  }

  List<Map<String, dynamic>> get pembayaranTahun {
    return requests.where((request) {
      final payment = request['payment'];

      if (payment is! Map) return false;

      if (payment['status']?.toString().toLowerCase() != 'paid') {
        return false;
      }

      final tanggal = _parseTanggal(payment['paid_at']);

      return tanggal != null && tanggal.year == tahunDipilih;
    }).toList();
  }

  List<double> get pendapatanBulanan {
    final hasil = List<double>.filled(12, 0);

    for (final request in requests) {
      final payment = request['payment'];

      if (payment is! Map) continue;

      if (payment['status']?.toString().toLowerCase() != 'paid') {
        continue;
      }

      final tanggal = _parseTanggal(payment['paid_at']);

      if (tanggal == null || tanggal.year != tahunDipilih) {
        continue;
      }

      final jumlah = double.tryParse(
            payment['amount']?.toString() ?? '0',
          ) ??
          0;

      hasil[tanggal.month - 1] += jumlah;
    }

    return hasil;
  }

  List<int> get penitipanBulanan {
    final hasil = List<int>.filled(12, 0);

    for (final request in requests) {
      final tanggal = _parseTanggal(request['created_at']);

      if (tanggal == null || tanggal.year != tahunDipilih) {
        continue;
      }

      hasil[tanggal.month - 1]++;
    }

    return hasil;
  }

  double get totalPendapatan {
    return pendapatanBulanan.fold(0, (total, nilai) => total + nilai);
  }

  int get totalPenitipan => requestsTahun.length;

  int get totalPembayaranLunas => pembayaranTahun.length;

  // ==========================================
  // FORMAT RUPIAH
  // ==========================================

  String rupiah(num angka) {
    final nilai = angka.round().toString();

    final hasil = nilai.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $hasil';
  }

  // ==========================================
  // KARTU RINGKASAN
  // ==========================================

  Widget kartuRingkasan({
    required String judul,
    required String nilai,
    required IconData icon,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3E9E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: warna, size: 23),
          const SizedBox(height: 12),
          Text(
            judul,
            style: const TextStyle(
              color: abu,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            nilai,
            style: const TextStyle(
              color: Color(0xFF26332D),
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GRAFIK BATANG
  // ==========================================

  Widget grafikBatang({
    required String judul,
    required List<double> data,
    required Color warna,
    bool formatUang = false,
  }) {
    final nilaiMaksimum = data.fold<double>(
      0,
      (maks, nilai) => nilai > maks ? nilai : maks,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE3E9E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Data Januari–Desember',
            style: TextStyle(color: abu, fontSize: 11),
          ),
          const SizedBox(height: 22),

          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(12, (index) {
                final nilai = data[index];

                final tinggi = nilaiMaksimum == 0
                    ? 0.0
                    : (nilai / nilaiMaksimum) * 125;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          formatUang
                              ? (nilai == 0
                                  ? '-'
                                  : '${(nilai / 1000).toStringAsFixed(0)}k')
                              : nilai.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 8,
                            color: abu,
                          ),
                          maxLines: 1,
                        ),
                        const SizedBox(height: 5),
                        Container(
                          height: tinggi == 0 ? 3 : tinggi,
                          decoration: BoxDecoration(
                            color: nilai == 0
                                ? const Color(0xFFE8EEEA)
                                : warna,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          namaBulan[index],
                          style: const TextStyle(
                            fontSize: 9,
                            color: abu,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN ERROR
  // ==========================================

  Widget tampilanError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Laporan gagal dimuat',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: abu),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: ambilLaporan,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final tahunTersedia = <int>{DateTime.now().year};

    for (final request in requests) {
      final tanggal = _parseTanggal(request['created_at']);

      if (tanggal != null) {
        tahunTersedia.add(tanggal.year);
      }

      final payment = request['payment'];

      if (payment is Map &&
          payment['status']?.toString().toLowerCase() == 'paid') {
        final tanggalBayar = _parseTanggal(payment['paid_at']);

        if (tanggalBayar != null) {
          tahunTersedia.add(tanggalBayar.year);
        }
      }
    }

    final daftarTahun = tahunTersedia.toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: hijau),
        title: const Text(
          'Laporan Usaha',
          style: TextStyle(
            color: hijau,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loading ? null : ambilLaporan,
            icon: const Icon(Icons.refresh, color: hijau),
            tooltip: 'Muat ulang laporan',
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: hijau),
            )
          : error != null
              ? tampilanError()
              : RefreshIndicator(
                  onRefresh: ambilLaporan,
                  color: hijau,
                  child: ListView(
                    padding: const EdgeInsets.all(17),
                    children: [
                      const Text(
                        'Ringkasan Kinerja Usaha',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Pantau pendapatan dan aktivitas penitipan.',
                        style: TextStyle(
                          color: abu,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // PILIH TAHUN
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: const Color(0xFFE3E9E5),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: daftarTahun.contains(tahunDipilih)
                                ? tahunDipilih
                                : daftarTahun.first,
                            isExpanded: true,
                            items: daftarTahun.map((tahun) {
                              return DropdownMenuItem(
                                value: tahun,
                                child: Text('Tahun $tahun'),
                              );
                            }).toList(),
                            onChanged: (tahun) {
                              if (tahun == null) return;

                              setState(() {
                                tahunDipilih = tahun;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // RINGKASAN
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final lebar = (constraints.maxWidth - 10) / 2;

                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              SizedBox(
                                width: lebar,
                                child: kartuRingkasan(
                                  judul: 'Total Pendapatan',
                                  nilai: rupiah(totalPendapatan),
                                  icon: Icons.account_balance_wallet_outlined,
                                  warna: hijau,
                                ),
                              ),
                              SizedBox(
                                width: lebar,
                                child: kartuRingkasan(
                                  judul: 'Total Penitipan',
                                  nilai: '$totalPenitipan',
                                  icon: Icons.inventory_2_outlined,
                                  warna: Colors.blue,
                                ),
                              ),
                              SizedBox(
                                width: lebar,
                                child: kartuRingkasan(
                                  judul: 'Pembayaran Lunas',
                                  nilai: '$totalPembayaranLunas',
                                  icon: Icons.check_circle_outline,
                                  warna: Colors.green,
                                ),
                              ),
                              SizedBox(
                                width: lebar,
                                child: kartuRingkasan(
                                  judul: 'Rata-rata Transaksi',
                                  nilai: rupiah(
                                    totalPembayaranLunas == 0
                                        ? 0
                                        : totalPendapatan /
                                            totalPembayaranLunas,
                                  ),
                                  icon: Icons.trending_up,
                                  warna: Colors.orange,
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 18),

                      // GRAFIK PENDAPATAN
                      grafikBatang(
                        judul: 'Grafik Pendapatan Bulanan',
                        data: pendapatanBulanan,
                        warna: hijau,
                        formatUang: true,
                      ),

                      const SizedBox(height: 16),

                      // GRAFIK PENITIPAN
                      grafikBatang(
                        judul: 'Grafik Jumlah Penitipan Bulanan',
                        data: penitipanBulanan
                            .map((jumlah) => jumlah.toDouble())
                            .toList(),
                        warna: Colors.orange,
                      ),

                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F3EE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: hijau,
                              size: 19,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pendapatan dihitung dari pembayaran '
                                'berstatus lunas berdasarkan tanggal paid_at. '
                                'Jumlah penitipan dihitung berdasarkan '
                                'tanggal created_at. Data mengikuti riwayat '
                                'yang dikirim oleh Laravel.',
                                style: TextStyle(
                                  color: Color(0xFF35634D),
                                  fontSize: 11,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
    );
  }
}
