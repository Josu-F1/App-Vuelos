import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/login_request.dart';
import '../services/auth_service.dart';
import 'registro_page.dart';
import 'vuelos_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usuarioCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final AuthService authService = AuthService();
  bool cargando = false;
  String mensaje = "";

  Future<void> iniciarSesion() async {
    setState(() {
      cargando = true;
      mensaje = "";
    });

    try {
      await authService.login(LoginRequest(
        usuario: usuarioCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      ));

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VuelosPage()));
    } catch (e) {
      setState(() => mensaje = "Usuario o contraseña incorrectos");
    } finally {
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Image.asset(
            'assets/images/bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          // Gradient Overlay to darken image slightly
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1B1534).withOpacity(0.6),
                  const Color(0xFF1B1534).withOpacity(0.9),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Icon(Icons.flight_takeoff, size: 70, color: Color(0xFFF4B875)),
                            const SizedBox(height: 24),
                            const Text(
                              "Reserva Fácil\ny Boleto de Vuelo\nCompleto",
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 40),
                            TextField(
                              controller: usuarioCtrl,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: "Usuario",
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                prefixIcon: const Icon(Icons.person, color: Colors.white70),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: passwordCtrl,
                              obscureText: true,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: "Contraseña",
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                prefixIcon: const Icon(Icons.lock, color: Colors.white70),
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (mensaje.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(mensaje, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                              ),
                            SizedBox(
                              height: 55,
                              child: ElevatedButton(
                                onPressed: cargando ? null : iniciarSesion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4B875),
                                  foregroundColor: const Color(0xFF1B1534),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  cargando ? "Cargando..." : "Iniciar Sesión",
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistroPage())),
                              child: const Text("¿No tienes cuenta? Regístrate", style: TextStyle(color: Colors.white70)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
