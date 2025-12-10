import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart'; // Import provider
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/login_masuk.dart';
import 'screens/login_daftar.dart';
import 'screens/app_home.dart';
import 'screens/cart_page.dart'; // Import CartPage
import 'providers/cart_provider.dart'; // Import CartProvider
import 'providers/auth_provider.dart'; // Import AuthProvider

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'HalaryCook',
        theme: base.copyWith(
          colorScheme: base.colorScheme.copyWith(
            primary: const Color(0xFF7C2531), // Color utama (Maroon)
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: const Color(0xFF7C2531),
            elevation: 0,
            titleTextStyle: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            actionsIconTheme: const IconThemeData(color: Colors.white),
          ),
          scaffoldBackgroundColor: Colors.white,
          textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: '/app', // Langsung ke AppHome
        routes: {
          '/': (context) =>
              const SplashScreen(), // Splash screen saat pertama kali buka aplikasi
          '/login': (context) => const LoginScreen(), // Halaman login
          '/register': (context) => const RegisterScreen(), // Halaman register
          '/login_masuk': (context) =>
              const LoginMasuk(), // Halaman login masuk
          '/login_daftar': (context) =>
              const LoginDaftar(), // Halaman login daftar
          '/app': (context) => const AppHome(), // Halaman utama setelah login
          '/cart': (context) => const CartPage(), // CartPage route
        },
      ),
    );
  }
}
