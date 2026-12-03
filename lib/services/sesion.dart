import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> temaApp = ValueNotifier(ThemeMode.system);

// Sesion guardada en el dispositivo
class Sesion {
  static int? usuarioId;

  static Future<void> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    usuarioId = prefs.getInt('usuario_id');
    final tema = prefs.getString('tema') ?? 'sistema';
    if (tema == 'oscuro') {
      temaApp.value = ThemeMode.dark;
    } else if (tema == 'claro') {
      temaApp.value = ThemeMode.light;
    } else {
      temaApp.value = ThemeMode.system;
    }
  }

  static Future<void> guardar(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('usuario_id', id);
    usuarioId = id;
  }

  static Future<void> cerrar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('usuario_id');
    usuarioId = null;
  }

  static Future<void> cambiarTema(bool oscuro) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tema', oscuro ? 'oscuro' : 'claro');
    temaApp.value = oscuro ? ThemeMode.dark : ThemeMode.light;
  }
}
