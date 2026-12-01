import 'package:flutter/foundation.dart';

import '../services/base_datos_reservas.dart';
import '../services/preferencias_trayecto.dart';
import 'reserva.dart';

class ReservasModel extends ChangeNotifier {
  ReservasModel({
    BaseDatosReservas? baseDatos,
    PreferenciasTrayecto? preferencias,
  }) : _baseDatos = baseDatos ?? BaseDatosReservas(),
       _preferencias = preferencias ?? PreferenciasTrayecto();

  final BaseDatosReservas _baseDatos;
  final PreferenciasTrayecto _preferencias;

  bool _guardando = false;
  bool get guardando => _guardando;

  Future<List<Reserva>>? _lista;

  Future<List<Reserva>> listar() => _lista ??= _baseDatos.listar();

  Future<Reserva?> buscarPorId(int id) => _baseDatos.buscarPorId(id);

  // El resultado indica si también se pudo recordar el trayecto.
  Future<bool> guardar(Reserva reserva) async {
    _guardando = true;
    notifyListeners();
    try {
      await _baseDatos.insertar(reserva);
      _lista = null;
      return await _guardarTrayecto(reserva);
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }

  Future<bool> _guardarTrayecto(Reserva reserva) async {
    try {
      await _preferencias.guardar(reserva.origen.id, reserva.destino.id);
      return true;
    } catch (_) {
      // La reserva ya está guardada. Repetir la inserción crearía un duplicado.
      return false;
    }
  }
}
