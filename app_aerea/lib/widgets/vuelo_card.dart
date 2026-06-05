import 'package:flutter/material.dart';
import '../models/vuelo.dart';
import '../config/api_config.dart';

class TicketClipper extends CustomClipper<Path> {
  final double holeRadius;
  final double rightWidth;

  TicketClipper({this.holeRadius = 12, this.rightWidth = 110});

  @override
  Path getClip(Size size) {
    final path = Path();
    final clipCenter = size.width - rightWidth;

    path.lineTo(clipCenter - holeRadius, 0);
    path.arcToPoint(
      Offset(clipCenter + holeRadius, 0),
      radius: Radius.circular(holeRadius),
      clockwise: false,
    );
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(clipCenter + holeRadius, size.height);
    path.arcToPoint(
      Offset(clipCenter - holeRadius, size.height),
      radius: Radius.circular(holeRadius),
      clockwise: false,
    );
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashHeight = 5, dashSpace = 5, startY = 0;
    final paint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 2;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class VueloCard extends StatelessWidget {
  final Vuelo vuelo;
  final VoidCallback onReservar;

  const VueloCard({
    super.key,
    required this.vuelo,
    required this.onReservar,
  });

  String formatTime(String time) {
    if (time.length >= 5) return time.substring(0, 5);
    return time;
  }

  @override
  Widget build(BuildContext context) {
    final double rightWidth = 110;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: ClipPath(
        clipper: TicketClipper(rightWidth: rightWidth),
        child: Container(
          color: const Color(0xFF393453),
          child: Row(
            children: [
              // Left part: details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.flight, color: Color(0xFFF4B875), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            vuelo.aerolinea.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF4B875),
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(vuelo.origen, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(
                                formatTime(vuelo.horaSalida),
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white24, size: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(vuelo.destino, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(
                                formatTime(vuelo.horaLlegada),
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.white54, size: 14),
                          const SizedBox(width: 4),
                          Text(vuelo.fecha, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          const Spacer(),
                          const Icon(Icons.event_seat, color: Colors.white54, size: 14),
                          const SizedBox(width: 4),
                          Text("${vuelo.asientosDisponibles} libres", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              
              // Dashed divider
              SizedBox(
                width: 2,
                height: 130, // Approximate height of the card
                child: CustomPaint(
                  painter: DashedLinePainter(),
                ),
              ),

              // Right part: price and button
              SizedBox(
                width: rightWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "PRECIO",
                        style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "\$${vuelo.precio.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          onPressed: onReservar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF4B875),
                            foregroundColor: const Color(0xFF1B1534),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: Text(ApiConfig.isAdmin ? "Editar" : "Seleccionar", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}