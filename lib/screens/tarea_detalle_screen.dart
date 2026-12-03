import 'dart:io';

import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/tarea.dart';
import '../services/notificaciones.dart';
import '../utils.dart';

class TareaDetalleScreen extends StatelessWidget {
  const TareaDetalleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments as int;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: TareaDetalleVista(tareaId: id, onEliminada: () => Navigator.pop(context)),
    );
  }
}

class TareaDetalleVista extends StatefulWidget {
  final int tareaId;
  final VoidCallback? onCambio;
  final VoidCallback? onEliminada;

  const TareaDetalleVista({super.key, required this.tareaId, this.onCambio, this.onEliminada});

  @override
  State<TareaDetalleVista> createState() => _TareaDetalleVistaState();
}

class _TareaDetalleVistaState extends State<TareaDetalleVista> {
  Tarea? _tarea;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final tarea = await BaseDatos.obtenerTarea(widget.tareaId);
    if (!mounted) return;
    setState(() {
      _tarea = tarea;
      _cargando = false;
    });
  }

  Future<void> _alternarCompletada() async {
    final t = _tarea!;
    t.estado = t.completada ? 'pendiente' : 'completada';
    await BaseDatos.cambiarEstado(t.id!, t.estado);
    await Notificaciones.programar(t);
    await _cargar();
    widget.onCambio?.call();
  }

  Future<void> _editar() async {
    await Navigator.pushNamed(context, '/tarea_form', arguments: _tarea);
    await _cargar();
    widget.onCambio?.call();
  }

  Future<void> _eliminar() async {
    final ok = await confirmar(
      context,
      'Eliminar tarea',
      '¿Seguro que quieres eliminar "${_tarea!.titulo}"? Esta acción no se puede deshacer.',
    );
    if (!ok) return;
    await BaseDatos.eliminarTarea(_tarea!.id!);
    await Notificaciones.cancelar(_tarea!.id!);
    if (!mounted) return;
    mostrarMensaje(context, 'Tarea eliminada');
    widget.onEliminada?.call();
  }

  Widget _etiqueta(String texto, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)),
      child: Text(
        texto,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _seccion(String titulo, Widget contenido) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo.toUpperCase(),
            style: TextStyle(fontSize: 11, letterSpacing: 1, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          contenido,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_tarea == null) return const Center(child: Text('La tarea ya no existe'));

    final t = _tarea!;
    final colorEstado = t.completada ? Colors.green : (t.estado == 'en_proceso' ? Colors.blue : Colors.grey);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.titulo, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          Text(t.materiaNombre ?? '', style: TextStyle(color: Color(t.materiaColor ?? 0xFF9E9E9E))),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _etiqueta('Prioridad ${textoPrioridad(t.prioridad).toLowerCase()}', colorPrioridad(t.prioridad)),
              _etiqueta(textoEstado(t.estado), colorEstado),
            ],
          ),
          const Divider(height: 32),
          _seccion('Fecha de entrega', Text(formatoFechaLarga(t.fecha))),
          _seccion('Descripción', Text(t.descripcion.isEmpty ? 'Sin descripción' : t.descripcion)),
          _seccion(
            'Foto de las instrucciones',
            t.imagen != null && File(t.imagen!).existsSync()
                ? GestureDetector(
                    onTap: () => _verFoto(t.imagen!),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(File(t.imagen!), height: 200, width: double.infinity, fit: BoxFit.cover),
                    ),
                  )
                : const Text('Sin foto adjunta'),
          ),
          _seccion('Recordatorio', Text(opcionesRecordatorio[t.recordatorio] ?? 'Sin recordatorio')),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _alternarCompletada,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            icon: Icon(t.completada ? Icons.undo : Icons.check),
            label: Text(t.completada ? 'Marcar como pendiente' : 'Marcar como completada'),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(onPressed: _editar, icon: const Icon(Icons.edit_outlined), label: const Text('Editar')),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: _eliminar,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _verFoto(String ruta) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
          body: Center(child: InteractiveViewer(child: Image.file(File(ruta)))),
        ),
      ),
    );
  }
}
