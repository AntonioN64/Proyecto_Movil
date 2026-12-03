class Usuario {
  int? id;
  String nombre;
  String apellidos;
  String correo;
  String password;

  Usuario({this.id, required this.nombre, required this.apellidos, required this.correo, required this.password});

  String get nombreCompleto => '$nombre $apellidos';

  Map<String, dynamic> toMap() {
    return {'id': id, 'nombre': nombre, 'apellidos': apellidos, 'correo': correo, 'password': password};
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      nombre: map['nombre'],
      apellidos: map['apellidos'],
      correo: map['correo'],
      password: map['password'],
    );
  }
}
