import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/usuario_registro.dart';
import '../services/auth_service.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final usuarioCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final nombreCtrl = TextEditingController();
  final correoCtrl = TextEditingController();
  final cedulaCtrl = TextEditingController();
  final AuthService authService = AuthService();
  bool cargando = false;
  String mensaje = "";

  bool verificarCedula(String cedula) {
    if (cedula.length != 10) return false;
    if (!RegExp(r'^[0-9]+$').hasMatch(cedula)) return false;
    
    int provincia = int.parse(cedula.substring(0, 2));
    if (provincia < 1 || provincia > 24) return false;
    
    int digitoVerificador = int.parse(cedula.substring(9, 10));
    int suma = 0;
    
    for (int i = 0; i < 9; i++) {
      int valor = int.parse(cedula[i]);
      if (i % 2 == 0) {
        valor = valor * 2;
        if (valor > 9) valor = valor - 9;
      }
      suma += valor;
    }
    
    int modulo = suma % 10;
    int resultado = modulo == 0 ? 0 : 10 - modulo;
    
    return resultado == digitoVerificador;
  }

  bool verificarCorreo(String correo) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(correo);
  }

  Future<void> registrar() async {
    setState(() { cargando = true; mensaje = ""; });
    
    try {
      if (!verificarCorreo(correoCtrl.text.trim())) {
        throw Exception("El correo electrónico no es válido");
      }
      if (!verificarCedula(cedulaCtrl.text.trim())) {
        throw Exception("La cédula ecuatoriana no es válida");
      }

      await authService.registrar(UsuarioRegistro(
        usuario: usuarioCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
        nombreCompleto: nombreCtrl.text.trim(),
        correo: correoCtrl.text.trim(),
        cedula: cedulaCtrl.text.trim(),
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Usuario registrado correctamente")));
      Navigator.pop(context);
    } catch (e) {
      String msg = e.toString().replaceAll("Exception: ", "");
      try {
        final decoded = jsonDecode(msg);
        if (decoded is Map && decoded.containsKey('error')) {
          msg = decoded['error'].toString();
        }
      } catch (_) {}
      setState(() {
        mensaje = msg;
      });
    } finally {
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Crear Cuenta", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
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
                            _buildInput(
                              nombreCtrl,
                              "Nombre completo",
                              Icons.badge,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]')),
                                LengthLimitingTextInputFormatter(35),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildInput(
                              cedulaCtrl,
                              "Cédula",
                              Icons.credit_card,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildInput(correoCtrl, "Correo", Icons.email),
                            const SizedBox(height: 16),
                            _buildInput(usuarioCtrl, "Usuario", Icons.person),
                            const SizedBox(height: 16),
                            _buildInput(passwordCtrl, "Contraseña", Icons.lock, obscureText: true),
                            const SizedBox(height: 24),
                            if (mensaje.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(mensaje, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                              ),
                            SizedBox(
                              height: 55,
                              child: ElevatedButton(
                                onPressed: cargando ? null : registrar,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4B875),
                                  foregroundColor: const Color(0xFF1B1534),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  cargando ? "Registrando..." : "Registrarse",
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ),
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

  Widget _buildInput(TextEditingController controller, String label, IconData icon, {bool obscureText = false, List<TextInputFormatter>? inputFormatters}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        prefixIcon: Icon(icon, color: Colors.white70),
      ),
    );
  }
}
