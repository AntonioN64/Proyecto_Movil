import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../utils.dart';

class RecuperarScreen extends StatefulWidget {
  const RecuperarScreen({super.key});

  @override
  State<RecuperarScreen> createState() => _RecuperarScreenState();
}

class _RecuperarScreenState extends State<RecuperarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _nombre = TextEditingController();
  final _apellidos = TextEditingController();
  final _password = TextEditingController();
  final _confirmar = TextEditingController();

  @override
  void dispose() {
    _correo.dispose();
    _nombre.dispose();
    _apellidos.dispose();
    _password.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _recuperar() async {
    if (!_formKey.currentState!.validate()) return;

    final usuario = await BaseDatos.buscarPorCorreo(_correo.text.trim().toLowerCase());
    if (!mounted) return;

    final datosCorrectos =
        usuario != null &&
        usuario.nombre.toLowerCase() == _nombre.text.trim().toLowerCase() &&
        usuario.apellidos.toLowerCase() == _apellidos.text.trim().toLowerCase();

    if (!datosCorrectos) {
      mostrarMensaje(context, 'Los datos no coinciden con ninguna cuenta');
      return;
    }

    usuario.password = cifrarPassword(_password.text);
    await BaseDatos.actualizarUsuario(usuario);
    if (!mounted) return;
    mostrarMensaje(context, 'Contraseña actualizada, ya puedes iniciar sesión');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar acceso')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text('Confirma los datos de tu cuenta para crear una contraseña nueva.'),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _correo,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Correo electrónico', border: OutlineInputBorder()),
                      validator: (valor) {
                        if (valor == null || !correoValido(valor)) return 'Correo no válido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nombre,
                      decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
                      validator: (valor) => (valor == null || valor.trim().isEmpty) ? 'Campo obligatorio' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _apellidos,
                      decoration: const InputDecoration(labelText: 'Apellidos', border: OutlineInputBorder()),
                      validator: (valor) => (valor == null || valor.trim().isEmpty) ? 'Campo obligatorio' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña nueva (mínimo 8 caracteres)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (valor) =>
                          (valor == null || valor.length < 8) ? 'La contraseña debe tener al menos 8 caracteres' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmar,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirmar contraseña',
                        border: OutlineInputBorder(),
                      ),
                      validator: (valor) => valor != _password.text ? 'Las contraseñas no coinciden' : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _recuperar,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      child: const Text('Cambiar contraseña'),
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
