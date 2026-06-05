import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/vuelo.dart';
import '../models/reserva.dart';
import '../services/reservas_service.dart';
import '../services/auth_service.dart';
import '../widgets/reserva_card.dart';
import 'vuelos_page.dart';
import 'seleccion_asientos_page.dart';
import 'login_page.dart';

class ReservasPage extends StatefulWidget {
  const ReservasPage({super.key});

  @override
  State<ReservasPage> createState() => _ReservasPageState();
}

class _ReservasPageState extends State<ReservasPage> {
  final ReservasService reservasService = ReservasService();
  List<Reserva> reservas = [];
  bool cargando = true;
  String mensaje = "";

  Future<void> cargar() async {
    setState(() { cargando = true; mensaje = ""; });
    try {
      final data = await reservasService.listarMisReservas();
      setState(() => reservas = data);
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains("Sesión expirada") || e.toString().contains("token inválido") || e.toString().contains("401")) {
        await AuthService().logout();
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
        return;
      }
      setState(() => mensaje = e.toString());
    } finally {
      setState(() => cargando = false);
    }
  }

  Future<void> cancelar(int id) async {
    try {
      await reservasService.cancelarReserva(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reserva cancelada")));
      cargar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> reagendar(Reserva reserva) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2B2745),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("Opciones de Reagendamiento", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: const Icon(Icons.event_seat, color: Color(0xFFF4B875)),
                title: const Text("Cambiar mis asientos", style: TextStyle(color: Colors.white)),
                subtitle: const Text("Mismo vuelo, diferente asiento", style: TextStyle(color: Colors.white54)),
                onTap: () {
                  Navigator.pop(context); // Close bottom sheet
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) {
                        // Construct a dummy Vuelo to pass to SeleccionAsientosPage
                        final vuelo = Vuelo(
                          id: reserva.vueloId,
                          aerolinea: reserva.aerolinea,
                          origen: reserva.origen,
                          destino: reserva.destino,
                          fecha: reserva.fechaVuelo,
                          horaSalida: reserva.horaSalida,
                          horaLlegada: reserva.horaLlegada,
                          precio: reserva.vueloPrecio,
                          asientosDisponibles: reserva.vueloAsientosDisponibles,
                        );
                        return SeleccionAsientosPage(
                          vuelo: vuelo,
                          reservaAReagendar: reserva,
                        );
                      },
                    ),
                  ).then((_) => cargar());
                },
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.flight_takeoff, color: Color(0xFFF4B875)),
                title: const Text("Cambiar de vuelo", style: TextStyle(color: Colors.white)),
                subtitle: const Text("Buscar vuelo en otra fecha u horario", style: TextStyle(color: Colors.white54)),
                onTap: () {
                  Navigator.pop(context); // Close bottom sheet
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => VuelosPage(reservaAReagendar: reserva)),
                  ).then((_) => cargar());
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Mis Reservas", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  const Color(0xFF1B1534).withOpacity(0.7),
                  const Color(0xFF1B1534).withOpacity(0.9),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: cargando
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFF4B875)))
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        if (mensaje.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(mensaje, style: const TextStyle(color: Colors.redAccent)),
                          ),
                        Expanded(
                          child: reservas.isEmpty
                              ? const Center(child: Text("No tienes reservas activas.", style: TextStyle(color: Colors.white70, fontSize: 16)))
                              : ListView.builder(
                                  itemCount: reservas.length,
                                  itemBuilder: (context, index) => ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                      child: Container(
                                        margin: const EdgeInsets.only(bottom: 16),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                                        ),
                                        child: ReservaCard(
                                          reserva: reservas[index],
                                          onCancelar: () => cancelar(reservas[index].id),
                                          onEditar: () => reagendar(reservas[index]),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
