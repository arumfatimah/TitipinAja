import 'dart:async';

import 'package:flutter/material.dart';
import 'api_service.dart';
import 'profil_usaha_penyedia_page.dart';
import 'laporan_usaha_penyedia_page.dart';

class PenyediaDashboardPage extends StatefulWidget {
  const PenyediaDashboardPage({super.key});

  @override
  State<PenyediaDashboardPage> createState() =>
      _PenyediaDashboardPageState();
}

class _PenyediaDashboardPageState
    extends State<PenyediaDashboardPage> {
  static const Color hijau = Color(0xFF1F7A57);
  static const Color hijauMuda = Color(0xFF2E9D73);
  static const Color kuning = Color(0xFFF59E0B);
  static const Color biru = Color(0xFF2196F3);
  static const Color merah = Color(0xFFEF4444);

  static const Color latar = Color(0xFFF2F5F3);
  static const Color teks = Color(0xFF16211C);
  static const Color abu = Color(0xFF6B7A72);

  bool loading = true;
  Timer? _timerRealtime;
  bool _sedangMemuatRealtime = false;
  bool sedangMemprosesStatus = false;
  String? error;
  DateTime? terakhirDiperbarui;

  List<Map<String, dynamic>> requests = [];
  List<Map<String, dynamic>> storageSlots = [];
  Map<int, List<Map<String, dynamic>>> availabilityByPlace = {};
  bool loadingSlots = true;
  String? slotError;
  DateTime tanggalMulai = DateTime.now();
  DateTime tanggalSelesai = DateTime.now().add(const Duration(days: 1));

  final GlobalKey _dashboardKey = GlobalKey();
  final GlobalKey _permohonanKey = GlobalKey();
  final GlobalKey _penitipanKey = GlobalKey();
  final GlobalKey _pembayaranKey = GlobalKey();

  String menuAktif = 'Dashboard';

  void scrollKe(GlobalKey key, String menu) {
    setState(() => menuAktif = menu);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = key.currentContext;
      if (!mounted || targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
        alignment: 0.0,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
    });
  }

  String get namaPenyedia =>
      ApiService.user?['name']?.toString() ?? 'Penyedia';

  int get totalPermohonan => requests.length;

  int get menunggu =>
      requests.where((r) => r['status'] == 'pending' ||
          r['status'] == 'approved').length;

  int get sedangDititipkan =>
      requests.where((r) => r['status'] == 'checked_in').length;

  int get selesai =>
      requests.where((r) => r['status'] == 'checked_out' ||
          r['status'] == 'completed' ||
          r['status'] == 'complete' ||
          r['status'] == 'selesai').length;

  int get dibatalkan =>
      requests.where((r) => r['status'] == 'cancelled' ||
          r['status'] == 'canceled').length;

  List<Map<String, dynamic>> get pembayaranLunas {
    return requests.where((r) {
      final payment = r['payment'];
      if (payment is! Map) return false;
      return payment['status']?.toString().toLowerCase() == 'paid';
    }).toList();
  }

  List<Map<String, dynamic>> get pembayaranMenunggu {
    return requests.where((r) {
      final payment = r['payment'];
      if (payment is! Map) return false;
      return payment['status']?.toString().toLowerCase() == 'pending';
    }).toList();
  }

  int get jumlahLunas => pembayaranLunas.length;

  int get jumlahMenunggu => pembayaranMenunggu.length;

  double get totalPendapatan {
    double total = 0;

    for (final request in pembayaranLunas) {
      final payment = request['payment'];

      if (payment is Map) {
        total += double.tryParse(
              payment['amount']?.toString() ?? '0',
            ) ??
            0;
      }
    }

    return total;
  }

  double get rataRataTransaksi =>
      jumlahLunas == 0 ? 0 : totalPendapatan / jumlahLunas;

  double get tingkatPenyelesaian =>
      totalPermohonan == 0 ? 0 : selesai / totalPermohonan * 100;

  @override
  void initState() {
    super.initState();
    ambilData();

    // Perbarui riwayat pembayaran dan pendapatan secara berkala.
    _timerRealtime = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _perbaruiDataRealtime(),
    );
  }

  Future<void> _perbaruiDataRealtime() async {
    if (!mounted || _sedangMemuatRealtime) return;

    _sedangMemuatRealtime = true;

    try {
      final response = await ApiService.getOwnerHistory();
      final dynamic data = response['data'];

      if (data is! List) return;

      final hasil = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      setState(() {
        requests = hasil;
        terakhirDiperbarui = DateTime.now();
      });
    } catch (_) {
      // Kegagalan refresh berkala tidak menghilangkan data yang sedang tampil.
    } finally {
      _sedangMemuatRealtime = false;
    }
  }

  @override
  void dispose() {
    _timerRealtime?.cancel();
    super.dispose();
  }

  Future<void> ambilData() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final response = await ApiService.getOwnerHistory();

      final dynamic data = response['data'];

      if (data is! List) {
        throw Exception('Format data riwayat penyedia tidak sesuai.');
      }

      final hasil = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      setState(() {
        requests = hasil;
        loading = false;
        terakhirDiperbarui = DateTime.now();
      });

      await ambilDataSlot();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  Future<void> ambilDataSlot() async {
    if (mounted) {
      setState(() {
        loadingSlots = true;
        slotError = null;
      });
    }

    try {
      final response = await ApiService.getStorageSlots();
      final dynamic data = response['data'];
      if (data is! List) {
        throw Exception('Format data slot penyimpanan tidak sesuai.');
      }

      final hasil = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;
      setState(() {
        storageSlots = hasil;
        loadingSlots = false;
      });

      await periksaKetersediaanSlot();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadingSlots = false;
        slotError = e.toString();
      });
    }
  }

  Future<void> periksaKetersediaanSlot() async {
    if (tanggalSelesai.isAtSameMomentAs(tanggalMulai) ||
        tanggalSelesai.isBefore(tanggalMulai)) {
      return;
    }

    final ids = storageSlots
        .map((slot) => int.tryParse(slot['storage_place_id']?.toString() ?? ''))
        .whereType<int>()
        .toSet();

    if (mounted) {
      setState(() {
        loadingSlots = true;
        slotError = null;
      });
    }

    try {
      final Map<int, List<Map<String, dynamic>>> hasil = {};
      for (final id in ids) {
        final response = await ApiService.checkSlotAvailability(
          storagePlaceId: id,
          startDate: tanggalMulai,
          endDate: tanggalSelesai,
        );
        final dynamic data = response['data'];
        final dynamic daftar = data is Map ? data['slots'] : null;
        if (daftar is List) {
          hasil[id] = daftar
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        } else {
          hasil[id] = [];
        }
      }

      if (!mounted) return;
      setState(() {
        availabilityByPlace = hasil;
        loadingSlots = false;
        slotError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadingSlots = false;
        slotError = e.toString();
      });
    }
  }

  Future<void> pilihTanggal(bool pilihMulai) async {
    final sekarang = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: pilihMulai ? tanggalMulai : tanggalSelesai,
      firstDate: pilihMulai
          ? DateTime(sekarang.year, sekarang.month, sekarang.day)
          : tanggalMulai.add(const Duration(days: 1)),
      lastDate: DateTime(sekarang.year + 5),
      helpText: pilihMulai ? 'Pilih tanggal mulai' : 'Pilih tanggal selesai',
    );

    if (tanggal == null || !mounted) return;

    setState(() {
      if (pilihMulai) {
        tanggalMulai = DateTime(tanggal.year, tanggal.month, tanggal.day);
        if (!tanggalSelesai.isAfter(tanggalMulai)) {
          tanggalSelesai = tanggalMulai.add(const Duration(days: 1));
        }
      } else {
        tanggalSelesai = DateTime(tanggal.year, tanggal.month, tanggal.day);
      }
    });
    await periksaKetersediaanSlot();
  }

  String formatTanggal(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');
    return '$hari/$bulan/${tanggal.year}';
  }

  String namaTempat(Map<String, dynamic> slot) {
    final tempat = slot['storage_place'] ?? slot['storagePlace'];
    if (tempat is Map) {
      return tempat['name']?.toString() ??
          tempat['place_name']?.toString() ?? 'Tempat penyimpanan';
    }
    return 'Tempat penyimpanan';
  }

  String rupiah(num angka) {
    final nilai = angka.round().toString();
    final hasil = nilai.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $hasil';
  }

  String get waktuUpdate {
    if (terakhirDiperbarui == null) return '';

    final jam = terakhirDiperbarui!.hour.toString().padLeft(2, '0');
    final menit =
        terakhirDiperbarui!.minute.toString().padLeft(2, '0');

    return 'Diperbarui $jam:$menit';
  }


  Future<void> konfirmasiLogout() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Akun?'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun TitipinAja?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya, Keluar'),
            ),
          ],
        );
      },
    );

    if (yakin != true || !mounted) return;

    _timerRealtime?.cancel();

    try {
      await ApiService.logout();
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      _timerRealtime = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _perbaruiDataRealtime(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal keluar dari akun: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'TitipinAja',
          style: TextStyle(
            color: hijau,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: loading ? null : ambilData,
            icon: const Icon(Icons.refresh, color: hijau),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: loading
            ? const Center(
                child: CircularProgressIndicator(color: hijau),
              )
            : error != null
                ? _tampilanError()
                : _tampilanDashboard(),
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
              Icons.cloud_off_outlined,
              color: merah,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Data dashboard gagal dimuat',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: abu),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: ambilData,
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

  Widget _tampilanDashboard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebar = constraints.maxWidth;
        final desktop = lebar >= 950;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (desktop) _sidebar(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(desktop ? 28 : 16),
                children: [
                  KeyedSubtree(
                    key: _dashboardKey,
                    child: _header(),
                  ),
                  const SizedBox(height: 22),
                  _kartuPendapatan(),
                  const SizedBox(height: 16),
                  _kartuStatistik(desktop),
                  const SizedBox(height: 18),
                  _bagianDiagram(desktop),
                  const SizedBox(height: 18),
                  _bagianAlurDanPembayaran(desktop),
                  const SizedBox(height: 18),
                  _aktivitasTerbaru(),
                  const SizedBox(height: 18),
                  _bagianKetersediaanSlot(),
                  const SizedBox(height: 22),
                  KeyedSubtree(
                    key: _permohonanKey,
                    child: _bagianPermohonan(),
                  ),
                  const SizedBox(height: 18),
                  KeyedSubtree(
                    key: _penitipanKey,
                    child: _bagianPenitipan(),
                  ),
                  const SizedBox(height: 18),
                  KeyedSubtree(
                    key: _pembayaranKey,
                    child: _bagianPembayaran(),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _sidebar() {
    return Container(
      width: 220,
      height: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TitipinAja',
                  style: TextStyle(
                    color: hijau,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Portal Penyedia',
                  style: TextStyle(color: abu, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _menuSidebar(Icons.dashboard_outlined, 'Dashboard', true),
          _menuSidebar(Icons.inbox_outlined, 'Permohonan', false),
          _menuSidebar(Icons.inventory_2_outlined, 'Penitipan', false),
          _menuSidebar(Icons.payments_outlined, 'Pembayaran', false),
          _menuSidebar(Icons.bar_chart, 'Laporan Usaha', false),
          _menuSidebar(Icons.person_outline, 'Profil Usaha', false),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: konfirmasiLogout,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text(
                'Keluar dari Akun',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
          const Text(
            'TITIPINAJA PROVIDER',
            style: TextStyle(
              color: abu,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

Widget _menuSidebar(IconData icon, String judul, bool aktif) {
  return Container(
    margin: const EdgeInsets.only(bottom: 5),
    decoration: BoxDecoration(
      color: menuAktif == judul
          ? const Color(0xFFE8F3EE)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
    ),
    child: ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: menuAktif == judul ? hijau : abu,
        size: 20,
      ),
      title: Text(
        judul,
        style: TextStyle(
          color: menuAktif == judul ? hijau : abu,
          fontWeight:
              menuAktif == judul ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        ),
      ),
      onTap: () {
        switch (judul) {
          case 'Laporan Usaha':
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const LaporanUsahaPenyediaPage(),
    ),
  );
  break;
          case 'Dashboard':
            scrollKe(_dashboardKey, 'Dashboard');
            break;
          case 'Permohonan':
            scrollKe(_permohonanKey, 'Permohonan');
            break;
          case 'Penitipan':
            scrollKe(_penitipanKey, 'Penitipan');
            break;
          case 'Pembayaran':
            scrollKe(_pembayaranKey, 'Pembayaran');
            break;
          case 'Profil Usaha':
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ProfilUsahaPenyediaPage(),
    ),
  );
  break;
        }
      },
    ),
  );
}


  Widget _header() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'DASHBOARD PENYEDIA',
              style: TextStyle(
                color: abu,
                fontWeight: FontWeight.bold,
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Halo, $namaPenyedia 👋',
              style: const TextStyle(
                color: teks,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pantau kinerja dan aktivitas penitipan usahamu.',
              style: TextStyle(color: abu, fontSize: 13),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              waktuUpdate,
              style: const TextStyle(color: abu, fontSize: 11),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: ambilData,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Muat ulang'),
              style: OutlinedButton.styleFrom(
                foregroundColor: hijau,
                side: const BorderSide(color: Color(0xFFE3E9E5)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kartuPendapatan() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B6B4C), Color(0xFF2E9D73)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final kecil = constraints.maxWidth < 450;

          final rincian = Wrap(
            spacing: 24,
            runSpacing: 14,
            children: [
              _miniPendapatan(
                rupiah(rataRataTransaksi),
                'Rata-rata per transaksi',
              ),
              _miniPendapatan(
                '${tingkatPenyelesaian.toStringAsFixed(1).replaceAll('.', ',')}%',
                'Tingkat penyelesaian',
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOTAL PENDAPATAN',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                rupiah(totalPendapatan),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: kecil ? 29 : 38,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$jumlahLunas transaksi telah lunas',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              rincian,
            ],
          );
        },
      ),
    );
  }

  Widget _miniPendapatan(String nilai, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nilai,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _kartuStatistik(bool desktop) {
    final daftar = [
      _dataStat('Total permohonan', '$totalPermohonan',
          'Semua status', Icons.inbox_outlined, hijau),
      _dataStat('Pembayaran lunas', '$jumlahLunas',
          rupiah(totalPendapatan), Icons.payments_outlined, hijauMuda),
      _dataStat('Sedang dititipkan', '$sedangDititipkan',
          'Barang aktif', Icons.inventory_2_outlined, kuning),
      _dataStat('Penitipan selesai', '$selesai',
          '${tingkatPenyelesaian.toStringAsFixed(1)}% dari permohonan',
          Icons.check_circle_outline, biru),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 550
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daftar.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 125,
          ),
          itemBuilder: (context, index) {
            final item = daftar[index];
            return _kartuStat(item);
          },
        );
      },
    );
  }

  Map<String, dynamic> _dataStat(
    String judul,
    String nilai,
    String keterangan,
    IconData icon,
    Color warna,
  ) {
    return {
      'judul': judul,
      'nilai': nilai,
      'keterangan': keterangan,
      'icon': icon,
      'warna': warna,
    };
  }

  Widget _kartuStat(Map<String, dynamic> item) {
    final warna = item['warna'] as Color;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE3E9E5)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item['judul'],
                  style: const TextStyle(color: abu, fontSize: 12),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(item['icon'], color: warna, size: 19),
              ),
            ],
          ),
          Text(
            item['nilai'],
            style: const TextStyle(
              color: teks,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            item['keterangan'],
            style: const TextStyle(color: abu, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _bagianDiagram(bool desktop) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final satuKolom = constraints.maxWidth < 750;

        return Flex(
          direction: satuKolom ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: satuKolom ? 0 : 11,
              child: _kartuDonat(),
            ),
            SizedBox(
              width: satuKolom ? 0 : 16,
              height: satuKolom ? 16 : 0,
            ),
            Expanded(
              flex: satuKolom ? 0 : 10,
              child: _kartuBatang(),
            ),
          ],
        );
      },
    );
  }

  List<_StatusData> get dataStatus => [
        _StatusData('Menunggu / Disetujui', menunggu, hijau),
        _StatusData('Sedang Dititipkan', sedangDititipkan, kuning),
        _StatusData('Selesai', selesai, biru),
        _StatusData('Dibatalkan', dibatalkan, merah),
      ];

  Widget _kartuDonat() {
    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Rincian status penitipan'),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final sempit = constraints.maxWidth < 420;

              return Flex(
                direction: sempit ? Axis.vertical : Axis.horizontal,
                children: [
                  SizedBox(
                    width: 175,
                    height: 175,
                    child: CustomPaint(
                      painter: _DonutPainter(dataStatus),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$totalPermohonan',
                              style: const TextStyle(
                                fontSize: 29,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'transaksi',
                              style: TextStyle(color: abu, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20, height: 12),
                  Expanded(
                    child: Column(
                      children: dataStatus.map((item) {
                        return _legenda(item);
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _legenda(_StatusData item) {
    final persen = totalPermohonan == 0
        ? 0.0
        : item.jumlah / totalPermohonan * 100;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: item.warna,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.nama,
              style: const TextStyle(fontSize: 11, color: abu),
            ),
          ),
          Text(
            '${item.jumlah}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 43,
            child: Text(
              '${persen.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: const TextStyle(color: abu, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuBatang() {
    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Proporsi per status'),
          const SizedBox(height: 12),
          ...dataStatus.map((item) {
            final persen = totalPermohonan == 0
                ? 0.0
                : item.jumlah / totalPermohonan;

            return Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.nama,
                          style: const TextStyle(fontSize: 12, color: abu),
                        ),
                      ),
                      Text(
                        '${item.jumlah} transaksi',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: persen,
                      minHeight: 9,
                      backgroundColor: latar,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(item.warna),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _bagianAlurDanPembayaran(bool desktop) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final satuKolom = constraints.maxWidth < 750;

        return Flex(
          direction: satuKolom ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: satuKolom ? 0 : 10,
              child: _kartuAlur(),
            ),
            SizedBox(
              width: satuKolom ? 0 : 16,
              height: satuKolom ? 16 : 0,
            ),
            Expanded(
              flex: satuKolom ? 0 : 10,
              child: _kartuPembayaran(),
            ),
          ],
        );
      },
    );
  }

  Widget _kartuAlur() {
    final maksimum = totalPermohonan == 0 ? 1 : totalPermohonan;

    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Alur permohonan'),
          const SizedBox(height: 16),
          _barAlur('Permohonan masuk', totalPermohonan,
              maksimum, hijau),
          _barAlur('Menunggu / Disetujui', menunggu,
              maksimum, hijauMuda),
          _barAlur('Selesai', selesai, maksimum, biru),
          _barAlur('Dibatalkan', dibatalkan,
              maksimum, merah),
        ],
      ),
    );
  }

  Widget _barAlur(
    String judul,
    int jumlah,
    int maksimum,
    Color warna,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          SizedBox(
            width: 125,
            child: Text(
              judul,
              style: const TextStyle(color: abu, fontSize: 11),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: jumlah / maksimum,
                minHeight: 25,
                backgroundColor: latar,
                valueColor: AlwaysStoppedAnimation<Color>(warna),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$jumlah',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _kartuPembayaran() {
    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Rincian pembayaran'),
          const SizedBox(height: 14),
          _barisPembayaran(
            'Lunas',
            jumlahLunas,
            rupiah(totalPendapatan),
            hijauMuda,
          ),
          _barisPembayaran(
            'Menunggu',
            jumlahMenunggu,
            'Belum dibayar',
            kuning,
          ),
          _barisPembayaran(
            'Tidak lunas / lainnya',
            requests.length - jumlahLunas - jumlahMenunggu,
            'Tidak dihitung sebagai pendapatan',
            merah,
          ),
          const SizedBox(height: 12),
          const Text(
            'Pendapatan hanya menghitung pembayaran berstatus paid.',
            style: TextStyle(color: abu, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _barisPembayaran(
    String status,
    int jumlah,
    String nominal,
    Color warna,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: warna,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          Text(
            '$jumlah',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 15),
          Flexible(
            child: Text(
              nominal,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aktivitasTerbaru() {
    final terbaru = requests.take(5).toList();

    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Aktivitas penitipan terbaru'),
          const SizedBox(height: 10),
          if (terbaru.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Belum ada aktivitas penitipan.',
                  style: TextStyle(color: abu),
                ),
              ),
            )
          else
            ...terbaru.map((r) {
              final namaBarang =
                  r['item_name']?.toString() ?? 'Barang';
              final kode =
                  r['request_code']?.toString() ?? '-';
              final status =
                  r['status']?.toString() ?? '-';

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F3EE),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: hijau,
                  ),
                ),
                title: Text(
                  namaBarang,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  kode,
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Text(
                  _namaStatus(status),
                  style: TextStyle(
                    color: _warnaStatus(status),
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }


  // ==========================================
  // KETERSEDIAAN SLOT BERDASARKAN PERIODE
  // ==========================================

  Widget _bagianKetersediaanSlot() {
    final Map<int, List<Map<String, dynamic>>> kelompok = {};
    final semuaKetersediaan = availabilityByPlace.values.expand((e) => e).toList();
    final totalKapasitas = semuaKetersediaan.fold<int>(
      0, (total, slot) => total + (int.tryParse(slot['capacity']?.toString() ?? '0') ?? 0),
    );
    final totalTerpesan = semuaKetersediaan.fold<int>(
      0, (total, slot) => total + (int.tryParse(slot['reserved']?.toString() ?? '0') ?? 0),
    );
    final totalTersedia = semuaKetersediaan.fold<int>(
      0, (total, slot) => total + (int.tryParse(slot['remaining']?.toString() ?? '0') ?? 0),
    );
    for (final slot in storageSlots) {
      final id = int.tryParse(slot['storage_place_id']?.toString() ?? '');
      if (id != null) kelompok.putIfAbsent(id, () => []).add(slot);
    }

    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Ketersediaan Slot Penyimpanan'),
          const SizedBox(height: 5),
          const Text(
            'Pilih periode untuk melihat kapasitas, jumlah terpesan, dan sisa slot di setiap tempat penyimpanan.',
            style: TextStyle(color: abu, fontSize: 11),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _tombolTanggalSlot(
                  label: 'Tanggal mulai',
                  value: formatTanggal(tanggalMulai),
                  onTap: () => pilihTanggal(true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _tombolTanggalSlot(
                  label: 'Tanggal selesai',
                  value: formatTanggal(tanggalSelesai),
                  onTap: () => pilihTanggal(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: loadingSlots ? null : periksaKetersediaanSlot,
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Periksa Ketersediaan'),
              style: OutlinedButton.styleFrom(foregroundColor: hijau),
            ),
          ),
          const SizedBox(height: 12),
          if (!loadingSlots && slotError == null && semuaKetersediaan.isNotEmpty) ...[
            Row(
              children: [
                Expanded(child: _ringkasanSlot('Kapasitas', totalKapasitas, biru)),
                const SizedBox(width: 7),
                Expanded(child: _ringkasanSlot('Terpesan', totalTerpesan, kuning)),
                const SizedBox(width: 7),
                Expanded(child: _ringkasanSlot('Tersedia', totalTersedia, hijauMuda)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (loadingSlots)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (slotError != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(slotError!, style: const TextStyle(color: merah, fontSize: 12)),
                TextButton.icon(
                  onPressed: ambilDataSlot,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            )
          else if (storageSlots.isEmpty)
            _pesanKosong('Belum ada slot penyimpanan untuk akun ini.')
          else
            ...kelompok.entries.map((entry) {
              final daftar = availabilityByPlace[entry.key] ?? [];
              final sumberSlot = entry.value;
              final nama = sumberSlot.isNotEmpty
                  ? namaTempat(sumberSlot.first)
                  : 'Tempat penyimpanan';

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAF8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE3E9E5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 3),
                    Text(
                      '${formatTanggal(tanggalMulai)} – ${formatTanggal(tanggalSelesai)}',
                      style: const TextStyle(color: abu, fontSize: 10),
                    ),
                    const SizedBox(height: 10),
                    if (daftar.isEmpty)
                      const Text('Data ketersediaan belum tersedia untuk tempat ini.', style: TextStyle(color: abu, fontSize: 11))
                    else
                      ...daftar.map((slot) {
                        final kapasitas = int.tryParse(slot['capacity']?.toString() ?? '0') ?? 0;
                        final terpesan = int.tryParse(slot['reserved']?.toString() ?? '0') ?? 0;
                        final tersedia = int.tryParse(slot['remaining']?.toString() ?? '0') ?? 0;
                        final status = slot['status']?.toString() ?? 'unknown';
                        final aktif = status == 'available';
                        final namaSlot = slot['slot_name']?.toString() ?? slot['size']?.toString() ?? 'Slot';
                        final harga = double.tryParse(slot['price_per_day']?.toString() ?? '0') ?? 0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text('$namaSlot (${slot['size'] ?? '-'})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                  ),
                                  Text(
                                    status == 'inactive' ? 'Nonaktif' : (aktif ? 'Tersedia' : 'Penuh'),
                                    style: TextStyle(color: status == 'inactive' ? abu : (aktif ? hijauMuda : merah), fontWeight: FontWeight.bold, fontSize: 10),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Kapasitas $kapasitas  •  Terpesan $terpesan  •  Tersedia $tersedia', style: const TextStyle(color: abu, fontSize: 10)),
                              Text('${rupiah(harga)} / hari', style: const TextStyle(color: hijau, fontSize: 10, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _ringkasanSlot(String label, int jumlah, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text('$jumlah', style: TextStyle(color: warna, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: abu, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _tombolTanggalSlot({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDCE5DF)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: abu, fontSize: 10)),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 15, color: hijau),
                const SizedBox(width: 5),
                Expanded(child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // DAFTAR PERMOHONAN PENITIPAN
  // ==========================================

  Widget _bagianPermohonan() {
    final daftar = requests.where((r) {
      final status = (r['status'] ?? '').toString().toLowerCase();
      return status == 'pending' || status == 'approved';
    }).toList();

    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Permohonan Penitipan'),
          const SizedBox(height: 5),
          const Text(
            'Daftar permohonan yang masuk dan telah disetujui otomatis.',
            style: TextStyle(color: abu, fontSize: 11),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 340,
            child: daftar.isEmpty
                ? _pesanKosong('Belum ada permohonan penitipan.')
                : ListView.separated(
                    primary: false,
                    padding: EdgeInsets.zero,
                    itemCount: daftar.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) =>
                        _kartuRequest(daftar[index]),
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DAFTAR BARANG YANG SEDANG DITITIPKAN
  // ==========================================

  Widget _bagianPenitipan() {
    final daftar = requests.where((r) {
      return (r['status'] ?? '').toString().toLowerCase() == 'checked_in';
    }).toList();

    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Penitipan Berlangsung'),
          const SizedBox(height: 5),
          const Text(
            'Barang yang saat ini berstatus sedang dititipkan.',
            style: TextStyle(color: abu, fontSize: 11),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 340,
            child: daftar.isEmpty
                ? _pesanKosong('Belum ada barang yang sedang dititipkan.')
                : ListView.separated(
                    primary: false,
                    padding: EdgeInsets.zero,
                    itemCount: daftar.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) =>
                        _kartuRequest(daftar[index]),
                  ),
          ),
        ],
      ),
    );
  }

  // RIWAYAT PEMBAYARAN
  // ==========================================

  Widget _bagianPembayaran() {
    final daftar = requests.where((r) => r['payment'] is Map).toList();

    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulBagian('Riwayat Pembayaran'),
          const SizedBox(height: 5),
          const Text(
            'Pembayaran QRIS berdasarkan data transaksi dari server.',
            style: TextStyle(color: abu, fontSize: 11),
          ),
          const SizedBox(height: 12),
          if (daftar.isEmpty)
            _pesanKosong('Belum ada data pembayaran.')
          else
            ...daftar.map((r) {
              final payment = Map<String, dynamic>.from(r['payment'] as Map);
              final status = (payment['status'] ?? 'unknown')
                  .toString()
                  .toLowerCase();
              final warna = status == 'paid' ? hijauMuda : kuning;
              final nominal = double.tryParse(
                    payment['amount']?.toString() ?? '0',
                  ) ??
                  0;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAF8),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFFE3E9E5)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFE8F3EE),
                      child: Icon(Icons.qr_code_2, color: hijau),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            payment['payment_code']?.toString() ??
                                r['request_code']?.toString() ??
                                'Pembayaran',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${r['item_name'] ?? 'Barang'} • QRIS',
                            style: const TextStyle(color: abu, fontSize: 11),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            rupiah(nominal),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: warna.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status == 'paid'
                            ? 'Lunas'
                            : status == 'pending'
                                ? 'Menunggu'
                                : status,
                        style: TextStyle(
                          color: warna,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  
  
// FUNGSI UBAH STATUS
Future<void> _ubahStatusRequest(
  Map<String, dynamic> requestData,
  String statusBaru,
) async {
  final requestId = int.tryParse(
    requestData['id']?.toString() ?? '',
  );

  if (requestId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ID permohonan tidak ditemukan.'),
        backgroundColor: merah,
      ),
    );
    return;
  }

  if (sedangMemprosesStatus) return;

  setState(() {
    sedangMemprosesStatus = true;
  });

  try {
    final response = await ApiService.updateOwnerRequestStatus(
      requestId: requestId,
      status: statusBaru,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          response['message']?.toString() ??
              'Status penitipan berhasil diperbarui.',
        ),
        backgroundColor: hijau,
      ),
    );

    await ambilData();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal memperbarui status: $e'),
        backgroundColor: merah,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        sedangMemprosesStatus = false;
      });
    }
  }
}
  Widget _kartuRequest(Map<String, dynamic> r) {
    final status = (r['status'] ?? '-').toString();
    final userData = r['user'] is Map
        ? Map<String, dynamic>.from(r['user'] as Map)
        : <String, dynamic>{};
    final placeData = r['storage_place'] is Map
        ? Map<String, dynamic>.from(r['storage_place'] as Map)
        : <String, dynamic>{};
    final slotData = r['storage_slot'] is Map
        ? Map<String, dynamic>.from(r['storage_slot'] as Map)
        : <String, dynamic>{};
    final paymentData = r['payment'] is Map
        ? Map<String, dynamic>.from(r['payment'] as Map)
        : <String, dynamic>{};

    final tanggalMulai = r['start_date']?.toString() ?? '-';
    final tanggalSelesai = r['end_date']?.toString() ?? '-';
    final total = double.tryParse(
          (r['total_price'] ?? paymentData['amount'] ?? '0').toString(),
        ) ??
        0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF8),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE3E9E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r['item_name']?.toString() ?? 'Barang',
                  style: const TextStyle(
                    color: teks,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _warnaStatus(status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _namaStatus(status),
                  style: TextStyle(
                    color: _warnaStatus(status),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          _barisInfoRequest(
            Icons.confirmation_number_outlined,
            'Kode',
            r['request_code']?.toString() ?? '-',
          ),
          _barisInfoRequest(
            Icons.person_outline,
            'Pelanggan',
            userData['name']?.toString() ?? '-',
          ),
          _barisInfoRequest(
            Icons.store_outlined,
            'Tempat',
            placeData['name']?.toString() ?? '-',
          ),
          _barisInfoRequest(
            Icons.inventory_2_outlined,
            'Slot',
            slotData['slot_code']?.toString() ??
                slotData['name']?.toString() ??
                '-',
          ),
          _barisInfoRequest(
            Icons.calendar_month_outlined,
            'Periode',
            '$tanggalMulai s.d. $tanggalSelesai',
          ),
          _barisInfoRequest(
            Icons.payments_outlined,
            'Total',
            rupiah(total),
          ),
  
  if (status.toLowerCase() == 'approved') ...[
  const SizedBox(height: 12),
  SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: sedangMemprosesStatus
          ? null
          : () => _ubahStatusRequest(r, 'checked_in'),
      icon: const Icon(Icons.inventory_2_outlined),
      label: const Text('Konfirmasi Barang Masuk'),
      style: ElevatedButton.styleFrom(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    ),
  ),
] else if (status.toLowerCase() == 'checked_in') ...[
  const SizedBox(height: 12),
  SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: sedangMemprosesStatus
          ? null
          : () => _ubahStatusRequest(r, 'checked_out'),
      icon: const Icon(Icons.check_circle_outline),
      label: const Text('Konfirmasi Barang Keluar'),
      style: ElevatedButton.styleFrom(
        backgroundColor: biru,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    ),
  ),
],
          
        ],
      ),
    );
  }

  Widget _barisInfoRequest(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: abu),
          const SizedBox(width: 7),
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: const TextStyle(color: abu, fontSize: 10),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: teks,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pesanKosong(String pesan) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Center(
        child: Text(
          pesan,
          textAlign: TextAlign.center,
          style: const TextStyle(color: abu, fontSize: 12),
        ),
      ),
    );
  }

  String _namaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Disetujui';
      case 'checked_in':
        return 'Dititipkan';
      case 'checked_out':
      case 'completed':
      case 'complete':
      case 'selesai':
        return 'Selesai';
      case 'cancelled':
      case 'canceled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color _warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return kuning;
      case 'approved':
        return hijau;
      case 'checked_in':
        return kuning;
      case 'checked_out':
      case 'completed':
      case 'complete':
      case 'selesai':
        return biru;
      case 'cancelled':
      case 'canceled':
        return merah;
      default:
        return abu;
    }
  }

  Widget _kartuPutih({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE3E9E5)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  Widget _judulBagian(String judul) {
    return Text(
      judul,
      style: const TextStyle(
        color: teks,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _StatusData {
  final String nama;
  final int jumlah;
  final Color warna;

  const _StatusData(this.nama, this.jumlah, this.warna);
}

class _DonutPainter extends CustomPainter {
  final List<_StatusData> data;

  _DonutPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 68.0;
    const stroke = 19.0;

    final background = Paint()
      ..color = const Color(0xFFF2F5F3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawCircle(center, radius, background);

    final total = data.fold<int>(
      0,
      (sum, item) => sum + item.jumlah,
    );

    if (total == 0) return;

    double start = -3.1415926535 / 2;

    for (final item in data) {
      if (item.jumlah == 0) continue;

      final sweep =
          item.jumlah / total * 2 * 3.1415926535;

      final paint = Paint()
        ..color = item.warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep - 0.025,
        false,
        paint,
      );

      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}