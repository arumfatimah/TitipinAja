import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'pembayaran_page.dart';
import 'dart:typed_data';


class EstimasiBiayaPage extends StatefulWidget {
  const EstimasiBiayaPage({
    super.key,
    required this.namaBarang,
required this.kategori,
required this.berat,
required this.catatan,
this.foto,
required this.namaTempat,
    required this.ukuranSlot,
    required this.hargaPerHari,
    required this.jumlah,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.metodeSerah,
    required this.customerLatitude,
    required this.customerLongitude,
   required this.storagePlaceId,
required this.storageSlotId,
required this.storageLatitude,
required this.storageLongitude,
    this.jarakKm,
    this.alamatTempat,
    this.alamatPenjemputan = '',
  });

 final String namaBarang;
final String kategori;
final String berat;
final String catatan;
final XFile? foto;
final String namaTempat;
  final String ukuranSlot;
  final int hargaPerHari;
  final int jumlah;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final String metodeSerah;

  final double? customerLatitude;
  final double? customerLongitude;
final int storagePlaceId;
final int storageSlotId;
final double storageLatitude;
final double storageLongitude;

  final double? jarakKm;
  final String? alamatTempat;
  final String alamatPenjemputan;

  @override
  State<EstimasiBiayaPage> createState() =>
      _EstimasiBiayaPageState();
}

class _EstimasiBiayaPageState extends State<EstimasiBiayaPage> {
  double? jarakKm;
  int? durasiMenit;
  int? biayaKurirApi;

  bool sedangMenghitung = false;
  String? pesanError;

  @override
  void initState() {
    super.initState();
    jarakKm = widget.jarakKm;
  }

  int get jumlahHari {
    final mulai = DateTime(
      widget.tanggalMulai.year,
      widget.tanggalMulai.month,
      widget.tanggalMulai.day,
    );

    final selesai = DateTime(
      widget.tanggalSelesai.year,
      widget.tanggalSelesai.month,
      widget.tanggalSelesai.day,
    );

    return selesai.difference(mulai).inDays;
  }

  int get biayaPenyimpanan {
    var sisa = jumlahHari;

    if (sisa <= 0) return 0;

    final bulan = sisa ~/ 30;
    sisa %= 30;

    final minggu = sisa ~/ 7;
    sisa %= 7;

    final biayaBulan =
        bulan * 30 * widget.hargaPerHari * 0.8;

    final biayaMinggu =
        minggu * 7 * widget.hargaPerHari * 0.9;

    final biayaHarian = sisa * widget.hargaPerHari;

    return ((biayaBulan + biayaMinggu + biayaHarian) *
            widget.jumlah)
        .round();
  }

  int? get biayaKurir {
    if (widget.metodeSerah != 'courier') return 0;

    if (jarakKm == null) return null;

    // Gunakan tarif yang dikembalikan Laravel.
    if (biayaKurirApi != null) return biayaKurirApi;

    if (jarakKm! <= 5) return 0;

    final kmBerbayar = (jarakKm! - 5).ceil();

    return 13000 + ((kmBerbayar - 1) * 3000);
  }

  int get totalBiaya =>
      biayaPenyimpanan + (biayaKurir ?? 0);

  String rupiah(int angka) {
    final teks = angka.toString();
    final hasil = StringBuffer();

    for (var i = 0; i < teks.length; i++) {
      hasil.write(teks[i]);

      final sisa = teks.length - i - 1;

      if (sisa > 0 && sisa % 3 == 0) {
        hasil.write('.');
      }
    }

    return 'Rp$hasil';
  }

  String formatTanggal(DateTime tanggal) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${tanggal.day} '
        '${bulan[tanggal.month - 1]} '
        '${tanggal.year}';
  }

  // Menghitung jarak rute jalan melalui Laravel API dan OSRM.
  Future<void> hitungJarakOtomatis() async {
    if (widget.customerLatitude == null ||
        widget.customerLongitude == null) {
      setState(() {
        pesanError = 'Lokasi GPS pelanggan belum tersedia. '
            'Silakan kembali dan tentukan lokasi pelanggan.';
      });
      return;
    }

    if (widget.storagePlaceId <= 0) {
      setState(() {
        pesanError = 'ID tempat penyimpanan tidak valid.';
      });
      return;
    }

    if (widget.customerLatitude! < -90 ||
        widget.customerLatitude! > 90 ||
        widget.customerLongitude! < -180 ||
        widget.customerLongitude! > 180 ||
        widget.storageLatitude < -90 ||
        widget.storageLatitude > 90 ||
        widget.storageLongitude < -180 ||
        widget.storageLongitude > 180) {
      setState(() {
        pesanError = 'Koordinat lokasi tidak valid.';
      });
      return;
    }

    setState(() {
      sedangMenghitung = true;
      pesanError = null;
    });

    try {
      final response = await ApiService.estimateCourier(
        storagePlaceId: widget.storagePlaceId,
        customerLatitude: widget.customerLatitude!,
        customerLongitude: widget.customerLongitude!,
      );

      final data = response['data'];

      if (data == null || data is! Map) {
        throw Exception('Data estimasi dari server tidak valid.');
      }

      final jarak = (data['distance_km'] as num).toDouble();
      final waktu = (data['duration_minutes'] as num).toInt();
      final ongkir = (data['delivery_fee'] as num).toInt();

      if (jarak < 0 || waktu < 0 || ongkir < 0) {
        throw Exception('Hasil perhitungan dari server tidak valid.');
      }

      if (!mounted) return;

      setState(() {
        jarakKm = jarak;
        durasiMenit = waktu;
        biayaKurirApi = ongkir;
        sedangMenghitung = false;
        pesanError = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jarak dan ongkir berhasil dihitung!'),
          backgroundColor: Color(0xFF16865B),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMenghitung = false;
        pesanError = 'Gagal menghitung jarak. $e';
      });
    }
  }

  Widget _panel(String judul, List<Widget> isi) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...isi,
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF70757A),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              nilai,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF202124),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final durasiValid = jumlahHari > 0;

    final jarakBelumAda =
        widget.metodeSerah == 'courier' && jarakKm == null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Estimasi Biaya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF202124),
        elevation: 0,
      ),
      body: SafeArea(
        child: !durasiValid
            ? const Center(
                child: Text(
                  'Tanggal selesai harus setelah tanggal mulai.',
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _panel(
                    'Ringkasan Penitipan',
                    [
                      _baris('Nama barang', widget.namaBarang),
                      _baris('Tempat penyimpanan', widget.namaTempat),

                      if (widget.alamatTempat != null &&
                          widget.alamatTempat!.isNotEmpty)
                        _baris('Alamat tempat penyimpanan', widget.alamatTempat!),
                      if (widget.metodeSerah == 'courier')
                        _baris('Alamat penjemputan', widget.alamatPenjemputan),

                      _baris('Ukuran slot', widget.ukuranSlot),
                      _baris('Jumlah barang', '${widget.jumlah}'),
                      _baris(
                        'Tanggal mulai',
                        formatTanggal(widget.tanggalMulai),
                      ),
                      _baris(
                        'Tanggal selesai',
                        formatTanggal(widget.tanggalSelesai),
                      ),
                      _baris('Durasi', '$jumlahHari hari'),
                      _baris(
                        'Metode serah terima',
                        widget.metodeSerah == 'courier'
                            ? 'Menggunakan kurir'
                            : 'Antar sendiri',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Bagian perhitungan jarak kurir
                  if (widget.metodeSerah == 'courier') ...[
                    _panel(
                      'Estimasi Jarak Kurir',
                      [
                        const Text(
                          'Hitung jarak perjalanan dari lokasi pelanggan '
                          'ke tempat penyimpanan menggunakan rute jalan.',
                          style: TextStyle(
                            color: Color(0xFF70757A),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: sedangMenghitung
                                ? null
                                : hitungJarakOtomatis,
                            icon: sedangMenghitung
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.my_location),
                            label: Text(
                              sedangMenghitung
                                  ? 'Sedang menghitung...'
                                  : 'Hitung Jarak Otomatis dari GPS',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF16865B),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),

                        if (pesanError != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            pesanError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ],

                        if (jarakKm != null) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          _baris(
                            'Jarak rute jalan',
                            '${jarakKm!.toStringAsFixed(2)} km',
                          ),
                          _baris(
                            'Estimasi waktu',
                            durasiMenit == null
                                ? '-'
                                : '$durasiMenit menit',
                          ),
                          const Text(
                            'Jarak dihitung berdasarkan rute jalan, '
                            'bukan garis lurus GPS.',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  _panel(
                    'Rincian Biaya',
                    [
                      _baris(
                        'Tarif slot per hari',
                        '${rupiah(widget.hargaPerHari)} × ${widget.jumlah}',
                      ),
                      _baris(
                        'Biaya penyimpanan',
                        rupiah(biayaPenyimpanan),
                      ),

                      if (widget.metodeSerah == 'courier') ...[
                        _baris(
                          'Jarak perkiraan',
                          jarakKm == null
                              ? 'Belum tersedia'
                              : '${jarakKm!.toStringAsFixed(2)} km',
                        ),
                        _baris(
                          'Biaya kurir',
                          biayaKurir == null
                              ? 'Belum dapat dihitung'
                              : rupiah(biayaKurir!),
                        ),
                      ] else
                        _baris(
                          'Biaya antar sendiri',
                          rupiah(0),
                        ),

                      const Divider(height: 28),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Estimasi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            jarakBelumAda
                                ? 'Menunggu jarak'
                                : rupiah(totalBiaya),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16865B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  if (jarakBelumAda) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Jarak ke tempat penyimpanan belum tersedia. '
                      'Hitung jarak terlebih dahulu agar biaya kurir '
                      'dapat ditentukan.',
                      style: TextStyle(
                        color: Colors.deepOrange,
                        fontSize: 12,
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  const Text(
                    'Catatan: Diskon penyimpanan 20% berlaku '
                    'untuk setiap 30 hari penuh dan 10% untuk '
                    'setiap 7 hari penuh. Lima kilometer pertama '
                    'kurir gratis. Setelah itu, km berbayar '
                    'pertama Rp13.000 dan setiap km berikutnya '
                    'Rp3.000.',
                    style: TextStyle(
                      color: Color(0xFF70757A),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                     

onPressed: (jarakBelumAda || sedangMenghitung)

    ? null
    : () async {
        final messenger = ScaffoldMessenger.of(context);

        try {
          if (widget.metodeSerah == 'courier' &&
              widget.alamatPenjemputan.trim().isEmpty) {
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Alamat penjemputan harus diisi.'),
              ),
            );
            return;
          }

          final hasil = await ApiService.createStorageRequest(
            storagePlaceId: widget.storagePlaceId,
            storageSlotId: widget.storageSlotId,
            itemName: widget.namaBarang,
            itemCategory: widget.kategori,
            quantity: widget.jumlah,
            startDate: widget.tanggalMulai,
            endDate: widget.tanggalSelesai,
            estimatedWeight: double.tryParse(
              widget.berat.replaceAll(',', '.'),
            ),
            specialNotes: widget.catatan,
            photo: widget.foto,
            deliveryMethod: widget.metodeSerah,
            pickupAddress: widget.metodeSerah == 'courier'
                ? widget.alamatPenjemputan
                : null,
            pickupLatitude: widget.metodeSerah == 'courier'
                ? widget.customerLatitude
                : null,
            pickupLongitude: widget.metodeSerah == 'courier'
                ? widget.customerLongitude
                : null,
            distanceKm: widget.metodeSerah == 'courier'
                ? jarakKm
                : null,
            deliveryFee: widget.metodeSerah == 'courier'
    ? (biayaKurir ?? 0)
    : 0,
          );

          if (!mounted) return;

          // Mengambil ID permohonan dari Laravel
          final data = hasil['data'];

          if (data is! Map) {
            throw Exception('Data permohonan tidak ditemukan.');
          }

          final requestId = int.tryParse(
            data['id'].toString(),
          );

          if (requestId == null) {
            throw Exception('ID permohonan tidak valid.');
          }

          // Membuka halaman pembayaran
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PembayaranPage(
                storageRequestId: requestId,
              ),
            ),
          );
        } catch (e) {
          if (!mounted) return;

          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'Gagal melanjutkan pembayaran: $e',
              ),
            ),
          );
        }
      },




                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16865B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Lanjutkan',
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
