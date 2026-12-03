import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/usuario.dart';
import '../services/sesion.dart';
import '../utils.dart';

class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({super.key});

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellidos = TextEditingController();
  final _correo = TextEditingController();
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmar = TextEditingController();
  Usuario? _usuario;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final u = await BaseDatos.obtenerUsuario(Sesion.usuarioId!);
    if (!mounted || u == null) return;
    setState(() {
      _usuario = u;
      _nombre.text = u.nombre;
      _apellidos.text = u.apellidos;
      _correo.text = u.correo;
    });
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellidos.dispose();
    _correo.dispose();
    _actual.dispose();
    _nueva.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final u = _usuario!;
    final correo = _correo.text.trim().toLowerCase();

    final otro = await BaseDatos.buscarPorCorreo(correo);
    if (!mounted) return;
    if (otro != null && otro.id != u.id) {
      mostrarMensaje(context, 'Ese correo ya lo usa otra cuenta');
      return;
    }

    if (_nueva.text.isNotEmpty) {
      if (cifrarPassword(_actual.text) != u.password) {
        mostrarMensaje(context, 'La contraseña actual no es correcta');
        return;
      }
      u.password = cifrarPassword(_nueva.text);
    }

    u.nombre = _nombre.text.trim();
    u.apellidos = _apellidos.text.trim();
    u.correo = correo;
    await BaseDatos.actualizarUsuario(u);
    if (!mounted) return;
    mostrarMensaje(context, 'Datos actualizados');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar mis datos')),
      body: _usuario == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _nombre,
                            decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _apellidos,
                            decoration: const InputDecoration(labelText: 'Apellidos', border: OutlineInputBorder()),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _correo,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || !correoValido(v)) ? 'Correo no válido' : null,
                          ),
                          const SizedBox(height: 24),
                          const Text('Cambiar contraseña (opcional)', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _actual,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Contraseña actual',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nueva,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Contraseña nueva',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                (v != null && v.isNotEmpty && v.length < 8) ? 'Debe tener al menos 8 caracteres' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmar,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Confirmar contraseña nueva',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => v != _nueva.text ? 'Las contraseñas no coinciden' : null,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                  child: const Text('Cancelar'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: _guardar,
                                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                  child: const Text('Guardar'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
