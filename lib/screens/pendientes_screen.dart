import 'package:flutter/material.dart';

import '../db/base_datos.dart';
import '../models/materia.dart';
import '../models/tarea.dart';
import '../services/notificaciones.dart';
import '../services/sesion.dart';
import '../utils.dart';
import '../widgets/tarea_tile.dart';
import 'tarea_detalle_screen.dart';

class PendientesScreen extends StatefulWidget {
  const PendientesScreen({super.key});

  @override
  State<PendientesScreen> createState() => _PendientesScreenState();
}

class _PendientesScreenState extends State<PendientesScreen> {
  List<Tarea> _tareas = [];
  List<Materia> _materias = [];
  bool _cargando = true;

  int? _filtroMateria;
  int? _filtroPrioridad;
  String _filtroEstado = 'activas';
  String _orden = 'fecha';

  int? _seleccionada;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final tareas = await BaseDatos.obtenerTareas(Sesion.usuarioId!);
    final materias = await BaseDatos.obtenerMaterias(Sesion.usuarioId!);
    if (!mounted) return;
    setState(() {
      _tareas = tareas;
      _materias = materias;
      _cargando = false;
    });
  }

  List<Tarea> get _tareasFiltradas {
    final lista = _tareas.where((t) {
      if (_filtroMateria != null && t.materiaId != _filtroMateria) return false;
      if (_filtroPrioridad != null && t.prioridad != _filtroPrioridad) return false;
      if (_filtroEstado == 'activas' && t.completada) return false;
      if (_filtroEstado != 'activas' && _filtroEstado != 'todas' && t.estado != _filtroEstado) {
        return false;
      }
      return true;
    }).toList();

    if (_orden == 'prioridad') {
      lista.sort((a, b) {
        final p = a.prioridad.compareTo(b.prioridad);
        return p != 0 ? p : a.fecha.compareTo(b.fecha);
      });
    } else {
      lista.sort((a, b) => a.fecha.compareTo(b.fecha));
    }
    return lista;
  }

  Future<void> _alternarCompletada(Tarea tarea) async {
    final nuevoEstado = tarea.completada ? 'pendiente' : 'completada';
    await BaseDatos.cambiarEstado(tarea.id!, nuevoEstado);
    tarea.estado = nuevoEstado;
    await Notificaciones.programar(tarea);
    if (!mounted) return;
    mostrarMensaje(context, tarea.completada ? 'Tarea completada' : 'Tarea marcada como pendiente');
    _cargar();
  }

  Future<void> _eliminar(Tarea tarea) async {
    setState(() {
      _tareas.remove(tarea);
      if (_seleccionada == tarea.id) _seleccionada = null;
    });
    await BaseDatos.eliminarTarea(tarea.id!);
    await Notificaciones.cancelar(tarea.id!);
    if (!mounted) return;
    mostrarMensaje(context, 'Tarea eliminada');
    _cargar();
  }

  Future<void> _nuevaTarea() async {
    if (_materias.isEmpty) {
      mostrarMensaje(context, 'Primero registra una materia en la pestaña Materias');
      return;
    }
    await Navigator.pushNamed(context, '/tarea_form');
    _cargar();
  }

  Future<void> _abrirTarea(Tarea tarea, bool pantallaAncha) async {
    if (pantallaAncha) {
      setState(() => _seleccionada = tarea.id);
    } else {
      await Navigator.pushNamed(context, '/tarea', arguments: tarea.id);
      _cargar();
    }
  }

  void _accionesRapidas(Tarea tarea) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(tarea.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tarea.materiaNombre ?? ''),
            ),
            ListTile(
              leading: Icon(tarea.completada ? Icons.undo : Icons.check_circle_outline),
              title: Text(tarea.completada ? 'Marcar como pendiente' : 'Marcar como completada'),
              onTap: () {
                Navigator.pop(context);
                _alternarCompletada(tarea);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.pushNamed(this.context, '/tarea_form', arguments: tarea);
                _cargar();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Eliminar', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                final ok = await confirmar(
                  this.context,
                  'Eliminar tarea',
                  '¿Seguro que quieres eliminar "${tarea.titulo}"?',
                );
                if (ok) _eliminar(tarea);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumenDelDia() {
    final ahora = DateTime.now();
    final activas = _tareas.where((t) => !t.completada).toList();
    final paraHoy = activas.where((t) => mismoDia(t.fecha, ahora)).length;
    final proximas = activas.where((t) => t.fecha.isAfter(ahora)).toList();

    String textoProxima = 'No tienes entregas próximas';
    if (proximas.isNotEmpty) {
      final p = proximas.first;
      textoProxima = 'Próxima entrega: ${p.titulo} (${formatoFechaCorta(p.fecha)})';
    }

    final colores = Theme.of(context).colorScheme;
    return Card(
      color: colores.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              paraHoy == 1 ? '1 tarea para hoy' : '$paraHoy tareas para hoy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colores.onPrimaryContainer),
            ),
            const SizedBox(height: 4),
            Text(textoProxima, style: TextStyle(color: colores.onPrimaryContainer)),
          ],
        ),
      ),
    );
  }

  Widget _filtros() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Icon(Icons.filter_list),
          const SizedBox(width: 8),
          DropdownButton<int?>(
            value: _filtroMateria,
            hint: const Text('Materia'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Todas las materias')),
              ..._materias.map((m) => DropdownMenuItem(value: m.id, child: Text(m.nombre))),
            ],
            onChanged: (v) => setState(() => _filtroMateria = v),
          ),
          const SizedBox(width: 16),
          DropdownButton<int?>(
            value: _filtroPrioridad,
            items: const [
              DropdownMenuItem(value: null, child: Text('Toda prioridad')),
              DropdownMenuItem(value: 1, child: Text('Alta')),
              DropdownMenuItem(value: 2, child: Text('Media')),
              DropdownMenuItem(value: 3, child: Text('Baja')),
            ],
            onChanged: (v) => setState(() => _filtroPrioridad = v),
          ),
          const SizedBox(width: 16),
          DropdownButton<String>(
            value: _filtroEstado,
            items: const [
              DropdownMenuItem(value: 'activas', child: Text('Sin completar')),
              DropdownMenuItem(value: 'pendiente', child: Text('Pendientes')),
              DropdownMenuItem(value: 'en_proceso', child: Text('En proceso')),
              DropdownMenuItem(value: 'completada', child: Text('Completadas')),
              DropdownMenuItem(value: 'todas', child: Text('Todas')),
            ],
            onChanged: (v) => setState(() => _filtroEstado = v!),
          ),
        ],
      ),
    );
  }

  Widget _lista(bool pantallaAncha) {
    final tareas = _tareasFiltradas;

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        children: [
          _resumenDelDia(),
          const SizedBox(height: 8),
          _filtros(),
          const SizedBox(height: 8),
          if (tareas.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('No hay tareas para mostrar')),
            ),
          ...tareas.map((t) => _tareaDeslizable(t, pantallaAncha)),
        ],
      ),
    );
  }

  Widget _tareaDeslizable(Tarea tarea, bool pantallaAncha) {
    return Dismissible(
      key: ValueKey('tarea_${tarea.id}'),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Icon(Icons.check, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direccion) async {
        if (direccion == DismissDirection.startToEnd) {
          await _alternarCompletada(tarea);
          return false;
        }
        return await confirmar(context, 'Eliminar tarea', '¿Seguro que quieres eliminar "${tarea.titulo}"?');
      },
      onDismissed: (_) => _eliminar(tarea),
      child: TareaTile(
        tarea: tarea,
        seleccionada: pantallaAncha && _seleccionada == tarea.id,
        onTap: () => _abrirTarea(tarea, pantallaAncha),
        onLongPress: () => _accionesRapidas(tarea),
        onCheck: (_) => _alternarCompletada(tarea),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendientes'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar',
            onSelected: (v) => setState(() => _orden = v),
            itemBuilder: (context) => [
              CheckedPopupMenuItem(value: 'fecha', checked: _orden == 'fecha', child: const Text('Por fecha')),
              CheckedPopupMenuItem(
                value: 'prioridad',
                checked: _orden == 'prioridad',
                child: const Text('Por prioridad'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _nuevaTarea,
        tooltip: 'Nueva tarea',
        child: const Icon(Icons.add),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 700) {
                  return Row(
                    children: [
                      Expanded(flex: 5, child: _lista(true)),
                      const VerticalDivider(width: 1),
                      Expanded(
                        flex: 4,
                        child: _seleccionada == null
                            ? const Center(child: Text('Selecciona una tarea para ver su detalle'))
                            : TareaDetalleVista(
                                key: ValueKey(_seleccionada),
                                tareaId: _seleccionada!,
                                onCambio: _cargar,
                                onEliminada: () {
                                  setState(() => _seleccionada = null);
                                  _cargar();
                                },
                              ),
                      ),
                    ],
                  );
                }
                return _lista(false);
              },
            ),
    );
  }
}
