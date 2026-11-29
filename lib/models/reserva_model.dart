import 'package:flutter/foundation.dart';

import '../services/servicio_datos_mock.dart';
import 'categoria.dart';
import 'estacion.dart';
import 'opcion_viaje.dart';
import 'reserva.dart';

/// Reúne las elecciones del usuario durante el proceso de reserva.
class ReservaModel extends ChangeNotifier {
  ReservaModel({({int origen, int destino})? ultimoTrayecto})
    : _ultimoTrayecto = ultimoTrayecto,
      _reserva = _reservaInicial(ultimoTrayecto);

  ({int origen, int destino})? _ultimoTrayecto;
  Reserva _reserva;
  Reserva? _reservaConfirmada;

  Reserva? get reservaConfirmada => _reservaConfirmada;

  static Reserva _reservaInicial(({int origen, int destino})? trayecto) {
    final servicio = ServicioDatosMock();
    final estaciones = servicio.obtenerEstaciones();
    final origen = estaciones.indexWhere(
      (estacion) => estacion.id == trayecto?.origen,
    );
    final destino = estaciones.indexWhere(
      (estacion) => estacion.id == trayecto?.destino,
    );
    final trayectoDisponible = origen >= 0 && destino >= 0 && origen != destino;
    return Reserva(
      origen: estaciones[trayectoDisponible ? origen : 0],
      destino: estaciones[trayectoDisponible ? destino : 1],
      pasajeros: 1,
      categoria: servicio.obtenerCategorias()[0],
      opciones: [],
    );
  }

  // Las pantallas reciben una copia. Para cambiar la reserva compartida
  // usan los métodos del modelo, que avisan con notifyListeners().
  Reserva get reserva => Reserva(
    origen: _reserva.origen,
    destino: _reserva.destino,
    pasajeros: _reserva.pasajeros,
    categoria: _reserva.categoria,
    opciones: List.unmodifiable(_reserva.opciones),
    fecha: _reserva.fecha,
    hora: _reserva.hora,
  );

  void cambiarOrigen(Estacion origen) {
    _reserva.origen = origen;
    notifyListeners();
  }

  void cambiarDestino(Estacion destino) {
    _reserva.destino = destino;
    notifyListeners();
  }

  void cambiarPasajeros(int pasajeros) {
    _reserva.pasajeros = pasajeros;
    notifyListeners();
  }

  void cambiarCategoria(Categoria categoria) {
    _reserva.categoria = categoria;
    notifyListeners();
  }

  void cambiarFecha(DateTime fecha) {
    _reserva.fecha = fecha;
    notifyListeners();
  }

  void cambiarHora(String? hora) {
    _reserva.hora = hora;
    notifyListeners();
  }

  void cambiarOpcion(OpcionViaje opcion, bool marcada) {
    if (marcada) {
      if (!_reserva.opciones.contains(opcion)) {
        _reserva.opciones.add(opcion);
      }
    } else {
      _reserva.opciones.remove(opcion);
    }
    notifyListeners();
  }

  void marcarConfirmada(Reserva reserva) {
    _reservaConfirmada = reserva;
    _ultimoTrayecto = (origen: reserva.origen.id, destino: reserva.destino.id);
  }

  // Volver atrás conserva las elecciones. Empezar otra reserva las reinicia.
  void iniciarNuevaReserva() {
    _reservaConfirmada = null;
    _reserva = _reservaInicial(_ultimoTrayecto);
    notifyListeners();
  }
}
