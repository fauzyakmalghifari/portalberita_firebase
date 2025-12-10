import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tugasmws_firebase/screen/homepage.dart';
import 'package:tugasmws_firebase/screen/loginpage.dart';
import 'package:tugasmws_firebase/screen/newsdetailpage.dart';
import 'package:tugasmws_firebase/screen/profilepage.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Portal Berita',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      // --- ROUTING TERPUSAT DI SINI ---
      initialRoute: '/', // Rute awal saat aplikasi dibuka
      routes: {
        '/': (context) => const HomePage(),
        '/login': (context) => const LoginPage(),
        '/profile': (context) => const ProfilePage(),
        '/detail': (context) => const NewsDetailPage(),
      },
    );
  }
}