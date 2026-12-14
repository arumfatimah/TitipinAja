
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

class ProfilUsahaPenyediaPage extends StatefulWidget {
  const ProfilUsahaPenyediaPage({super.key});

  @override
  State<ProfilUsahaPenyediaPage> createState() =>
      _ProfilUsahaPenyediaPageState();
}

class _ProfilUsahaPenyediaPageState
    extends State<ProfilUsahaPenyediaPage> {
  static const Color hijau = Color(0xFF1F7A57);
  static const Color latar = Color(0xFFF2F5F3);

  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final alamatController = TextEditingController();
  final deskripsiController = TextEditingController();

  bool loading = true;
  bool menyimpan = false;
  bool modeEdit = false;

  String? error;
  Map<String, dynamic>? tempat;

  @override
  void initState() {
    super.initState();
    ambilProfilUsaha();
  }

  @override
  void dispose() {
    namaController.dispose();
    alamatController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  // ==========================================
  // MENGAMBIL PROFIL USAHA DARI LARAVEL
  // ==========================================

  Future<void> ambilProfilUsaha() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await ApiService.getStoragePlaces();
      final dynamic data = response['data'];

      if (data is! List || data.isEmpty) {
        throw Exception(
          'Tempat penyimpanan belum tersedia untuk akun ini.',
        );
      }

      final daftar = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (daftar.isEmpty) {
        throw Exception('Data tempat penyimpanan tidak valid.');
      }

      // Penyedia hanya mempunyai satu tempat penyimpanan.
      final hasil = daftar.first;

      if (!mounted) return;

      setState(() {
        tempat = hasil;

        namaController.text =
            hasil['name']?.toString() ?? 'Titipin Aja';

        alamatController.text =
            hasil['address']?.toString() ?? 'Jl. Melati 100';

        deskripsiController.text =
            hasil['description']?.toString() ?? '';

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

  // ==========================================
  // MENYIMPAN PERUBAHAN PROFIL USAHA
  // ==========================================

  Future<void> simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) return;

    final id = int.tryParse(
      tempat?['id']?.toString() ?? '',
    );

    if (id == null) {
      tampilPesan('ID tempat penyimpanan tidak valid.');
      return;
    }

    setState(() {
      menyimpan = true;
    });

    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/storage-places/$id'),
        headers: ApiService.headers,
        body: jsonEncode({
          'name': namaController.text.trim(),
          'address': alamatController.text.trim(),
          'description': deskripsiController.text.trim(),
        }),
      );

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        final pesan = decoded is Map
            ? decoded['message']?.toString()
            : null;

        throw Exception(
          pesan ?? 'Gagal memperbarui profil usaha.',
        );
      }

      if (decoded is! Map || decoded['data'] is! Map) {
        throw Exception('Respons data dari server tidak valid.');
      }

      if (!mounted) return;

      setState(() {
        tempat = Map<String, dynamic>.from(decoded['data']);
        modeEdit = false;
      });

      tampilPesan('Profil usaha berhasil diperbarui.');
    } catch (e) {
      if (!mounted) return;

      tampilPesan('Gagal menyimpan perubahan: $e');
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: hijau,
      ),
    );
  }

  void batalkanEdit() {
    final data = tempat;
    if (data == null) return;

    setState(() {
      namaController.text = data['name']?.toString() ?? '';
      alamatController.text = data['address']?.toString() ?? '';
      deskripsiController.text =
          data['description']?.toString() ?? '';
      modeEdit = false;
    });
  }

  // ==========================================
  // INPUT FORM
  // ==========================================

  
Widget inputField({
  required String label,
  required String hint,
  required TextEditingController controller,
  int maxLines = 1,
  bool wajib = false,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        enabled: modeEdit && !menyimpan,
        maxLines: maxLines,

        // Warna teks agar data tersimpan terlihat jelas
        style: const TextStyle(
          color: Color(0xFF26332D),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),

        cursorColor: hijau,

        validator: wajib
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return '$label wajib diisi.';
                }
                return null;
              }
            : null,

        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.grey,
          ),
          filled: true,
          fillColor: modeEdit
              ? Colors.white
              : const Color(0xFFF5F7F5),
          contentPadding: const EdgeInsets.all(14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE3E9E5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE3E9E5),
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE3E9E5),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: hijau,
              width: 1.5,
            ),
          ),
        ),
      ),
    ],
  );
}


  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: hijau),
        title: const Text(
          'Profil Usaha',
          style: TextStyle(
            color: hijau,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: hijau),
            )
          : error != null
              ? _tampilanError()
              : _tampilanProfil(),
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
              Icons.store_outlined,
              size: 55,
              color: hijau,
            ),
            const SizedBox(height: 14),
            Text(
              error!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: ambilProfilUsaha,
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

  Widget _tampilanProfil() {
    final status = tempat?['status']?.toString() ?? 'active';

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // KARTU IDENTITAS USAHA
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: hijau,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.store,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profil Tempat Penyimpanan',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      namaController.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      status == 'active' ? 'Aktif' : 'Tidak aktif',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // INFORMASI USAHA
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Informasi Usaha',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (!modeEdit)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    modeEdit = true;
                  });
                },
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: hijau,
                ),
              ),
          ],
        ),

        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE3E9E5)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                inputField(
                  label: 'Nama Usaha',
                  hint: 'Masukkan nama usaha',
                  controller: namaController,
                  wajib: true,
                ),
                const SizedBox(height: 17),
                inputField(
                  label: 'Alamat Usaha',
                  hint: 'Masukkan alamat usaha',
                  controller: alamatController,
                  maxLines: 2,
                  wajib: true,
                ),
                const SizedBox(height: 17),
                inputField(
                  label: 'Deskripsi Usaha',
                  hint: 'Ceritakan singkat tentang usaha',
                  controller: deskripsiController,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // TOMBOL SIMPAN DAN BATAL
        if (modeEdit) ...[
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: menyimpan ? null : simpanPerubahan,
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: menyimpan
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: menyimpan ? null : batalkanEdit,
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],

        const SizedBox(height: 15),

        // INFORMASI KAPASITAS
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3E9E5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Kapasitas',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total kapasitas',
                    style: TextStyle(color: Colors.grey),
                  ),
                  Text(
                    '${tempat?['capacity'] ?? 0} barang',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              const Text(
                'Tempat penyimpanan ini menggunakan satu lokasi usaha '
                'dengan empat kategori slot S, M, L, dan XL.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
