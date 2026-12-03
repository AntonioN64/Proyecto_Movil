import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/materia.dart';
import '../services/sesion.dart';
import '../utils.dart';

class MateriaFormScreen extends StatefulWidget {
  const MateriaFormScreen({super.key});

  @override
  State<MateriaFormScreen> createState() => _MateriaFormScreenState();
}

class _MateriaFormScreenState extends State<MateriaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _profesor = TextEditingController();
  final _notas = TextEditingController();
  int _color = coloresMaterias[0];
  Materia? _editando;
  bool _leidoArgumento = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_leidoArgumento) return;
    _leidoArgumento = true;

    final argumento = ModalRoute.of(context)!.settings.arguments;
    if (argumento is Materia) {
      _editando = argumento;
      _nombre.text = argumento.nombre;
      _profesor.text = argumento.profesor;
      _notas.text = argumento.notas;
      _color = argumento.color;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _profesor.dispose();
    _notas.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final materia = Materia(
      id: _editando?.id,
      nombre: _nombre.text.trim(),
      profesor: _profesor.text.trim(),
      color: _color,
      notas: _notas.text.trim(),
      usuarioId: Sesion.usuarioId!,
    );

    if (_editando == null) {
      await BaseDatos.insertarMateria(materia);
    } else {
      await BaseDatos.actualizarMateria(materia);
    }
    if (!mounted) return;
    mostrarMensaje(context, _editando == null ? 'Materia agregada' : 'Cambios guardados');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando == null ? 'Nueva materia' : 'Editar materia')),
      body: SafeArea(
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
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la materia',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe el nombre de la materia' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _profesor,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nombre del profesor', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe el nombre del profesor' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Color de identificación'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: coloresMaterias.map((c) {
                        final elegido = c == _color;
                        return GestureDetector(
                          onTap: () => setState(() => _color = c),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(c),
                            child: elegido ? const Icon(Icons.check, color: Colors.white) : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notas,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Horario o notas (opcional)',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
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
