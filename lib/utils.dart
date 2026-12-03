import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Contrasena cifrada con SHA-256
String cifrarPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

bool correoValido(String correo) {
  return RegExp(r'^[\w.\-]+@[\w\-]+(\.[\w\-]+)+$').hasMatch(correo.trim());
}

Color colorPrioridad(int prioridad) {
  if (prioridad == 1) return Colors.red;
  if (prioridad == 2) return Colors.orange;
  return Colors.green;
}

String textoPrioridad(int prioridad) {
  if (prioridad == 1) return 'Alta';
  if (prioridad == 2) return 'Media';
  return 'Baja';
}

String textoEstado(String estado) {
  if (estado == 'pendiente') return 'Pendiente';
  if (estado == 'en_proceso') return 'En proceso';
  return 'Completada';
}

const Map<int, String> opcionesRecordatorio = {
  0: 'Sin recordatorio',
  60: '1 hora antes',
  120: '2 horas antes',
  1440: '1 día antes',
  4320: '3 días antes',
};

const List<int> coloresMaterias = [
  0xFF3F51B5,
  0xFF43A047,
  0xFFFB8C00,
  0xFFE53935,
  0xFF8E24AA,
  0xFF00897B,
  0xFF6D4C41,
  0xFFD81B60,
];

bool mismoDia(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String formatoHora(DateTime fecha) => DateFormat('HH:mm').format(fecha);

String formatoFechaCorta(DateTime fecha) {
  final hoy = DateTime.now();
  final manana = hoy.add(const Duration(days: 1));
  String dia;
  if (mismoDia(fecha, hoy)) {
    dia = 'Hoy';
  } else if (mismoDia(fecha, manana)) {
    dia = 'Mañana';
  } else {
    dia = DateFormat('EEE d MMM', 'es').format(fecha);
  }
  return '$dia · ${formatoHora(fecha)}';
}

String formatoFechaLarga(DateTime fecha) {
  return "${DateFormat("EEEE d 'de' MMMM 'de' y", 'es').format(fecha)} · ${formatoHora(fecha)}";
}

Future<bool> confirmar(BuildContext context, String titulo, String mensaje) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Aceptar')),
      ],
    ),
  );
  return respuesta ?? false;
}

void mostrarMensaje(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}
