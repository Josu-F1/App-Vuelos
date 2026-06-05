import 'package:flutter/material.dart';
import '../models/asiento.dart';

class AsientoBoton extends StatelessWidget {
  final Asiento asiento;
  final bool seleccionado;
  final VoidCallback onTap;

  const AsientoBoton({
    super.key,
    required this.asiento,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color color;

    if (asiento.reservado) {
      color = Colors.redAccent;
    } else if (seleccionado) {
      color = const Color(0xFFF4B875);
    } else {
      color = Colors.white.withOpacity(0.2);
    }

    return InkWell(
      onTap: asiento.disponible ? onTap : null,
      child: Container(
        width: 58,
        height: 48,
        alignment: Alignment.center,
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          asiento.numeroAsiento,
          style: TextStyle(
            color: seleccionado ? const Color(0xFF1B1534) : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}