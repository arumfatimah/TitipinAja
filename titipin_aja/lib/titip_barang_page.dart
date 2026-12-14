
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';


import 'api_service.dart';
import 'pilih_durasi_page.dart';

class TitipBarangPage extends StatefulWidget {
  const TitipBarangPage({super.key});

  @override
  State<TitipBarangPage> createState() => _TitipBarangPageState();
}

class _TitipBarangPageState extends State<TitipBarangPage> {
  // DATA TEMPAT PENYIMPANAN DARI LARAVEL
  Map<String, dynamic>? tempatPenyimpanan;
  List<dynamic> daftarSlot = [];
  List<Map<String, dynamic>> slotAvailability = [];
  Map<String, dynamic>? slotTerpilih;
  bool sedangMemuatTempat = false;
  bool sedangMemuatKetersediaan = false;
  DateTime tanggalMulai = DateUtils.dateOnly(DateTime.now());
  late DateTime tanggalSelesai;

  final _formKey = GlobalKey<FormState>();

  final namaBarangController = TextEditingController();
  final jumlahController = TextEditingController(text: '1');
  final beratController = TextEditingController(text: '10');
  final catatanController = TextEditingController();
  final alamatPenjemputanController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  final Color hijau = const Color(0xFF1F7A5A);
  final Color kuning = const Color(0xFFF5B700);

  String? kategoriBarang;
  String? ukuranBarang;

  Position? posisiPelanggan;
  bool sedangMencariLokasi = false;

  XFile? fotoBarang;
  Uint8List? fotoBarangBytes;

  final List<String> kategori = [
    'Buku & perlengkapan',
    'Pakaian',
    'Elektronik',
    'Perabot',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    tanggalSelesai = tanggalMulai.add(const Duration(days: 7));
    ambilDataTempat();
  }

  
Future<void> ambilDataTempat() async {
  setState(() {
    sedangMemuatTempat = true;
  });

  try {
    final hasil = await ApiService.getStoragePlaces();
    final data = hasil['data'];
    debugPrint('HASIL API TEMPAT: $hasil');
debugPrint('DATA TEMPAT: $data');
debugPrint('TIPE DATA: ${data.runtimeType}');

    if (data is! List || data.isEmpty) {
      throw Exception('Data tempat penyimpanan belum tersedia.');
    }

    // PILIH TEMPAT DEMO ID 6
    Map<String, dynamic>? tempatAktif;

    for (final item in data) {
      if (item is Map &&
          item['id']?.toString() == '6' &&
          item['status']?.toString() == 'active') {
        tempatAktif = Map<String, dynamic>.from(item);
        break;
      }
    }
    for (final item in data) {
  debugPrint('ID TEMPAT DITEMUKAN: ${item['id']}');
  debugPrint('STATUS TEMPAT: ${item['status']}');

  if (item is Map &&
      item['id']?.toString() == '6' &&
      item['status']?.toString() == 'active') {
    tempatAktif = Map<String, dynamic>.from(item);
    break;
  }
}

    if (tempatAktif == null) {
      throw Exception(
        'Tempat Uji Otomatis (ID 6) tidak ditemukan atau tidak aktif.',
      );
    }

    // PERIKSA KOORDINAT TEMPAT DEMO
    final latitude = num.tryParse(
      tempatAktif['latitude']?.toString() ?? '',
    );

    final longitude = num.tryParse(
      tempatAktif['longitude']?.toString() ?? '',
    );

    if (latitude == null || longitude == null) {
      throw Exception(
        'Koordinat Tempat Uji Otomatis belum tersedia di server.',
      );
    }

    // AMBIL SLOT PENYIMPANAN
    final slots = tempatAktif['storage_slots'];

    if (!mounted) return;

    setState(() {
      tempatPenyimpanan = tempatAktif;
      daftarSlot = slots is List ? slots : [];
    });

    await periksaKetersediaanSlot();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          e.toString().replaceFirst('Exception: ', ''),
        ),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        sedangMemuatTempat = false;
      });
    }
  }
}


  String formatTanggal(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}/'
        '${tanggal.month.toString().padLeft(2, '0')}/'
        '${tanggal.year}';
  }

  Future<void> pilihTanggal(bool pilihMulai) async {
    final tanggalAwal = DateUtils.dateOnly(DateTime.now());
    final hasil = await showDatePicker(
      context: context,
      initialDate: pilihMulai ? tanggalMulai : tanggalSelesai,
      firstDate: tanggalAwal,
      lastDate: tanggalAwal.add(const Duration(days: 365)),
    );

    if (hasil == null || !mounted) return;

    setState(() {
      final tanggal = DateUtils.dateOnly(hasil);
      if (pilihMulai) {
        tanggalMulai = tanggal;
        if (!tanggalSelesai.isAfter(tanggalMulai)) {
          tanggalSelesai = tanggalMulai.add(const Duration(days: 1));
        }
      } else if (tanggal.isAfter(tanggalMulai)) {
        tanggalSelesai = tanggal;
      }
      slotTerpilih = null;
      ukuranBarang = null;
    });

    await periksaKetersediaanSlot();
  }

  Future<void> periksaKetersediaanSlot() async {
    final placeId = int.tryParse(
      tempatPenyimpanan?['id']?.toString() ?? '',
    );
    if (placeId == null || !tanggalSelesai.isAfter(tanggalMulai)) return;

    setState(() {
      sedangMemuatKetersediaan = true;
      slotAvailability = [];
      slotTerpilih = null;
      ukuranBarang = null;
    });

    try {
      final hasil = await ApiService.checkSlotAvailability(
        storagePlaceId: placeId,
        startDate: tanggalMulai,
        endDate: tanggalSelesai,
      );
      final data = hasil['data'];
      final slots = data is Map ? data['slots'] : null;

      if (!mounted) return;
      setState(() {
        slotAvailability = slots is List
            ? slots
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
            : [];
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memeriksa ketersediaan: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMemuatKetersediaan = false);
      }
    }
  }

  Widget pilihanTanggal({
    required String label,
    required DateTime tanggal,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(
                fontSize: 11, color: Color(0xFF64748B),
              )),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatTanggal(tanggal),
                      style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(Icons.calendar_month, size: 17, color: hijau),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bagianKetersediaanSlot() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih tanggal dan slot penyimpanan',
            style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w800,
              color: Color(0xFF172033),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ketersediaan slot diperiksa sesuai periode penitipan.',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              pilihanTanggal(
                label: 'Tanggal mulai',
                tanggal: tanggalMulai,
                onTap: () => pilihTanggal(true),
              ),
              const SizedBox(width: 10),
              pilihanTanggal(
                label: 'Tanggal selesai',
                tanggal: tanggalSelesai,
                onTap: () => pilihTanggal(false),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (sedangMemuatKetersediaan)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (slotAvailability.isEmpty)
            const Text(
              'Belum ada data slot untuk periode ini.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            )
          else
            ...slotAvailability.map((slot) {
              final tersedia = slot['status']?.toString() == 'available' &&
                  (slot['is_available'] == true ||
                   slot['is_available']?.toString() == '1');
              final dipilih = slotTerpilih?['id']?.toString() ==
                  slot['id']?.toString();
              final penuh = !tersedia;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: penuh
                      ? null
                      : () {
                          setState(() {
                            slotTerpilih = slot;
                            ukuranBarang = slot['size']?.toString();
                          });
                        },
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: penuh
                          ? const Color(0xFFFFF1F0)
                          : dipilih
                              ? const Color(0xFFE6F4EE)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: dipilih
                            ? hijau
                            : penuh
                                ? const Color(0xFFFECACA)
                                : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          dipilih
                              ? Icons.radio_button_checked
                              : penuh
                                  ? Icons.block
                                  : Icons.radio_button_off,
                          color: penuh ? Colors.red : hijau,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                slot['slot_name']?.toString() ??
                                    'Slot ${slot['size']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Sisa ${slot['remaining'] ?? 0} dari '
                                '${slot['capacity'] ?? 0} • '
                                'Rp ${slot['price_per_day'] ?? 0}/hari',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          penuh ? 'Penuh' : 'Tersedia',
                          style: TextStyle(
                            color: penuh ? Colors.red : hijau,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          if (slotTerpilih != null) ...[
            const SizedBox(height: 4),
            Text(
              'Slot dipilih: ${slotTerpilih!['slot_name']}',
              style: TextStyle(
                color: hijau, fontSize: 12, fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
void dispose() {
  namaBarangController.dispose();
  jumlahController.dispose();
  beratController.dispose();
  catatanController.dispose();
  alamatPenjemputanController.dispose();
  super.dispose();
}
  // GPS PELANGGAN
  Future<void> ambilLokasi() async {
    setState(() {
      sedangMencariLokasi = true;
    });

    try {
      final layananAktif =
          await Geolocator.isLocationServiceEnabled();

      if (!layananAktif) {
        throw Exception('GPS belum aktif. Aktifkan lokasi HP kamu.');
      }

      LocationPermission izin =
          await Geolocator.checkPermission();

      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }

      if (izin == LocationPermission.denied) {
        throw Exception('Izin lokasi belum diberikan.');
      }

      if (izin == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Aktifkan melalui pengaturan aplikasi.',
        );
      }

      final posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );

      if (!mounted) return;

      setState(() {
        posisiPelanggan = posisi;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi berhasil ditemukan!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMencariLokasi = false;
        });
      }
    }
  }

  // PILIH FOTO BARANG
  Future<void> pilihFoto() async {
    try {
      final XFile? hasil = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
      );

      if (hasil != null && mounted) {
        final bytes = await hasil.readAsBytes();
        if (!mounted) return;
        setState(() {
          fotoBarang = hasil;
          fotoBarangBytes = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih foto barang: $e'),
        ),
      );
    }
  }

  // LABEL FORM
  Widget labelForm(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF475569),
        ),
      ),
    );
  }

  // DEKORASI INPUT
  InputDecoration dekorasiInput({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF9CA3AF),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE5E7EB),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE5E7EB),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hijau,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  // PILIH UKURAN
  Widget pilihanUkuran(String ukuran, String kapasitas) {
    final dipilih = ukuranBarang == ukuran;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(25),
        onTap: () {
          setState(() {
            ukuranBarang = ukuran;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 3,
          ),
          decoration: BoxDecoration(
            color: dipilih
                ? const Color(0xFFE6F4EE)
                : Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: dipilih
                  ? hijau
                  : const Color(0xFFDDE1E5),
            ),
          ),
          child: Text(
            '$ukuran • $kapasitas UR',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: dipilih ? hijau : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  // STEPPER
  Widget stepper() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 13),
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  '1 Barang',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1F7A5A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '2 Durasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '3 Konfirmasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(height: 3, color: hijau),
              ),
              Expanded(
                child: Container(
                  height: 3,
                  color: const Color(0xFFE5E7EB),
                ),
              ),
              Expanded(
                child: Container(
                  height: 3,
                  color: const Color(0xFFE5E7EB),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KAPASITAS
  Widget kapasitasCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kapasitas tersedia',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sedangMemuatTempat
                ? 'Memuat data tempat penyimpanan...'
                : tempatPenyimpanan == null
                    ? 'Tempat penyimpanan belum tersedia.'
                    : 'Pilih slot berdasarkan tanggal penitipan pada bagian atas.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF89919C),
            ),
          ),
        ],
      ),
    );
  }

  // FOTO CARD
  Widget fotoCard() {
    return InkWell(
      onTap: pilihFoto,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFB9DCCB),
          ),
        ),
        child: fotoBarangBytes == null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    color: hijau,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tambahkan foto',
                    style: TextStyle(
                      color: hijau,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      fotoBarangBytes!,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ketuk untuk mengganti foto',
                    style: TextStyle(
                      color: hijau,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // LOKASI PELANGGAN
  Widget lokasiCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lokasi penjemputan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Tentukan lokasi barang yang akan dijemput.',
          style: TextStyle(
            color: Color(0xFF89919C),
            fontSize: 12,
          ),
        ),
        labelForm('Alamat lengkap penjemputan'),
TextFormField(
  controller: alamatPenjemputanController,
  maxLines: 3,
  textCapitalization: TextCapitalization.sentences,
  decoration: dekorasiInput(
    hint: 'Contoh: Jalan Ketintang No. 10, Surabaya',
  ).copyWith(
    prefixIcon: const Icon(Icons.location_on_outlined),
    alignLabelWithHint: true,
  ),
),
const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: sedangMencariLokasi ? null : ambilLokasi,
            style: OutlinedButton.styleFrom(
              foregroundColor: hijau,
              side: const BorderSide(
                color: Color(0xFFB8C4BF),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            icon: sedangMencariLokasi
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.my_location, size: 18),
            label: Text(
              sedangMencariLokasi
                  ? 'Mencari lokasi...'
                  : 'Gunakan Lokasi Saya',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: posisiPelanggan == null
              ? const Text(
                  'Lokasi belum ditentukan.',
                  style: TextStyle(
                    color: Color(0xFF89919C),
                    fontSize: 12,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: hijau,
                          size: 19,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Lokasi berhasil ditemukan',
                          style: TextStyle(
                            color: hijau,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'Latitude: ${posisiPelanggan!.latitude}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Longitude: ${posisiPelanggan!.longitude}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
// VALIDASI DAN LANJUT KE HALAMAN DURASI
void lanjutkan() {
  if (fotoBarang == null || fotoBarangBytes == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto barang wajib ditambahkan terlebih dahulu.'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  debugPrint('========== CEK LANJUTAN ==========');
debugPrint('TEMPAT PENYIMPANAN: $tempatPenyimpanan');
debugPrint('DAFTAR SLOT: $daftarSlot');
debugPrint('GPS PELANGGAN: $posisiPelanggan');
debugPrint('=================================');
  if (!_formKey.currentState!.validate()) return;

  if (kategoriBarang == null || ukuranBarang == null || slotTerpilih == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pilih kategori dan slot penyimpanan terlebih dahulu.',
        ),
      ),
    );
    return;
  }

 

  if (tempatPenyimpanan == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tempat penyimpanan belum tersedia.'),
      ),
    );
    return;
  }

  // Ambil ID dan koordinat tempat penyimpanan
  final storagePlaceId =
      int.tryParse(tempatPenyimpanan!['id'].toString());

  final storageLatitude = num.tryParse(
    tempatPenyimpanan!['latitude'].toString(),
  )?.toDouble();

  final storageLongitude = num.tryParse(
    tempatPenyimpanan!['longitude'].toString(),
  )?.toDouble();

  if (storagePlaceId == null ||
      storageLatitude == null ||
      storageLongitude == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'ID atau koordinat tempat penyimpanan belum tersedia.',
        ),
      ),
    );
    return;
  }

  // Slot sudah dipilih dan diperiksa berdasarkan periode tanggal.
  final slot = slotTerpilih!;
  final sisaSlot = int.tryParse(slot['remaining']?.toString() ?? '') ?? 0;
  final jumlahBarang = int.tryParse(jumlahController.text) ?? 1;

  if (sisaSlot < jumlahBarang) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sisa kapasitas slot tidak mencukupi jumlah barang.'),
      ),
    );
    return;
  }

  final storageSlotId = int.tryParse(slot['id'].toString());
  if (storageSlotId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ID slot penyimpanan tidak valid.'),
      ),
    );
    return;
  }

  // Ambil harga slot dari Laravel
  final hargaPerHari = (num.tryParse(
    slot['price_per_day'].toString(),
  ) ?? 0).toInt();

  if (hargaPerHari <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Harga penyimpanan belum tersedia.'),
      ),
    );
    return;
  }

  // Pindah ke halaman pilih durasi
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PilihDurasiPage(
        namaBarang: namaBarangController.text,
        kategori: kategoriBarang!,
        jumlah: jumlahController.text,
        ukuran: ukuranBarang!,
        berat: beratController.text,
        catatan: catatanController.text,
        foto: fotoBarang,
        alamatPenjemputan: alamatPenjemputanController.text.trim(),
        

        // GPS pelanggan
        latitude: posisiPelanggan?.latitude,
        longitude: posisiPelanggan?.longitude,

        // Data tempat penyimpanan
        namaTempat:
            tempatPenyimpanan!['name']?.toString() ?? '',
        alamatTempat:
            tempatPenyimpanan!['address']?.toString() ?? '',
        hargaPerHari: hargaPerHari,

        // Data untuk perhitungan ongkir
        storagePlaceId: storagePlaceId,
        storageLatitude: storageLatitude,
        storageLongitude: storageLongitude,
        storageSlotId: storageSlotId,
        tanggalMulai: tanggalMulai,
        tanggalSelesai: tanggalSelesai,
      ),
    ),
  );
}

  // KONTEN KOLOM KIRI
  Widget kolomKiri() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelForm('Nama barang'),
        TextFormField(
          controller: namaBarangController,
          decoration: dekorasiInput(
            hint: 'Contoh: Kardus buku',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Nama barang harus diisi';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        labelForm('Kategori barang'),
        DropdownButtonFormField<String>(
          value: kategoriBarang,
          isExpanded: true,
          decoration: dekorasiInput(),
          hint: const Text(
            'Pilih kategori barang',
            style: TextStyle(fontSize: 13),
          ),
          items: kategori.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              kategoriBarang = value;
            });
          },
        ),
        const SizedBox(height: 18),

        labelForm('Jumlah barang'),
        TextFormField(
          controller: jumlahController,
          keyboardType: TextInputType.number,
          decoration: dekorasiInput(
            hint: 'Masukkan jumlah',
          ),
          validator: (value) {
            final jumlah = int.tryParse(value ?? '');
            if (jumlah == null || jumlah < 1) {
              return 'Jumlah minimal 1';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        labelForm('Paket ukuran'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFB9DCCB)),
          ),
          child: Text(
            ukuranBarang == null
                ? 'Pilih slot penyimpanan terlebih dahulu.'
                : 'Ukuran ${ukuranBarang!} dipilih dari slot tersedia.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ukuranBarang == null ? Colors.grey : hijau,
            ),
          ),
        ),
        const SizedBox(height: 16),
        kapasitasCard(),
      ],
    );
  }

  // KONTEN KOLOM KANAN
  Widget kolomKanan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelForm('Perkiraan berat (kg)'),
        TextFormField(
          controller: beratController,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          decoration: dekorasiInput(
            hint: 'Contoh: 10',
          ),
          validator: (value) {
            final berat = double.tryParse(value ?? '');
            if (berat == null || berat <= 0) {
              return 'Masukkan berat yang valid';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        labelForm('Foto barang'),
        fotoCard(),
        const SizedBox(height: 18),

        labelForm('Catatan khusus'),
        TextFormField(
          controller: catatanController,
          maxLines: 3,
          decoration: dekorasiInput(
            hint: 'Contoh: mudah pecah, elektronik...',
          ),
        ),
        const SizedBox(height: 24),

        lokasiCard(),
      ],
    );
  }

  // TAMPILAN UTAMA
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172033),
        elevation: 0,
        title: const Text(
          'Titip Barang',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.notifications_none,
              color: kuning,
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 750;
          final contentWidth = constraints.maxWidth > 1100
              ? 1050.0
              : constraints.maxWidth;

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  stepper(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 28 : 18,
                        vertical: 22,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            bagianKetersediaanSlot(),
                            const SizedBox(height: 22),
                            const Text(
                              'Ceritakan barangmu',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Lengkapi informasi barang yang ingin kamu titipkan.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 25),

                            if (isDesktop)
                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: kolomKiri()),
                                  const SizedBox(width: 28),
                                  Expanded(child: kolomKanan()),
                                ],
                              )
                            else
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  kolomKiri(),
                                  const SizedBox(height: 22),
                                  kolomKanan(),
                                ],
                              ),

                            const SizedBox(height: 25),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: sedangMemuatTempat ||
                                        sedangMemuatKetersediaan ||
                                        slotTerpilih == null
                                    ? null
                                    : lanjutkan,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: hijau,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  sedangMemuatTempat
                                      ? 'Memuat tempat penyimpanan...'
                                      : 'Lanjut pilih durasi →',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
          );
  }
}