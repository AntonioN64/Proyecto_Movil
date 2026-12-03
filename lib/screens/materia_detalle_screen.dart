import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/materia.dart';
import '../models/tarea.dart';
import '../services/notificaciones.dart';
import '../utils.dart';
import '../widgets/tarea_tile.dart';

class MateriaDetalleScreen extends StatefulWidget {
  const MateriaDetalleScreen({super.key});

  @override
  State<MateriaDetalleScreen> createState() => _MateriaDetalleScreenState();
}

class _MateriaDetalleScreenState extends State<MateriaDetalleScreen> {
  int? _materiaId;
  Materia? _materia;
  List<Tarea> _tareas = [];
  bool _cargando = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_materiaId == null) {
      _materiaId = ModalRoute.of(context)!.settings.arguments as int;
      _cargar();
    }
  }

  Future<void> _cargar() async {
    final materia = await BaseDatos.obtenerMateria(_materiaId!);
    final tareas = await BaseDatos.obtenerTareasDeMateria(_materiaId!);
    if (!mounted) return;
    setState(() {
      _materia = materia;
      _tareas = tareas;
      _cargando = false;
    });
  }

  Future<void> _editar() async {
    await Navigator.pushNamed(context, '/materia_form', arguments: _materia);
    _cargar();
  }

  Future<void> _eliminar() async {
    final ok = await confirmar(
      context,
      'Eliminar materia',
      'Se eliminará "${_materia!.nombre}" y también todas sus tareas. ¿Deseas continuar?',
    );
    if (!ok) return;
    for (final t in _tareas) {
      await Notificaciones.cancelar(t.id!);
    }
    await BaseDatos.eliminarMateria(_materiaId!);
    if (!mounted) return;
    mostrarMensaje(context, 'Materia eliminada');
    Navigator.pop(context);
  }

  Future<void> _alternarCompletada(Tarea t) async {
    t.estado = t.completada ? 'pendiente' : 'completada';
    await BaseDatos.cambiarEstado(t.id!, t.estado);
    await Notificaciones.programar(t);
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_materia == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('La materia ya no existe')),
      );
    }

    final m = _materia!;
    return Scaffold(
      appBar: AppBar(
        title: Text(m.nombre),
        actions: [
          IconButton(onPressed: _editar, icon: const Icon(Icons.edit_outlined), tooltip: 'Editar'),
          IconButton(onPressed: _eliminar, icon: const Icon(Icons.delete_outline), tooltip: 'Eliminar'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, '/tarea_form', arguments: m.id);
          _cargar();
        },
        icon: const Icon(Icons.add),
        label: const Text('Tarea'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: Color(m.color),
                foregroundColor: Colors.white,
                child: Text(m.nombre[0].toUpperCase(), style: const TextStyle(fontSize: 22)),
              ),
              title: Text('Profesor: ${m.profesor}'),
              subtitle: Text(m.notas.isEmpty ? 'Sin notas' : m.notas),
            ),
          ),
          const SizedBox(height: 12),
          Text('Tareas (${_tareas.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (_tareas.isEmpty) const Text('Esta materia todavía no tiene tareas.'),
          ..._tareas.map(
            (t) => TareaTile(
              tarea: t,
              onTap: () async {
                await Navigator.pushNamed(context, '/tarea', arguments: t.id);
                _cargar();
              },
              onCheck: (_) => _alternarCompletada(t),
            ),
          ),
        ],
      ),
    );
  }
}
