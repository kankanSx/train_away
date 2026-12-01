import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/reserva.dart';

class BaseDatosReservas {
  Future<Database>? _apertura;

  Future<Database> _obtenerBaseDeDatos() async {
    // Si dos pantallas piden datos a la vez, esperan la misma apertura.
    try {
      return await (_apertura ??= _abrir());
    } catch (_) {
      _apertura = null;
      rethrow;
    }
  }

  Future<Database> _abrir() async {
    final carpeta = await getDatabasesPath();
    return openDatabase(
      join(carpeta, 'train_away.db'),
      version: 1,
      onCreate: (bd, version) => bd.execute('''
        CREATE TABLE reservas (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          origen_id INTEGER NOT NULL,
          origen TEXT NOT NULL,
          destino_id INTEGER NOT NULL,
          destino TEXT NOT NULL,
          pasajeros INTEGER NOT NULL,
          categoria_id INTEGER NOT NULL,
          categoria TEXT NOT NULL,
          opciones TEXT NOT NULL,
          fecha TEXT NOT NULL,
          hora TEXT NOT NULL
        )
      '''),
    );
  }

  Future<void> insertar(Reserva reserva) async {
    final bd = await _obtenerBaseDeDatos();
    await bd.insert('reservas', reserva.toMap());
  }

  Future<List<Reserva>> listar() async {
    final bd = await _obtenerBaseDeDatos();
    final filas = await bd.query('reservas', orderBy: 'id DESC');
    return filas.map(Reserva.fromMap).toList();
  }

  Future<Reserva?> buscarPorId(int id) async {
    final bd = await _obtenerBaseDeDatos();
    final filas = await bd.query('reservas', where: 'id = ?', whereArgs: [id]);
    return filas.isEmpty ? null : Reserva.fromMap(filas.first);
  }
}
