
import 'package:flutter/material.dart';

class CustomerMainPage extends StatefulWidget {
  final Widget homePage;
  final Widget riwayatPage;
  final Widget titipanPage;
  final Widget profilPage;

  const CustomerMainPage({
    super.key,
    required this.homePage,
    required this.riwayatPage,
    required this.titipanPage,
    required this.profilPage,
  });

  @override
  State<CustomerMainPage> createState() =>
      _CustomerMainPageState();
}

class _CustomerMainPageState extends State<CustomerMainPage> {
  int selectedIndex = 0;

  // Navigator terpisah untuk setiap tab
  final GlobalKey<NavigatorState> homeNavigatorKey =
      GlobalKey<NavigatorState>();

  final GlobalKey<NavigatorState> riwayatNavigatorKey =
      GlobalKey<NavigatorState>();

  final GlobalKey<NavigatorState> titipanNavigatorKey =
      GlobalKey<NavigatorState>();

  final GlobalKey<NavigatorState> profilNavigatorKey =
      GlobalKey<NavigatorState>();

  // Membuat Navigator untuk setiap halaman utama
  Widget buildTabNavigator(
    GlobalKey<NavigatorState> navigatorKey,
    Widget page,
  ) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => page,
        );
      },
    );
  }

  // Daftar halaman navigasi
  late final List<Widget> pages = [
    buildTabNavigator(homeNavigatorKey, widget.homePage),
    buildTabNavigator(riwayatNavigatorKey, widget.riwayatPage),
    buildTabNavigator(titipanNavigatorKey, widget.titipanPage),
    buildTabNavigator(profilNavigatorKey, widget.profilPage),
  ];

  // Navigasi antar menu
  void pindahHalaman(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

      // NAVIGASI BAWAH SELALU TERLIHAT
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1F7A5A),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 10,
        onTap: pindahHalaman,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Titipan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
