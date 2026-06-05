import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/vuelos_page.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  final bool hasToken = await authService.checkToken();
  runApp(AeroTechApp(hasToken: hasToken));
}

class AeroTechApp extends StatelessWidget {
  final bool hasToken;
  const AeroTechApp({super.key, this.hasToken = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AeroTech Reservas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF2B2745),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF4B875),
          secondary: Color(0xFF393453),
          surface: Color(0xFF393453),
          background: Color(0xFF2B2745),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF393453),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF4B875),
            foregroundColor: const Color(0xFF2B2745),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      home: hasToken ? const VuelosPage() : const LoginPage(),
    );
  }
}
