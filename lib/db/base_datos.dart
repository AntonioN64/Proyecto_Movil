import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/materia.dart';
import '../models/tarea.dart';
import '../models/usuario.dart';

// Base de datos SQLite
class BaseDatos {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    final carpeta = await getApplicationDocumentsDirectory();
    final ruta = join(carpeta.path, 'tareapp.db');
    _db = await openDatabase(
      ruta,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _crearTablas,
    );
    return _db!;
  }

  static Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellidos TEXT NOT NULL,
        correo TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE materias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        profesor TEXT NOT NULL,
        color INTEGER NOT NULL,
        notas TEXT,
        usuario_id INTEGER NOT NULL,
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE tareas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descripcion TEXT,
        fecha TEXT NOT NULL,
        prioridad INTEGER NOT NULL,
        estado TEXT NOT NULL,
        imagen TEXT,
        recordatorio INTEGER NOT NULL DEFAULT 0,
        materia_id INTEGER NOT NULL,
        FOREIGN KEY (materia_id) REFERENCES materias (id) ON DELETE CASCADE
      )
    ''');
  }

  static Future<int> insertarUsuario(Usuario usuario) async {
    final d = await db;
    final datos = usuario.toMap();
    datos.remove('id');
    return await d.insert('usuarios', datos);
  }

  static Future<Usuario?> buscarPorCorreo(String correo) async {
    final d = await db;
    final res = await d.query('usuarios', where: 'correo = ?', whereArgs: [correo]);
    if (res.isEmpty) return null;
    return Usuario.fromMap(res.first);
  }

  static Future<Usuario?> login(String correo, String passwordHash) async {
    final d = await db;
    final res = await d.query('usuarios', where: 'correo = ? AND password = ?', whereArgs: [correo, passwordHash]);
    if (res.isEmpty) return null;
    return Usuario.fromMap(res.first);
  }

  static Future<Usuario?> obtenerUsuario(int id) async {
    final d = await db;
    final res = await d.query('usuarios', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return Usuario.fromMap(res.first);
  }

  static Future<void> actualizarUsuario(Usuario usuario) async {
    final d = await db;
    await d.update('usuarios', usuario.toMap(), where: 'id = ?', whereArgs: [usuario.id]);
  }

  static Future<List<Materia>> obtenerMaterias(int usuarioId) async {
    final d = await db;
    final res = await d.rawQuery(
      '''
      SELECT m.*,
        (SELECT COUNT(*) FROM tareas t
         WHERE t.materia_id = m.id AND t.estado != 'completada') AS pendientes
      FROM materias m
      WHERE m.usuario_id = ?
      ORDER BY m.nombre
    ''',
      [usuarioId],
    );
    return res.map((m) => Materia.fromMap(m)).toList();
  }

  static Future<Materia?> obtenerMateria(int id) async {
    final d = await db;
    final res = await d.query('materias', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return Materia.fromMap(res.first);
  }

  static Future<int> insertarMateria(Materia materia) async {
    final d = await db;
    final datos = materia.toMap();
    datos.remove('id');
    return await d.insert('materias', datos);
  }

  static Future<void> actualizarMateria(Materia materia) async {
    final d = await db;
    await d.update('materias', materia.toMap(), where: 'id = ?', whereArgs: [materia.id]);
  }

  static Future<void> eliminarMateria(int id) async {
    final d = await db;
    await d.delete('tareas', where: 'materia_id = ?', whereArgs: [id]);
    await d.delete('materias', where: 'id = ?', whereArgs: [id]);
  }

  static const String _consultaTareas = '''
    SELECT t.*, m.nombre AS materia_nombre, m.color AS materia_color
    FROM tareas t
    JOIN materias m ON t.materia_id = m.id
  ''';

  static Future<List<Tarea>> obtenerTareas(int usuarioId) async {
    final d = await db;
    final res = await d.rawQuery('$_consultaTareas WHERE m.usuario_id = ? ORDER BY t.fecha', [usuarioId]);
    return res.map((t) => Tarea.fromMap(t)).toList();
  }

  static Future<List<Tarea>> obtenerTareasDeMateria(int materiaId) async {
    final d = await db;
    final res = await d.rawQuery('$_consultaTareas WHERE t.materia_id = ? ORDER BY t.fecha', [materiaId]);
    return res.map((t) => Tarea.fromMap(t)).toList();
  }

  static Future<Tarea?> obtenerTarea(int id) async {
    final d = await db;
    final res = await d.rawQuery('$_consultaTareas WHERE t.id = ?', [id]);
    if (res.isEmpty) return null;
    return Tarea.fromMap(res.first);
  }

  static Future<int> insertarTarea(Tarea tarea) async {
    final d = await db;
    final datos = tarea.toMap();
    datos.remove('id');
    return await d.insert('tareas', datos);
  }

  static Future<void> actualizarTarea(Tarea tarea) async {
    final d = await db;
    await d.update('tareas', tarea.toMap(), where: 'id = ?', whereArgs: [tarea.id]);
  }

  static Future<void> cambiarEstado(int id, String estado) async {
    final d = await db;
    await d.update('tareas', {'estado': estado}, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> eliminarTarea(int id) async {
    final d = await db;
    await d.delete('tareas', where: 'id = ?', whereArgs: [id]);
  }
}
