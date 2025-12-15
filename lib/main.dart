import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // PASTI ADA
import 'package:intl/date_symbol_data_local.dart';                     // PASTI ADA

import 'firebase_options.dart';
import 'auth_screen.dart';
import 'widgets/navbar.dart';
import 'pages/beranda_page.dart';
import 'pages/tentangkami_page.dart';
import 'pages/layanan_bus_akap_page.dart';
import 'pages/layanan_bus_pariwisata_page.dart';
import 'pages/agen_page.dart';
import 'pages/panduan_page.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID'); // bahasa Indonesia
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puspa Jaya Transport',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),

      // INI YANG WAJIB ADA BIAR DATEPICKER JALAN
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate, // BUKAN Cupertino, tapi CupertinO (huruf O besar!)
      ],
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],

      home: const AuthWrapper(),
      routes: {
        '/beranda': (_) => const HomePage(),
        '/tentang': (_) => const TentangKamiPage(),
        '/akap': (_) => const LayananBusAKAPPage(),
        '/pariwisata': (_) => const LayananBusPariwisataPage(),
        '/agen': (_) => const AgenPage(),
        '/panduan': (_) => const PanduanPage(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.hasData ? const NavbarController() : const AuthScreen();
      },
    );
  }
}