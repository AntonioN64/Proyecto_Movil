import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../db/base_datos.dart';
import '../models/tarea.dart';
import '../services/sesion.dart';
import '../utils.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  List<Tarea> _tareas = [];
  DateTime _diaEnfocado = DateTime.now();
  DateTime _diaSeleccionado = DateTime.now();

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final tareas = await BaseDatos.obtenerTareas(Sesion.usuarioId!);
    if (!mounted) return;
    setState(() => _tareas = tareas);
  }

  List<Tarea> _tareasDelDia(DateTime dia) {
    return _tareas.where((t) => mismoDia(t.fecha, dia)).toList();
  }

  Future<void> _abrirTarea(Tarea tarea) async {
    await Navigator.pushNamed(context, '/tarea', arguments: tarea.id);
    _cargar();
  }

  Widget _calendario() {
    final colores = Theme.of(context).colorScheme;
    return TableCalendar<Tarea>(
      locale: 'es',
      firstDay: DateTime(2020, 1, 1),
      lastDay: DateTime(2035, 12, 31),
      focusedDay: _diaEnfocado,
      startingDayOfWeek: StartingDayOfWeek.monday,
      availableCalendarFormats: const {CalendarFormat.month: 'Mes'},
      headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
      selectedDayPredicate: (dia) => mismoDia(dia, _diaSeleccionado),
      eventLoader: _tareasDelDia,
      calendarStyle: CalendarStyle(
        markerDecoration: BoxDecoration(color: colores.primary, shape: BoxShape.circle),
        selectedDecoration: BoxDecoration(color: colores.primary, shape: BoxShape.circle),
        todayDecoration: BoxDecoration(color: colores.primary.withValues(alpha: 0.3), shape: BoxShape.circle),
      ),
      onDaySelected: (seleccionado, enfocado) {
        setState(() {
          _diaSeleccionado = seleccionado;
          _diaEnfocado = enfocado;
        });
      },
      onPageChanged: (enfocado) => _diaEnfocado = enfocado,
    );
  }

  Widget _listaDelDia() {
    final tareas = _tareasDelDia(_diaSeleccionado);
    final titulo = DateFormat("EEEE d 'de' MMMM", 'es').format(_diaSeleccionado);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          titulo[0].toUpperCase() + titulo.substring(1),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (tareas.isEmpty) const Text('No hay entregas este día'),
        ...tareas.map(
          (t) => Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Container(width: 6, color: Color(t.materiaColor ?? 0xFF3F51B5)),
              minLeadingWidth: 6,
              title: Text(t.titulo, style: TextStyle(decoration: t.completada ? TextDecoration.lineThrough : null)),
              subtitle: Text('${formatoHora(t.fecha)} · ${t.materiaNombre ?? ''}'),
              trailing: t.completada ? const Icon(Icons.check_circle, color: Colors.green) : null,
              onTap: () => _abrirTarea(t),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendario')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth > constraints.maxHeight || constraints.maxWidth >= 700;
          if (horizontal) {
            return Row(
              children: [
                Expanded(child: SingleChildScrollView(child: _calendario())),
                const VerticalDivider(width: 1),
                Expanded(child: _listaDelDia()),
              ],
            );
          }
          return Column(
            children: [
              _calendario(),
              const Divider(height: 1),
              Expanded(child: _listaDelDia()),
            ],
          );
        },
      ),
    );
  }
}
