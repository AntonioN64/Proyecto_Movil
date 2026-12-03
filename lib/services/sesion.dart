import 'package:shared_preferences/shared_preferences.dart';

// Sesion guardada en el dispositivo
class Sesion {
  static int? usuarioId;

  static Future<void> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    usuarioId = prefs.getInt('usuario_id');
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
}
