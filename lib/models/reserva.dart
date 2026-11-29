// =============================================================================
// reserva.dart  (MODELO)
// -----------------------------------------------------------------------------
// Representa los datos del viaje. ReservaModel se encarga de compartirlos
// entre las pantallas y avisar cuando cambia una elección.
// =============================================================================

import 'dart:convert';

import 'categoria.dart';
import 'estacion.dart';
import 'opcion_viaje.dart';

class Reserva {
  // Aquí NO usamos "final" porque los datos se van rellenando poco a poco.
  // El símbolo "?" significa que el valor puede ser null (vacío) al principio.
  // Es el "null safety" de Dart: el compilador te obliga a comprobarlo.
  final int? id;
  Estacion origen;
  Estacion destino;
  int pasajeros;
  Categoria categoria;
  List<OpcionViaje> opciones;
  DateTime? fecha; // todavía no elegida en la primera pantalla
  String? hora; // todavía no elegida en la primera pantalla

  Reserva({
    this.id,
    required this.origen,
    required this.destino,
    required this.pasajeros,
    required this.categoria,
    required this.opciones,
    this.fecha,
    this.hora,
  });

  Map<String, Object?> toMap() {
    return {
      'origen_id': origen.id,
      'origen': origen.nombre,
      'destino_id': destino.id,
      'destino': destino.nombre,
      'pasajeros': pasajeros,
      'categoria_id': categoria.id,
      'categoria': categoria.nombre,
      // SQLite guarda el texto JSON de la lista de opciones.
      'opciones': jsonEncode([
        for (final opcion in opciones)
          {'id': opcion.id, 'nombre': opcion.nombre},
      ]),
      'fecha': fecha?.toIso8601String(),
      'hora': hora,
    };
  }

  factory Reserva.fromMap(Map<String, Object?> fila) {
    final opciones = jsonDecode(fila['opciones'] as String) as List;
    return Reserva(
      id: fila['id'] as int,
      origen: Estacion(
        id: fila['origen_id'] as int,
        nombre: fila['origen'] as String,
      ),
      destino: Estacion(
        id: fila['destino_id'] as int,
        nombre: fila['destino'] as String,
      ),
      pasajeros: fila['pasajeros'] as int,
      categoria: Categoria(
        id: fila['categoria_id'] as int,
        nombre: fila['categoria'] as String,
      ),
      opciones: [
        for (final opcion in opciones.cast<Map<String, dynamic>>())
          OpcionViaje(
            id: opcion['id'] as int,
            nombre: opcion['nombre'] as String,
          ),
      ],
      fecha: DateTime.parse(fila['fecha'] as String),
      hora: fila['hora'] as String,
    );
  }

  // Devuelve la fecha como texto "23/10/2026".
  // padLeft(2, '0') añade un 0 delante si hace falta: 5 -> "05".
  String fechaComoTexto() {
    if (fecha == null) {
      return '-';
    }
    // El "!" le dice a Dart: "ya he comprobado que no es null, confía en mí".
    String dia = fecha!.day.toString().padLeft(2, '0');
    String mes = fecha!.month.toString().padLeft(2, '0');
    String anio = fecha!.year.toString();
    return '$dia/$mes/$anio'; // el $ mete una variable dentro de un texto
  }
}
