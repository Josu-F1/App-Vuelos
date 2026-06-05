import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/admin_vuelo_service.dart';

class CrearVueloPage extends StatefulWidget {
  const CrearVueloPage({super.key});

  @override
  State<CrearVueloPage> createState() => _CrearVueloPageState();
}

class _CrearVueloPageState extends State<CrearVueloPage> {
  final aerolineaCtrl = TextEditingController(text: "AeroAndes");
  final origenCtrl = TextEditingController(text: "Quito");
  final destinoCtrl = TextEditingController(text: "Guayaquil");
  final fechaCtrl = TextEditingController(text: "2026-06-20");
  final horaSalidaCtrl = TextEditingController(text: "08:00");
  final horaLlegadaCtrl = TextEditingController(text: "09:00");
  final precioCtrl = TextEditingController(text: "85.00");
  final cantidadAsientosCtrl = TextEditingController(text: "12");

  final AdminVueloService adminVueloService = AdminVueloService();

  bool guardando = false;
  String mensaje = "";
  bool exito = false;

  Future<void> crearVuelo() async {
    setState(() {
      guardando = true;
      mensaje = "";
      exito = false;
    });

    try {
      final fechaStr = fechaCtrl.text.trim();
      final horaSalidaStr = horaSalidaCtrl.text.trim();
      final parsedDate = DateTime.parse("${fechaStr}T$horaSalidaStr:00");
      if (parsedDate.isBefore(DateTime.now())) {
        setState(() {
          guardando = false;
          exito = false;
          mensaje = "Error: La fecha y hora de salida no puede ser en el pasado.";
        });
        return;
      }

      final respuesta = await adminVueloService.crearVuelo(
        aerolinea: aerolineaCtrl.text.trim(),
        origen: origenCtrl.text.trim(),
        destino: destinoCtrl.text.trim(),
        fecha: fechaStr,
        horaSalida: horaSalidaStr,
        horaLlegada: horaLlegadaCtrl.text.trim(),
        precio: double.parse(precioCtrl.text.trim()),
        cantidadAsientos: int.parse(cantidadAsientosCtrl.text.trim()),
      );

      final vuelo = respuesta["vuelo"];

      setState(() {
        exito = true;
        mensaje = "Vuelo creado correctamente. ID: ${vuelo["id"]}";
      });
    } catch (e) {
      setState(() {
        exito = false;
        mensaje = "Error: $e";
      });
    } finally {
      setState(() {
        guardando = false;
      });
    }
  }

  @override
  void dispose() {
    aerolineaCtrl.dispose();
    origenCtrl.dispose();
    destinoCtrl.dispose();
    fechaCtrl.dispose();
    horaSalidaCtrl.dispose();
    horaLlegadaCtrl.dispose();
    precioCtrl.dispose();
    cantidadAsientosCtrl.dispose();
    super.dispose();
  }

  Widget campo({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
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
          prefixIcon: icon == null ? null : Icon(icon, color: Colors.white70),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Crear Vuelo", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  constraints: const BoxConstraints(maxWidth: 500),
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
                            const Text(
                              "Nuevo Vuelo",
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Se generarán asientos automáticamente.",
                              style: TextStyle(color: Colors.white70),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            campo(
                              controller: aerolineaCtrl,
                              label: "Aerolínea",
                              icon: Icons.flight,
                              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'))],
                            ),
                            Row(
                              children: [
                                Expanded(child: campo(
                                  controller: origenCtrl,
                                  label: "Origen",
                                  icon: Icons.location_on,
                                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'))],
                                )),
                                const SizedBox(width: 12),
                                Expanded(child: campo(
                                  controller: destinoCtrl,
                                  label: "Destino",
                                  icon: Icons.place,
                                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'))],
                                )),
                              ],
                            ),
                            campo(controller: fechaCtrl, label: "Fecha YYYY-MM-DD", icon: Icons.calendar_month),
                            Row(
                              children: [
                                Expanded(child: campo(controller: horaSalidaCtrl, label: "Salida HH:MM", icon: Icons.schedule)),
                                const SizedBox(width: 12),
                                Expanded(child: campo(controller: horaLlegadaCtrl, label: "Llegada HH:MM", icon: Icons.access_time)),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(child: campo(
                                  controller: precioCtrl,
                                  label: "Precio",
                                  icon: Icons.attach_money,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                                )),
                                const SizedBox(width: 12),
                                Expanded(child: campo(
                                  controller: cantidadAsientosCtrl,
                                  label: "Asientos",
                                  icon: Icons.event_seat,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                )),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (mensaje.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: exito ? Colors.green.withOpacity(0.2) : Colors.redAccent.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: exito ? Colors.green : Colors.redAccent),
                                ),
                                child: Text(
                                  mensaje,
                                  style: TextStyle(color: exito ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            SizedBox(
                              height: 55,
                              child: ElevatedButton(
                                onPressed: guardando ? null : crearVuelo,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF4B875),
                                  foregroundColor: const Color(0xFF1B1534),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  guardando ? "Guardando..." : "Crear Vuelo",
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
}