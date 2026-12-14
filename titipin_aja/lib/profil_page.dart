
import 'package:flutter/material.dart';

import 'api_service.dart';
import 'login_page.dart';
import 'edit_profil_page.dart';
import 'keamanan_akun_page.dart';
import 'pusat_bantuan_page.dart';
import 'syarat_ketentuan_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const Color primaryGreen = Color(0xFF1F7A5A);
  static const Color accentYellow = Color(0xFFF5B700);
  static const Color backgroundColor = Color(0xFFF3F4F6);

  // ==========================================
  // DATA PENGGUNA YANG SEDANG LOGIN
  // ==========================================

  Map<String, dynamic> get user {
    return Map<String, dynamic>.from(ApiService.user ?? {});
  }

  String get nama =>
      user['name']?.toString() ?? 'Pengguna TitipinAja';

  String get email =>
      user['email']?.toString() ?? '-';

  String get telepon =>
      user['phone']?.toString() ??
      user['phone_number']?.toString() ??
      '-';

  // ==========================================
  // URL FOTO PROFIL DARI LARAVEL
  // ==========================================

  String? get fotoProfilUrl {
    final path = user['profile_photo_path']?.toString();

    if (path == null || path.isEmpty) {
      return null;
    }

    // Jika backend sudah mengembalikan URL lengkap.
    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    final serverUrl =
        ApiService.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

    final cleanPath = path.startsWith('/')
        ? path.substring(1)
        : path;

    return '$serverUrl/storage/$cleanPath';
  }

  // ==========================================
  // INISIAL NAMA
  // ==========================================

  String get inisial {
    final namaPengguna = nama.trim();

    if (namaPengguna.isEmpty) {
      return 'U';
    }

    return namaPengguna.substring(0, 1).toUpperCase();
  }

  // ==========================================
  // WIDGET FOTO PROFIL
  // ==========================================

  
Widget widgetFotoProfil() {
  final url = fotoProfilUrl;

  return CircleAvatar(
    radius: 38,
    backgroundColor: accentYellow,
    child: ClipOval(
      child: url != null
          ? Image.network(
              '$url?v=${Uri.encodeComponent(user['profile_photo_path']?.toString() ?? '')}',
              width: 76,
              height: 76,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return widgetInisial();
              },
            )
          : widgetInisial(),
    ),
  );
}


  Widget widgetInisial() {
    return Container(
      width: 76,
      height: 76,
      alignment: Alignment.center,
      color: accentYellow,
      child: Text(
        inisial,
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> konfirmasiLogout() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Keluar dari Akun?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun TitipinAja?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: primaryGreen),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Keluar'),
            ),
          ],
        );
      },
    );

    if (yakin != true || !mounted) return;

    // Coba logout dari server. Jika request gagal, pengguna tetap
    // dikeluarkan dari aplikasi dan diarahkan ke halaman Login.
    try {
      await ApiService.logout();
    } catch (e) {
      debugPrint('Logout API gagal: $e');
    } finally {
      // Pastikan data sesi lokal selalu dibersihkan.
      ApiService.token = null;
      ApiService.user = null;

      if (!mounted) return;

      // Buka LoginPage secara langsung dan hapus seluruh halaman
      // sebelumnya agar tombol Back tidak kembali ke halaman profil.
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
        (route) => false,
      );
    }
  }

  // ==========================================
  // EDIT PROFIL
  // ==========================================

  Future<void> bukaEditProfil() async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfilPage(),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      setState(() {});
    }
  }

  // ==========================================
  // PUSAT BANTUAN
  // ==========================================

  void bukaPusatBantuan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PusatBantuanPage(),
      ),
    );
  }

  // ==========================================
  // SYARAT DAN KETENTUAN
  // ==========================================

  void bukaSyaratKetentuan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SyaratKetentuanPage(),
      ),
    );
  }

  // ==========================================
  // HALAMAN PROFIL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final namaTampilan = nama;

    return Scaffold(
      backgroundColor: backgroundColor,

      // APP BAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Icon(
            Icons.notifications_none,
            color: primaryGreen,
          ),
          SizedBox(width: 16),
        ],
      ),

      // BODY
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // ======================================
          // KARTU PROFIL
          // ======================================

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1F7A5A),
                  Color(0xFF126047),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // FOTO PROFIL
                widgetFotoProfil(),

                const SizedBox(height: 16),

                // NAMA
                Text(
                  namaTampilan,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),

                const SizedBox(height: 5),

                // EMAIL
                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 15),

                // ROLE
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: accentYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user['role']?.toString() == 'penyedia'
                        ? 'Akun Penyedia'
                        : 'Akun Pelanggan',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ======================================
          // INFORMASI AKUN
          // ======================================

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Informasi akun',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              TextButton(
                onPressed: bukaEditProfil,
                child: const Text(
                  'Edit profil',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // DETAIL INFORMASI AKUN
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _infoRow('Nama lengkap', nama),

                const Divider(height: 22),

                _infoRow('Email', email),

                const Divider(height: 22),

                _infoRow('Nomor telepon', telepon),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ======================================
          // PENGATURAN DAN BANTUAN
          // ======================================

          const Text(
            'Pengaturan & bantuan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          // DATA PRIBADI
          _menuItem(
            Icons.person_outline,
            'Data pribadi',
            'Informasi akun dan kontak',
            onTap: bukaEditProfil,
          ),

          // KEAMANAN AKUN
          _menuItem(
            Icons.lock_outline,
            'Keamanan akun',
            'Pengaturan keamanan akun',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const KeamananAkunPage(),
                ),
              );
            },
          ),

          // PUSAT BANTUAN
          _menuItem(
            Icons.support_agent,
            'Pusat bantuan',
            'Hubungi tim bantuan TitipinAja',
            onTap: bukaPusatBantuan,
          ),

          // SYARAT DAN KETENTUAN
          _menuItem(
            Icons.description_outlined,
            'Syarat & Ketentuan',
            'Ketentuan penggunaan layanan',
            onTap: bukaSyaratKetentuan,
          ),

          const SizedBox(height: 25),

          // ======================================
          // LOGOUT
          // ======================================

          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: konfirmasiLogout,
              icon: const Icon(Icons.logout),
              label: const Text(
                'Keluar dari Akun',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'TitipinAja · Simpan barang, tanpa ribet.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET INFORMASI AKUN
  // ==========================================

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET MENU PENGATURAN
  // ==========================================

  Widget _menuItem(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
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
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: primaryGreen,
        ),
      ),
    );
  }
}
