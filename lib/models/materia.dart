class Materia {
  int? id;
  String nombre;
  String profesor;
  int color;
  String notas;
  int usuarioId;

  int pendientes;

  Materia({
    this.id,
    required this.nombre,
    required this.profesor,
    required this.color,
    this.notas = '',
    required this.usuarioId,
    this.pendientes = 0,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'nombre': nombre, 'profesor': profesor, 'color': color, 'notas': notas, 'usuario_id': usuarioId};
  }

  factory Materia.fromMap(Map<String, dynamic> map) {
    return Materia(
      id: map['id'],
      nombre: map['nombre'],
      profesor: map['profesor'],
      color: map['color'],
      notas: map['notas'] ?? '',
      usuarioId: map['usuario_id'],
      pendientes: map['pendientes'] ?? 0,
    );
  }
}
