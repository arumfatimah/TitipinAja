
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'edit_profil_page.dart';
import 'syarat_ketentuan_page.dart';
import 'pusat_bantuan_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const Color primaryGreen = Color(0xFF1F7A5A);
  static const Color accentYellow = Color(0xFFF5B700);
  static const Color backgroundColor = Color(0xFFF3F4F6);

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
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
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
                style: TextStyle(
                  color: primaryGreen,
                ),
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar dari akun: $e'),
        ),
      );
    }
  }

  // ==========================================
  // MEMBUKA HALAMAN EDIT PROFIL
  // ==========================================

  Future<void> bukaEditProfil() async {
  debugPrint('TOMBOL EDIT PROFIL DIKLIK');

  final hasil = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) {
        debugPrint('HALAMAN EDIT PROFIL DIBUKA');
        return const EditProfilPage();
      },
    ),
  );

  if (hasil == true && mounted) {
    setState(() {});
  }
}

  // ==========================================
  // MEMBUKA HALAMAN SYARAT DAN KETENTUAN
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

    final inisial = namaTampilan.trim().isNotEmpty
        ? namaTampilan.trim().substring(0, 1).toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: backgroundColor,

      // APP BAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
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
          // ==================================
          // KARTU PROFIL
          // ==================================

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
                CircleAvatar(
                  radius: 32,
                  backgroundColor: accentYellow,
                  child: Text(
                    inisial,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  namaTampilan,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: accentYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Akun Pelanggan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ==================================
          // INFORMASI AKUN
          // ==================================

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

          // ==================================
          // PENGATURAN DAN BANTUAN
          // ==================================

          const Text(
            'Pengaturan & bantuan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          _menuItem(
            Icons.person_outline,
            'Data pribadi',
            'Informasi akun dan kontak',
          ),

          _menuItem(
            Icons.lock_outline,
            'Keamanan akun',
            'Pengaturan keamanan akun',
          ),

     _menuItem(
  Icons.support_agent,
  'Pusat bantuan',
  'Hubungi tim bantuan TitipinAja',
  onTap: () {
    debugPrint('PUSAT BANTUAN DIKLIK');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          debugPrint('HALAMAN PUSAT BANTUAN DIBUKA');
          return const PusatBantuanPage();
        },
      ),
    ).then((value) {
      debugPrint('HALAMAN PUSAT BANTUAN DITUTUP');
    });
  },
),

          // MENU SYARAT DAN KETENTUAN

          _menuItem(
            Icons.description_outlined,
            'Syarat & Ketentuan',
            'Ketentuan penggunaan layanan',
           onTap: () {
  debugPrint('1. MENU SYARAT KETENTUAN DIKLIK');

  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) {
        debugPrint('2. HALAMAN SYARAT KETENTUAN DIBUAT');
        return const SyaratKetentuanPage();
      },
    ),
  ).then((value) {
    debugPrint('3. HALAMAN DITUTUP: $value');
  });
},
            
          ),

          const SizedBox(height: 25),

          // ==================================
          // TOMBOL LOGOUT
          // ==================================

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
                side: const BorderSide(
                  color: Colors.red,
                ),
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
