class Tarea {
  int? id;
  String titulo;
  String descripcion;
  DateTime fecha;
  int prioridad; // 1 alta, 2 media, 3 baja
  String estado; // pendiente, en_proceso o completada
  String? imagen;
  int recordatorio; // minutos antes de la entrega
  int materiaId;

  String? materiaNombre;
  int? materiaColor;

  Tarea({
    this.id,
    required this.titulo,
    this.descripcion = '',
    required this.fecha,
    this.prioridad = 2,
    this.estado = 'pendiente',
    this.imagen,
    this.recordatorio = 0,
    required this.materiaId,
    this.materiaNombre,
    this.materiaColor,
  });

  bool get completada => estado == 'completada';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha': fecha.toIso8601String(),
      'prioridad': prioridad,
      'estado': estado,
      'imagen': imagen,
      'recordatorio': recordatorio,
      'materia_id': materiaId,
    };
  }

  factory Tarea.fromMap(Map<String, dynamic> map) {
    return Tarea(
      id: map['id'],
      titulo: map['titulo'],
      descripcion: map['descripcion'] ?? '',
      fecha: DateTime.parse(map['fecha']),
      prioridad: map['prioridad'],
      estado: map['estado'],
      imagen: map['imagen'],
      recordatorio: map['recordatorio'] ?? 0,
      materiaId: map['materia_id'],
      materiaNombre: map['materia_nombre'],
      materiaColor: map['materia_color'],
    );
  }
}
