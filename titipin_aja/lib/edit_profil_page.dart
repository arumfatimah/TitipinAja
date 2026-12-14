
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'api_service.dart';

class EditProfilPage extends StatefulWidget {
  const EditProfilPage({super.key});

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  static const Color primaryGreen = Color(0xFF1F7A5A);
  static const Color accentYellow = Color(0xFFF5B700);
  static const Color backgroundColor = Color(0xFFF3F4F6);

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController namaController;
  late final TextEditingController emailController;
  late final TextEditingController teleponController;
  late final TextEditingController alamatController;

  XFile? fotoProfil;
  Uint8List? fotoPreview;

  bool isLoading = false;

  // ==========================================
  // URL FOTO PROFIL DARI SERVER
  // ==========================================

  String? get fotoProfilUrl {
    final path =
        ApiService.user?['profile_photo_path']?.toString();

    if (path == null || path.isEmpty) {
      return null;
    }

    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    final serverUrl =
        ApiService.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

    final cleanPath =
        path.startsWith('/') ? path.substring(1) : path;

    return '$serverUrl/storage/$cleanPath';
  }

  // ==========================================
  // INIT STATE
  // ==========================================

  @override
  void initState() {
    super.initState();

    final user = ApiService.user ?? {};

    namaController = TextEditingController(
      text: user['name']?.toString() ?? '',
    );

    emailController = TextEditingController(
      text: user['email']?.toString() ?? '',
    );

    teleponController = TextEditingController(
      text: user['phone']?.toString() ?? '',
    );

    alamatController = TextEditingController(
      text: user['address']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    teleponController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMILIH FOTO PROFIL
  // ==========================================

  Future<void> pilihFotoProfil() async {
    try {
      final XFile? hasil = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (hasil == null) return;

      final bytes = await hasil.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran foto maksimal 5 MB.'),
          ),
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        fotoProfil = hasil;
        fotoPreview = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================
  // MEMBATALKAN FOTO BARU
  // ==========================================

  void batalkanFotoBaru() {
    setState(() {
      fotoProfil = null;
      fotoPreview = null;
    });
  }

  // ==========================================
  // MENYIMPAN PERUBAHAN PROFIL
  // ==========================================

  Future<void> simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.updateProfile(
        name: namaController.text.trim(),
        email: emailController.text.trim(),
        phone: teleponController.text.trim(),
        address: alamatController.text.trim(),
        photo: fotoProfil,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
          backgroundColor: primaryGreen,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui profil: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // TAMPILAN FOTO PROFIL
  // ==========================================

  Widget tampilanFotoProfil() {
    final url = fotoProfilUrl;

    Widget gambar;

    if (fotoPreview != null) {
      gambar = Image.memory(
        fotoPreview!,
        width: 112,
        height: 112,
        fit: BoxFit.cover,
      );
    } else if (url != null) {
      gambar = Image.network(
        url,
        key: ValueKey(url),
        width: 112,
        height: 112,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.person_outline,
            size: 55,
            color: primaryGreen,
          );
        },
      );
    } else {
      gambar = const Icon(
        Icons.person_outline,
        size: 55,
        color: primaryGreen,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFF3CD),
                  border: Border.all(
                    color: primaryGreen,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: 112,
                        height: 112,
                        child: gambar,
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed:
                        isLoading ? null : pilihFotoProfil,
                    icon: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                    tooltip: 'Ganti foto profil',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            'Foto Profil',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Tambahkan foto agar akunmu lebih personal.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 14),

          OutlinedButton.icon(
            onPressed:
                isLoading ? null : pilihFotoProfil,
            icon: const Icon(Icons.image_outlined),
            label: Text(
              fotoPreview == null
                  ? 'Pilih Foto'
                  : 'Ganti Foto',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryGreen,
              side: const BorderSide(
                color: primaryGreen,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          if (fotoProfil != null)
            TextButton(
              onPressed:
                  isLoading ? null : batalkanFotoBaru,
              child: const Text(
                'Batalkan pilihan foto',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // INPUT FIELD
  // ==========================================

  Widget inputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 9),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          enabled: !isLoading,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: primaryGreen,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: primaryGreen,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Colors.red,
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
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: primaryGreen,
        ),
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // FOTO PROFIL
            tampilanFotoProfil(),

            const SizedBox(height: 18),

            // INFORMASI PRIBADI
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFFFFF3CD),
                    child: Icon(
                      Icons.person_outline,
                      color: primaryGreen,
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi Pribadi',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          'Perbarui informasi akun TitipinAja kamu.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // NAMA
            inputField(
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              icon: Icons.person_outline,
              controller: namaController,
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Nama lengkap wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            // EMAIL
            inputField(
              label: 'Email',
              hint: 'Masukkan alamat email',
              icon: Icons.email_outlined,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Email wajib diisi';
                }

                if (!RegExp(
                  r'^[^@]+@[^@]+\.[^@]+$',
                ).hasMatch(value.trim())) {
                  return 'Format email tidak valid';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            // TELEPON
            inputField(
              label: 'Nomor Telepon',
              hint: 'Contoh: 081234567890',
              icon: Icons.phone_outlined,
              controller: teleponController,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 18),

            // ALAMAT
            inputField(
              label: 'Alamat',
              hint: 'Masukkan alamat lengkap',
              icon: Icons.location_on_outlined,
              controller: alamatController,
              maxLines: 3,
            ),

            const SizedBox(height: 30),

            // SIMPAN
            SizedBox(
              height: 53,
              child: ElevatedButton(
                onPressed:
                    isLoading ? null : simpanPerubahan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
