import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/usuario.dart';
import '../services/sesion.dart';
import '../utils.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Usuario? _usuario;
  int _completadas = 0;
  int _pendientes = 0;
  int _materias = 0;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final usuario = await BaseDatos.obtenerUsuario(Sesion.usuarioId!);
    final tareas = await BaseDatos.obtenerTareas(Sesion.usuarioId!);
    final materias = await BaseDatos.obtenerMaterias(Sesion.usuarioId!);
    if (!mounted) return;
    setState(() {
      _usuario = usuario;
      _completadas = tareas.where((t) => t.completada).length;
      _pendientes = tareas.length - _completadas;
      _materias = materias.length;
    });
  }

  Future<void> _cerrarSesion() async {
    final ok = await confirmar(context, 'Cerrar sesión', '¿Deseas cerrar tu sesión?');
    if (!ok) return;
    await Sesion.cerrar();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Widget _estadistica(String numero, String texto, IconData icono) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icono, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 4),
              Text(numero, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(texto, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = _usuario;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: u == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 40,
                        child: Text(
                          '${u.nombre[0]}${u.apellidos.isNotEmpty ? u.apellidos[0] : ''}'.toUpperCase(),
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(u.nombreCompleto, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                    Text(u.correo, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    const Text('Resumen del semestre', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _estadistica('$_completadas', 'Completadas', Icons.check_circle_outline),
                        _estadistica('$_pendientes', 'Por hacer', Icons.pending_actions),
                        _estadistica('$_materias', 'Materias', Icons.book_outlined),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: const Text('Editar mis datos'),
                            subtitle: const Text('Nombre, correo y contraseña'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await Navigator.pushNamed(context, '/editar_perfil');
                              _cargar();
                            },
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            secondary: const Icon(Icons.dark_mode_outlined),
                            title: const Text('Tema oscuro'),
                            value: oscuro,
                            onChanged: (valor) => Sesion.cambiarTema(valor),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.logout, color: Colors.red),
                            title: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
                            onTap: _cerrarSesion,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
