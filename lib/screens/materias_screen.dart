import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/materia.dart';
import '../services/notificaciones.dart';
import '../services/sesion.dart';
import '../utils.dart';

class MateriasScreen extends StatefulWidget {
  const MateriasScreen({super.key});

  @override
  State<MateriasScreen> createState() => _MateriasScreenState();
}

class _MateriasScreenState extends State<MateriasScreen> {
  List<Materia> _materias = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final materias = await BaseDatos.obtenerMaterias(Sesion.usuarioId!);
    if (!mounted) return;
    setState(() {
      _materias = materias;
      _cargando = false;
    });
  }

  Future<void> _eliminar(Materia materia) async {
    final ok = await confirmar(
      context,
      'Eliminar materia',
      'Se eliminará "${materia.nombre}" y también todas sus tareas. ¿Deseas continuar?',
    );
    if (!ok) return;

    final tareas = await BaseDatos.obtenerTareasDeMateria(materia.id!);
    for (final t in tareas) {
      await Notificaciones.cancelar(t.id!);
    }
    await BaseDatos.eliminarMateria(materia.id!);
    if (!mounted) return;
    mostrarMensaje(context, 'Materia eliminada');
    _cargar();
  }

  void _accionesRapidas(Materia materia) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(materia.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.pushNamed(this.context, '/materia_form', arguments: materia);
                _cargar();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _eliminar(materia);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _textoPendientes(int n) {
    if (n == 0) return 'Sin pendientes';
    if (n == 1) return '1 tarea pendiente';
    return '$n tareas pendientes';
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: const Text('Materias')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva materia',
        onPressed: () async {
          await Navigator.pushNamed(context, '/materia_form');
          _cargar();
        },
        child: const Icon(Icons.add),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _materias.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('Aún no tienes materias.\nToca + para agregar la primera.', textAlign: TextAlign.center),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ancho >= 700 ? 2 : 1,
                mainAxisExtent: 80,
                crossAxisSpacing: 8,
              ),
              itemCount: _materias.length,
              itemBuilder: (context, i) {
                final m = _materias[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: Color(m.color),
                      foregroundColor: Colors.white,
                      child: Text(m.nombre[0].toUpperCase()),
                    ),
                    title: Text(
                      m.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(_textoPendientes(m.pendientes)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.pushNamed(context, '/materia', arguments: m.id);
                      _cargar();
                    },
                    onLongPress: () => _accionesRapidas(m),
                  ),
                );
              },
            ),
    );
  }
}
