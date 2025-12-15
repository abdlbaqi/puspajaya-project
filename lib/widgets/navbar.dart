import 'package:flutter/material.dart';
import 'package:puspajaya_project/pages/agen_page.dart';
import 'package:puspajaya_project/pages/beranda_page.dart';
import 'package:puspajaya_project/pages/layanan_bus_akap_page.dart';
import 'package:puspajaya_project/pages/layanan_bus_pariwisata_page.dart';
import 'package:puspajaya_project/pages/panduan_page.dart';
import 'package:puspajaya_project/pages/tentangkami_page.dart';
import 'package:puspajaya_project/pages/riwayat_page.dart'; // <-- TAMBAHAN BARU

class NavbarController extends StatefulWidget {
  const NavbarController({super.key});

  @override
  State<NavbarController> createState() => _NavbarControllerState();
}

class _NavbarControllerState extends State<NavbarController> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),                  // 0 - Beranda
    RiwayatPage(),           // 1 - Tentang Kami
    LayananBusPariwisataPage(),  // 2 - Pariwisata
    LayananBusAKAPPage(),        // 3 - AKAP
    AgenPage(),                  // 4 - Agen
    PanduanPage(),               // 5 - Panduan
    TentangKamiPage(),           // 6 - Riwayat (BARU!)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0B8F3E),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        iconSize: 28,

        onTap: (value) {
          setState(() {
            _currentIndex = value;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Beranda",
          ),

           BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: "Riwayat", // BARU!
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus_filled_outlined),
            activeIcon: Icon(Icons.directions_bus_filled),
            label: "Pariwisata",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus_outlined),
            activeIcon: Icon(Icons.directions_bus),
            label: "AKAP",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: "Agen",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.help_outline),
            activeIcon: Icon(Icons.help),
            label: "Panduan",
          ),
           BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            activeIcon: Icon(Icons.info),
            label: "Tentang",
          ),
        ],
      ),
    );
  }
}