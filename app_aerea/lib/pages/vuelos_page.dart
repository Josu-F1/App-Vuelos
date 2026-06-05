import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vuelo.dart';
import '../models/reserva.dart';
import '../services/vuelos_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import '../widgets/vuelo_card.dart';
import 'reservas_page.dart';
import 'seleccion_asientos_page.dart';
import 'crear_vuelo_page.dart';
import 'login_page.dart';

class VuelosPage extends StatefulWidget {
  final Reserva? reservaAReagendar;

  const VuelosPage({super.key, this.reservaAReagendar});

  @override
  State<VuelosPage> createState() => _VuelosPageState();
}

class _VuelosPageState extends State<VuelosPage> {
  final VuelosService vuelosService = VuelosService();
  final AuthService authService = AuthService();
  List<Vuelo> vuelos = [];
  bool cargando = true;
  String mensaje = "";
  
  Timer? _sessionTimer;
  String tiempoRestante = "--:--";

  final origenCtrl = TextEditingController();
  final destinoCtrl = TextEditingController();
  
  DateTime? fechaInicio;
  DateTime? fechaFin;

  @override
  void initState() {
    super.initState();
    if (widget.reservaAReagendar != null) {
      origenCtrl.text = widget.reservaAReagendar!.origen;
      destinoCtrl.text = widget.reservaAReagendar!.destino;
    }
    buscar();
    iniciarTemporizadorSesion();
  }

  Future<void> iniciarTemporizadorSesion() async {
    final prefs = await SharedPreferences.getInstance();
    final expiracionStr = prefs.getString('expiracion');
    if (expiracionStr != null) {
      final expiracionDate = DateTime.tryParse(expiracionStr);
      if (expiracionDate != null) {
        _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          final ahora = DateTime.now();
          final diferencia = expiracionDate.difference(ahora);
          
          if (diferencia.isNegative) {
            timer.cancel();
            cerrarSesion();
          } else {
            if (mounted) {
              setState(() {
                final minutos = diferencia.inMinutes.remainder(60).toString().padLeft(2, '0');
                final segundos = diferencia.inSeconds.remainder(60).toString().padLeft(2, '0');
                tiempoRestante = "$minutos:$segundos";
              });
            }
          }
        });
      }
    }
  }

  Future<void> buscar() async {
    setState(() {
      cargando = true;
      mensaje = "";
    });

    try {
      final data = await vuelosService.buscarVuelos(
        origen: origenCtrl.text.trim(),
        destino: destinoCtrl.text.trim(),
        fechaInicio: fechaInicio != null ? DateFormat('yyyy-MM-dd').format(fechaInicio!) : null,
        fechaFin: fechaFin != null ? DateFormat('yyyy-MM-dd').format(fechaFin!) : null,
      );
      if (!mounted) return;
      setState(() {
        vuelos = data;
      });
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains("Sesión expirada") || e.toString().contains("token inválido") || e.toString().contains("401")) {
        cerrarSesion();
        return;
      }
      setState(() {
        mensaje = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  void abrirSeleccionAsientos(Vuelo vuelo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SeleccionAsientosPage(
        vuelo: vuelo,
        reservaAReagendar: widget.reservaAReagendar,
      )),
    );
  }

  void abrirMisReservas() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReservasPage()),
    );
  }

  Future<void> cerrarSesion() async {
    await authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  Future<void> seleccionarRangoFechas() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF4B875),
              onPrimary: Color(0xFF1B1534),
              surface: Color(0xFF2B2745),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        fechaInicio = picked.start;
        fechaFin = picked.end;
      });
    }
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    origenCtrl.dispose();
    destinoCtrl.dispose();
    super.dispose();
  }

  Widget _buildSearchForm() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF393453),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Buscar Vuelos",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2B2745),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: origenCtrl,
                    readOnly: widget.reservaAReagendar != null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]')),
                      LengthLimitingTextInputFormatter(30),
                    ],
                    style: TextStyle(color: widget.reservaAReagendar != null ? Colors.white54 : Colors.white, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      labelText: "Origen",
                      labelStyle: TextStyle(color: Colors.white54, fontSize: 12),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF5A5285),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.swap_horiz, color: Colors.white, size: 20),
                ),
                Expanded(
                  child: TextField(
                    controller: destinoCtrl,
                    readOnly: widget.reservaAReagendar != null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]')),
                      LengthLimitingTextInputFormatter(30),
                    ],
                    style: TextStyle(color: widget.reservaAReagendar != null ? Colors.white54 : Colors.white, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      labelText: "Destino",
                      labelStyle: TextStyle(color: Colors.white54, fontSize: 12),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: seleccionarRangoFechas,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2B2745),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Colors.white54, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    fechaInicio != null && fechaFin != null
                        ? "${DateFormat('MMM dd').format(fechaInicio!)} - ${DateFormat('MMM dd').format(fechaFin!)}"
                        : "Seleccionar Rango de Fechas",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: cargando ? null : buscar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF4B875),
                foregroundColor: const Color(0xFF1B1534),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                cargando ? "Buscando..." : "Buscar Vuelos",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2B2745),
      appBar: AppBar(
        title: Column(
          children: [
            const Text("Buscador de Vuelos", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text("Sesión expira en: $tiempoRestante", style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF2B2745),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: cerrarSesion,
          icon: const Icon(Icons.logout),
          tooltip: "Cerrar sesión",
        ),
        actions: [
          if (ApiConfig.isAdmin)
            IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CrearVueloPage())).then((_) => buscar());
              },
              icon: const Icon(Icons.add_circle_outline),
              tooltip: "Crear vuelo",
            ),
          IconButton(
            onPressed: abrirMisReservas,
            icon: const Icon(Icons.airplane_ticket),
            tooltip: "Mis reservas",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 200,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF393453), Color(0xFF2B2745)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Column(
            children: [
              _buildSearchForm(),
              const SizedBox(height: 8),
              if (mensaje.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(mensaje, style: const TextStyle(color: Colors.redAccent)),
                ),
              Expanded(
                child: cargando
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFF4B875)))
                    : vuelos.isEmpty
                        ? const Center(child: Text("No hay vuelos disponibles para esta búsqueda.", style: TextStyle(color: Colors.white54)))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            itemCount: vuelos.length,
                            itemBuilder: (context, index) {
                              return VueloCard(
                                vuelo: vuelos[index],
                                onReservar: () {
                                  if (ApiConfig.isAdmin) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CrearVueloPage(vueloAEditar: vuelos[index]),
                                      ),
                                    ).then((_) => buscar());
                                  } else {
                                    abrirSeleccionAsientos(vuelos[index]);
                                  }
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}