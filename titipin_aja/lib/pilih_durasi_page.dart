
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'estimasi_biaya_page.dart';
import 'dart:typed_data';

class PilihDurasiPage extends StatefulWidget {
  final String namaBarang;
  final String kategori;
  final String jumlah;
  final String ukuran;
  final String berat;
  final String catatan;
  final XFile? foto;
  final double? latitude;
  final double? longitude;

  // Data tempat dan tarif dari Laravel
  final String namaTempat;
  final String alamatTempat;
final String alamatPenjemputan;
final int hargaPerHari;
  final int storagePlaceId;
  final int storageSlotId;
  final double storageLatitude;
  final double storageLongitude;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;

  const PilihDurasiPage({
    super.key,
    required this.namaBarang,
    required this.kategori,
    required this.jumlah,
    required this.ukuran,
    required this.berat,
    required this.catatan,
    this.foto,
    this.latitude,
    this.longitude,
   this.namaTempat = '',
this.alamatTempat = '',
this.alamatPenjemputan = '',
this.hargaPerHari = 0,
    required this.storagePlaceId,
    required this.storageSlotId,
    required this.storageLatitude,
    required this.storageLongitude,
    required this.tanggalMulai,
    required this.tanggalSelesai,
  });

  @override
  State<PilihDurasiPage> createState() => _PilihDurasiPageState();
}

class _PilihDurasiPageState extends State<PilihDurasiPage> {
  final Color hijau = const Color(0xFF1F7A5A);

  late DateTime tanggalMulai;
  late DateTime tanggalSelesai;

  String metodeSerah = 'self';

  int get jumlahHari =>
      tanggalSelesai.difference(tanggalMulai).inDays;

  @override
  void initState() {
    super.initState();
    tanggalMulai = DateUtils.dateOnly(widget.tanggalMulai);
    tanggalSelesai = DateUtils.dateOnly(widget.tanggalSelesai);
  }

  String formatTanggal(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}/'
        '${tanggal.month.toString().padLeft(2, '0')}/'
        '${tanggal.year}';
  }

  Widget ringkasanDurasi() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Periode penitipan',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.calendar_month,
                color: Color(0xFF1F7A5A),
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${formatTanggal(tanggalMulai)} - ${formatTanggal(tanggalSelesai)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Durasi penitipan',
                style: TextStyle(fontSize: 12),
              ),
              Text(
                '$jumlahHari hari',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F7A5A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Text(
            'Durasi dihitung otomatis berdasarkan tanggal yang telah dipilih pada halaman sebelumnya.',
            style: TextStyle(
              fontSize: 10,
              height: 1.5,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget metodeSerahCard(String value, String teks) {
    final dipilih = metodeSerah == value;
    final ambilSendiri = value == 'self';

    return InkWell(
      onTap: () {
        setState(() {
          metodeSerah = value;
        });
      },
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: dipilih ? const Color(0xFFE6F4EE) : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: dipilih ? hijau : const Color(0xFFD1D5DB),
            width: dipilih ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              ambilSendiri
                  ? Icons.store_outlined
                  : Icons.local_shipping_outlined,
              color: hijau,
              size: 25,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teks,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ambilSendiri
                        ? 'Penyewa mengantarkan barang langsung ke lokasi penitipan.'
                        : 'Barang dijemput kurir dari lokasi penjemputan penyewa.',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              dipilih
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: dipilih ? hijau : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // Membuka halaman estimasi biaya
  void lihatEstimasi() {
    if (jumlahHari < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tanggal selesai harus setelah tanggal mulai.',
          ),
        ),
      );
      return;
    }

    if (widget.hargaPerHari <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tarif slot belum tersedia. Periksa data tempat penyimpanan.',
          ),
        ),
      );
      return;
    }

    // Validasi lokasi jika menggunakan kurir
    if (metodeSerah == 'courier') {
      if (widget.alamatPenjemputan.trim().isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Alamat penjemputan harus diisi.'),
    ),
  );
  return;
}
      if (widget.latitude == null ||
          widget.longitude == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Lokasi GPS pelanggan belum tersedia. '
              'Silakan tentukan lokasi terlebih dahulu.',
            ),
          ),
        );
        return;
      }

      if (widget.storagePlaceId <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ID tempat penyimpanan tidak valid.',
            ),
          ),
        );
        return;
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EstimasiBiayaPage(
          namaBarang: widget.namaBarang,
         kategori: widget.kategori,
          berat: widget.berat,
          catatan: widget.catatan,
          foto: widget.foto,
          namaTempat: widget.namaTempat,
          alamatTempat: widget.alamatTempat,
          alamatPenjemputan: widget.alamatPenjemputan,
          ukuranSlot: widget.ukuran,
          hargaPerHari: widget.hargaPerHari,
          jumlah: int.tryParse(widget.jumlah) ?? 1,
          tanggalMulai: tanggalMulai,
          tanggalSelesai: tanggalSelesai,
          metodeSerah: metodeSerah,

          // Koordinat pelanggan
          customerLatitude: widget.latitude,
          customerLongitude: widget.longitude,

         // Identitas dan koordinat tempat penyimpanan
         storagePlaceId: widget.storagePlaceId,
         storageSlotId: widget.storageSlotId,
         storageLatitude: widget.storageLatitude,
         storageLongitude: widget.storageLongitude,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172033),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PELANGGAN',
              style: TextStyle(
                fontSize: 9,
                color: Color(0xFF64748B),
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Durasi Penitipan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: const [
          Icon(
            Icons.notifications,
            color: Color(0xFFF5B700),
          ),
          SizedBox(width: 16),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth > 900
              ? 850.0
              : constraints.maxWidth;

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: lebar,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      13,
                      16,
                      12,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '1 Barang',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: hijau,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '2 Durasi',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: hijau,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Text(
                                '3 Konfirmasi',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 3,
                                color: hijau,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 3,
                                color: hijau,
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
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Durasi Penitipan',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),

                          const SizedBox(height: 15),

                          ringkasanDurasi(),

                          const SizedBox(height: 24),

                          const Text(
                            'Metode Penyerahan Barang',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'Pilih bagaimana barang akan diserahkan ke tempat penitipan.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),

                          const SizedBox(height: 14),

                          metodeSerahCard(
                            'self',
                            'Ambil/Antar Sendiri',
                          ),

                          const SizedBox(height: 10),

                          metodeSerahCard(
                            'courier',
                            'Jemput Barang',
                          ),

                          if (metodeSerah == 'courier') ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: Color(0xFF1F7A5A),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      widget.latitude != null &&
                                              widget.longitude != null
                                          ? 'Lokasi penjemputan sudah tersedia. Biaya penjemputan akan dihitung pada halaman estimasi.'
                                          : 'Lokasi GPS belum tersedia. Silakan tentukan lokasi penjemputan terlebih dahulu.',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: lihatEstimasi,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hijau,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: const Text(
                                'Lihat estimasi biaya',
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
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        selectedItemColor: hijau,
        unselectedItemColor: const Color(0xFF89919C),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 0,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Titipan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
