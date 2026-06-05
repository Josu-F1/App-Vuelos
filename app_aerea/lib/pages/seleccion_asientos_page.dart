import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/asiento.dart';
import '../models/vuelo.dart';
import '../models/reserva.dart';
import '../services/asiento_service.dart';
import '../services/reservas_service.dart';
import '../widgets/asiento_boton.dart';

class SeleccionAsientosPage extends StatefulWidget {
  final Vuelo vuelo;
  final Reserva? reservaAReagendar;

  const SeleccionAsientosPage({
    super.key,
    required this.vuelo,
    this.reservaAReagendar,
  });

  @override
  State<SeleccionAsientosPage> createState() => _SeleccionAsientosPageState();
}

class _SeleccionAsientosPageState extends State<SeleccionAsientosPage> {
  final AsientoService asientoService = AsientoService();
  final ReservasService reservasService = ReservasService();

  List<Asiento> asientos = [];
  List<String> seleccionados = [];

  bool cargando = true;
  bool reservando = false;
  String mensaje = "";

  @override
  void initState() {
    super.initState();
    cargarAsientos();
  }

  Future<void> cargarAsientos({bool limpiarMensaje = true}) async {
    setState(() {
      cargando = true;
      if (limpiarMensaje) {
        mensaje = "";
      }
    });

    try {
      final data = await asientoService.listarAsientos(widget.vuelo.id);
      if (!mounted) return;
      setState(() {
        asientos = data;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        mensaje = "No se pudieron cargar los asientos.";
      });
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  void cambiarSeleccion(Asiento asiento) {
    if (!asiento.disponible) return;

    setState(() {
      if (seleccionados.contains(asiento.numeroAsiento)) {
        seleccionados.remove(asiento.numeroAsiento);
      } else {
        seleccionados.add(asiento.numeroAsiento);
      }
    });
  }

  double get total {
    return seleccionados.length * widget.vuelo.precio;
  }

  Future<void> reservar() async {
    if (seleccionados.isEmpty) {
      setState(() {
        mensaje = "Debe seleccionar al menos un asiento.";
      });
      return;
    }

    setState(() {
      reservando = true;
      mensaje = "";
    });

    try {
      final respuesta = await asientoService.reservarAsientos(
        vueloId: widget.vuelo.id,
        asientos: seleccionados,
      );

      final codigo = respuesta["reserva"]["codigo_reserva"];

      if (widget.reservaAReagendar != null) {
        await reservasService.cancelarReserva(widget.reservaAReagendar!.id);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.reservaAReagendar != null 
            ? "Reserva reagendada correctamente: $codigo"
            : "Reserva creada correctamente: $codigo"),
          backgroundColor: Colors.green,
        ),
      );

      // Return to ReservasPage or pop twice to go back to list
      Navigator.pop(context);
      if (widget.reservaAReagendar != null) {
        Navigator.pop(context); // Also pop the VuelosPage to return to Mis Reservas
      }
    } catch (e) {
      final textoError = e.toString();

      String mensajeLimpio =
          "No se pudo registrar la reserva. Intente nuevamente.";

      if (textoError.contains("Uno o más asientos ya no están disponibles") ||
          textoError.contains(
              "Uno o m\\u00e1s asientos ya no est\\u00e1n disponibles") ||
          textoError.contains("asientos ya no est") ||
          textoError.contains("No se pudo registrar la reserva")) {
        mensajeLimpio =
            "Concurrencia detectada: el asiento seleccionado ya fue reservado por otro usuario. Actualice la lista e intente nuevamente.";
      }

      if (!mounted) return;

      setState(() {
        mensaje = mensajeLimpio;
        seleccionados.clear();
        reservando = false;
      });

      await Future.delayed(const Duration(seconds: 3));

      if (!mounted) return;

      await cargarAsientos(limpiarMensaje: false);
    } finally {
      if (mounted) {
        setState(() {
          reservando = false;
        });
      }
    }
  }

  Widget _leyenda(Color color, String texto) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 8),
        Text(texto, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vuelo = widget.vuelo;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Seleccionar Asientos", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  const Color(0xFF1B1534).withOpacity(0.8),
                  const Color(0xFF1B1534).withOpacity(0.95),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(vuelo.origen, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                    Text(vuelo.origen.substring(0, 3).toUpperCase(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                                  ],
                                ),
                                const Icon(Icons.flight_takeoff, color: Color(0xFFF4B875), size: 36),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(vuelo.destino, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                    Text(vuelo.destino.substring(0, 3).toUpperCase(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(color: Colors.white24, thickness: 1),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("${vuelo.fecha} | ${vuelo.horaSalida}", style: const TextStyle(color: Colors.white)),
                                Text("\$${vuelo.precio.toStringAsFixed(2)}", style: const TextStyle(color: Color(0xFFF4B875), fontWeight: FontWeight.bold, fontSize: 18)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _leyenda(Colors.white.withOpacity(0.2), "Disponible"),
                      _leyenda(const Color(0xFFF4B875), "Seleccionado"),
                      _leyenda(Colors.redAccent, "Reservado"),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: cargando
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFFF4B875)))
                        : SingleChildScrollView(
                            child: Center(
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: asientos.map((asiento) {
                                  return AsientoBoton(
                                    asiento: asiento,
                                    seleccionado: seleccionados.contains(asiento.numeroAsiento),
                                    onTap: () => cambiarSeleccion(asiento),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                  ),
                  if (mensaje.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: mensaje.contains("Concurrencia detectada") ? Colors.orangeAccent.withOpacity(0.2) : Colors.redAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: mensaje.contains("Concurrencia detectada") ? Colors.orangeAccent : Colors.redAccent),
                      ),
                      child: Text(
                        mensaje,
                        style: TextStyle(color: mensaje.contains("Concurrencia detectada") ? Colors.orangeAccent : Colors.redAccent, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF393453),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Asientos:", style: TextStyle(color: Colors.white54)),
                            Text(seleccionados.isEmpty ? "Ninguno" : seleccionados.join(", "), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total:", style: TextStyle(color: Colors.white54)),
                            Text("\$${total.toStringAsFixed(2)}", style: const TextStyle(color: Color(0xFFF4B875), fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: reservando || seleccionados.isEmpty ? null : reservar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF4B875),
                              foregroundColor: const Color(0xFF1B1534),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: reservando
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Color(0xFF1B1534), strokeWidth: 2))
                                : const Text("Confirmar Reserva", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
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