
import 'package:flutter/material.dart';
import 'api_service.dart';

class KeamananAkunPage extends StatefulWidget {
  const KeamananAkunPage({super.key});

  @override
  State<KeamananAkunPage> createState() => _KeamananAkunPageState();
}

class _KeamananAkunPageState extends State<KeamananAkunPage> {
  static const Color primaryGreen = Color(0xFF1F7A5A);
  static const Color accentYellow = Color(0xFFF5B700);
  static const Color backgroundColor = Color(0xFFF3F4F6);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController currentPasswordController =
      TextEditingController();

  final TextEditingController newPasswordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool showPassword = false;
  bool isLoading = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMPERBARUI KATA SANDI
  // ==========================================

  Future<void> perbaruiKataSandi() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
     final result = await ApiService.changePassword(
  currentPassword: currentPasswordController.text.trim(),
  newPassword: newPasswordController.text,
  newPasswordConfirmation: confirmPasswordController.text,
);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Kata sandi berhasil diperbarui.',
          ),
          backgroundColor: primaryGreen,
        ),
      );

      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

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
          isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // INPUT KATA SANDI
  // ==========================================

  Widget inputPassword({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: !showPassword,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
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
  // KARTU PERLINDUNGAN AKUN
  // ==========================================

  Widget perlindunganItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: primaryGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // ======================================
      // APP BAR DAN TOMBOL KEMBALI
      // ======================================

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: primaryGreen,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Keamanan Akun',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ======================================
      // BODY
      // ======================================

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Keamanan Akun',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202124),
              ),
            ),

            const SizedBox(height: 16),

            // INFORMASI KEAMANAN

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F4ED),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFC9E8DA),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('🔒', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Perbarui kata sandi akun',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Ganti kata sandi secara berkala untuk membantu '
                    'menjaga keamanan akun TitipinAja.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // FORM PERUBAHAN PASSWORD

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    inputPassword(
                      label: 'Kata sandi saat ini',
                      hint: 'Masukkan kata sandi saat ini',
                      controller: currentPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kata sandi saat ini wajib diisi';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    inputPassword(
                      label: 'Kata sandi baru',
                      hint: 'Buat kata sandi baru',
                      controller: newPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kata sandi baru wajib diisi';
                        }

                        if (value.length < 8) {
                          return 'Minimal 8 karakter';
                        }

                        if (value == currentPasswordController.text) {
                          return 'Kata sandi baru harus berbeda';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    inputPassword(
                      label: 'Konfirmasi kata sandi baru',
                      hint: 'Masukkan ulang kata sandi baru',
                      controller: confirmPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Konfirmasi kata sandi wajib diisi';
                        }

                        if (value != newPasswordController.text) {
                          return 'Konfirmasi kata sandi tidak cocok';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    // TAMPILKAN PASSWORD

                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: primaryGreen,
                      title: const Text(
                        'Tampilkan kata sandi',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: showPassword,
                      onChanged: (value) {
                        setState(() {
                          showPassword = value ?? false;
                        });
                      },
                    ),

                    const SizedBox(height: 8),

                    // TIPS PASSWORD

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8D9),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: const Color(0xFFF1E3A0),
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tips kata sandi yang aman',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'Gunakan minimal 8 karakter dengan kombinasi '
                            'huruf besar, huruf kecil, angka, atau simbol. '
                            'Hindari menggunakan tanggal lahir atau kata '
                            'sandi yang mudah ditebak.',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.5,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // TOMBOL PERBARUI PASSWORD

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                            isLoading ? null : perbaruiKataSandi,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentYellow,
                          foregroundColor: Colors.black87,
                          disabledBackgroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Perbarui kata sandi',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // KEMBALI KE PROFIL

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryGreen,
                          side: const BorderSide(
                            color: Color(0xFFD1D5DB),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'Kembali ke profil',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // PERLINDUNGAN AKUN

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Perlindungan akun',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  perlindunganItem(
                    icon: Icons.health_and_safety_outlined,
                    title: 'Jangan bagikan kata sandi atau OTP',
                    description:
                        'Admin tidak memerlukan kata sandi atau kode '
                        'OTP untuk membantu akunmu.',
                  ),

                  const Divider(height: 1),

                  perlindunganItem(
                    icon: Icons.phone_android,
                    title: 'Gunakan perangkat pribadi',
                    description:
                        'Hindari menyimpan kata sandi di perangkat umum '
                        'dan selalu keluar dari akun setelah selesai.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            const Text(
              'Jaga kerahasiaan informasi akun TitipinAja '
              'dan jangan berikan kata sandi kepada orang lain.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
