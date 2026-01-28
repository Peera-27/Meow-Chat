import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'core/supabase.dart';
import 'screens/auth_screen.dart';
import 'screens/park_screen.dart';
import 'screens/offline_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_KEY'] ?? '',
  );

  runApp(const VirtualParkApp());
}

class ConnectionWrapper extends StatefulWidget {
  final Widget child;
  const ConnectionWrapper({super.key, required this.child});

  @override
  State<ConnectionWrapper> createState() => _ConnectionWrapperState();
}

class _ConnectionWrapperState extends State<ConnectionWrapper> {
  bool _isConnected = true;
  late StreamSubscription<List<ConnectivityResult>> _subscription;

  @override
  void initState() {
    super.initState();
    _checkInitialConnection();
    _subscription = Connectivity().onConnectivityChanged.listen((result) {
      _updateConnectionStatus(result);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  Future<void> _checkInitialConnection() async {
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final hasNet = !results.contains(ConnectivityResult.none);
    if (mounted) setState(() => _isConnected = hasNet);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: OfflinePage(onRetry: _checkInitialConnection),
      );
    }
    return widget.child;
  }
}

class VirtualParkApp extends StatelessWidget {
  const VirtualParkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ConnectionWrapper(
      child: MaterialApp(
        title: 'Park With Me',
        debugShowCheckedModeBanner: false,
        // ✨✨✨ Global Theme Design ✨✨✨
        theme: ThemeData(
          primaryColor: const Color(0xFF4CAF50), // Green
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4CAF50),
            primary: const Color(0xFF4CAF50),
            secondary: const Color(0xFF8D6E63), // Brown
          ),
          scaffoldBackgroundColor: const Color(0xFFF1F8E9), // Light Green BG
          // ใช้ฟอนต์ Pixel สำหรับหัวข้อ และฟอนต์อ่านง่ายสำหรับเนื้อหา
          textTheme: GoogleFonts.poppinsTextTheme().copyWith(
            displayLarge: GoogleFonts.vt323(
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
            displayMedium: GoogleFonts.vt323(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
            titleLarge: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          // ดีไซน์ปุ่มกด
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              elevation: 4,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // ดีไซน์ช่องกรอกข้อความ
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
          ),
        ),
        home: supabase.auth.currentUser != null
            ? const ParkPage()
            : const AuthPage(),
      ),
    );
  }
}
