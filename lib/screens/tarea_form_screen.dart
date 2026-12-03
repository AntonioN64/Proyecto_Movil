import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/base_datos.dart';
import '../models/materia.dart';
import '../models/tarea.dart';
import '../services/notificaciones.dart';
import '../services/sesion.dart';
import '../utils.dart';

class TareaFormScreen extends StatefulWidget {
  const TareaFormScreen({super.key});

  @override
  State<TareaFormScreen> createState() => _TareaFormScreenState();
}

class _TareaFormScreenState extends State<TareaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _descripcion = TextEditingController();

  Tarea? _editando;
  List<Materia> _materias = [];
  bool _cargando = true;
  bool _leidoArgumento = false;
  bool _intentoGuardar = false;

  int? _materiaId;
  DateTime? _fecha;
  TimeOfDay? _hora;
  int _prioridad = 2;
  String _estado = 'pendiente';
  String? _imagen;
  int _recordatorio = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_leidoArgumento) return;
    _leidoArgumento = true;

    final argumento = ModalRoute.of(context)!.settings.arguments;
    if (argumento is Tarea) {
      _editando = argumento;
      _titulo.text = argumento.titulo;
      _descripcion.text = argumento.descripcion;
      _materiaId = argumento.materiaId;
      _fecha = argumento.fecha;
      _hora = TimeOfDay.fromDateTime(argumento.fecha);
      _prioridad = argumento.prioridad;
      _estado = argumento.estado;
      _imagen = argumento.imagen;
      _recordatorio = argumento.recordatorio;
    } else if (argumento is int) {
      _materiaId = argumento;
    }
    _cargarMaterias();
  }

  Future<void> _cargarMaterias() async {
    final materias = await BaseDatos.obtenerMaterias(Sesion.usuarioId!);
    if (!mounted) return;
    setState(() {
      _materias = materias;
      _cargando = false;
    });
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha ?? hoy,
      firstDate: DateTime(hoy.year - 1),
      lastDate: DateTime(hoy.year + 3),
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  Future<void> _elegirHora() async {
    final elegida = await showTimePicker(context: context, initialTime: _hora ?? const TimeOfDay(hour: 23, minute: 59));
    if (elegida != null) setState(() => _hora = elegida);
  }

  Future<void> _tomarFoto(ImageSource fuente) async {
    try {
      final foto = await ImagePicker().pickImage(source: fuente, imageQuality: 70, maxWidth: 1600);
      if (foto == null) return;

      final carpeta = await getApplicationDocumentsDirectory();
      final nombre = 'tarea_${DateTime.now().millisecondsSinceEpoch}${p.extension(foto.path)}';
      final copia = await File(foto.path).copy(p.join(carpeta.path, nombre));
      setState(() => _imagen = copia.path);
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje(context, 'No se pudo obtener la foto');
    }
  }

  void _opcionesFoto() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tomar foto con la cámara'),
              onTap: () {
                Navigator.pop(context);
                _tomarFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () {
                Navigator.pop(context);
                _tomarFoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    setState(() => _intentoGuardar = true);
    final formularioOk = _formKey.currentState!.validate();
    if (!formularioOk || _fecha == null || _hora == null) return;

    final fechaEntrega = DateTime(_fecha!.year, _fecha!.month, _fecha!.day, _hora!.hour, _hora!.minute);

    final tarea = Tarea(
      id: _editando?.id,
      titulo: _titulo.text.trim(),
      descripcion: _descripcion.text.trim(),
      fecha: fechaEntrega,
      prioridad: _prioridad,
      estado: _estado,
      imagen: _imagen,
      recordatorio: _recordatorio,
      materiaId: _materiaId!,
      materiaNombre: _materias.firstWhere((m) => m.id == _materiaId).nombre,
    );

    if (_editando == null) {
      tarea.id = await BaseDatos.insertarTarea(tarea);
    } else {
      await BaseDatos.actualizarTarea(tarea);
    }

    await Notificaciones.programar(tarea);

    if (!mounted) return;
    mostrarMensaje(context, _editando == null ? 'Tarea guardada' : 'Cambios guardados');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando == null ? 'Nueva tarea' : 'Editar tarea')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Form(key: _formKey, child: _campos()),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _campos() {
    final errorFecha = _intentoGuardar && (_fecha == null || _hora == null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _titulo,
          decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'El título no puede estar vacío' : null,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _materias.any((m) => m.id == _materiaId) ? _materiaId : null,
          decoration: const InputDecoration(labelText: 'Materia', border: OutlineInputBorder()),
          items: _materias
              .map(
                (m) => DropdownMenuItem(
                  value: m.id,
                  child: Row(
                    children: [
                      CircleAvatar(radius: 6, backgroundColor: Color(m.color)),
                      const SizedBox(width: 8),
                      Text(m.nombre),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _materiaId = v),
          validator: (v) => v == null ? 'Selecciona una materia' : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _elegirFecha,
                icon: const Icon(Icons.calendar_today),
                label: Text(_fecha == null ? 'Fecha de entrega' : DateFormat('dd/MM/yyyy').format(_fecha!)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _elegirHora,
                icon: const Icon(Icons.access_time),
                label: Text(_hora == null ? 'Hora' : _hora!.format(context)),
              ),
            ),
          ],
        ),
        if (errorFecha)
          const Padding(
            padding: EdgeInsets.only(top: 6, left: 12),
            child: Text('Elige la fecha y la hora de entrega', style: TextStyle(color: Colors.red, fontSize: 12)),
          ),
        const SizedBox(height: 16),
        const Text('Prioridad'),
        const SizedBox(height: 6),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 3, label: Text('Baja')),
            ButtonSegment(value: 2, label: Text('Media')),
            ButtonSegment(value: 1, label: Text('Alta')),
          ],
          selected: {_prioridad},
          onSelectionChanged: (s) => setState(() => _prioridad = s.first),
        ),
        const SizedBox(height: 16),
        const Text('Estado'),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'pendiente', label: Text('Pendiente')),
            ButtonSegment(value: 'en_proceso', label: Text('En proceso')),
            ButtonSegment(value: 'completada', label: Text('Completada')),
          ],
          selected: {_estado},
          onSelectionChanged: (s) => setState(() => _estado = s.first),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descripcion,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Descripción',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        if (_imagen != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(File(_imagen!), height: 180, fit: BoxFit.cover),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _imagen = null),
            icon: const Icon(Icons.close),
            label: const Text('Quitar foto'),
          ),
        ],
        OutlinedButton.icon(
          onPressed: _opcionesFoto,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(_imagen == null ? 'Adjuntar foto de instrucciones' : 'Cambiar foto'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _recordatorio,
          decoration: const InputDecoration(labelText: 'Recordatorio', border: OutlineInputBorder()),
          items: opcionesRecordatorio.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _recordatorio = v ?? 0),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _guardar,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('Guardar tarea'),
        ),
      ],
    );
  }
}
