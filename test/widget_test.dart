// =============================================================================
// widget_test.dart
// -----------------------------------------------------------------------------
// Train Away - Pruebas automatizadas
//
// Comprueba la navegación, las validaciones, el estado compartido,
// la confirmación de reservas y el acceso al almacenamiento.
//
// Se utilizan servicios simulados para aislar las pruebas de la
// base de datos SQLite y SharedPreferences.
//
// Ejecución: flutter test
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:train_away/main.dart';
import 'package:train_away/models/reserva.dart';
import 'package:train_away/models/reservas_model.dart';
import 'package:train_away/services/base_datos_reservas.dart';
import 'package:train_away/services/preferencias_trayecto.dart';

void main() {
  final reservar = find.widgetWithText(ElevatedButton, 'Reservar');
  final continuar = find.widgetWithText(ElevatedButton, 'Continuar');

  // ===========================================================================
  // PRUEBA 1: Navegación y validación de fecha y hora.
  // ===========================================================================

  testWidgets('Se puede navegar del formulario a la fecha y volver', (
    tester,
  ) async {
    await tester.pumpWidget(
      TrainAwayApp(crearReservasModel: crearModeloDePrueba),
    );

    await tester.pumpAndSettle();

    // Comprobamos la pantalla inicial.
    expect(find.text('Origen'), findsOneWidget);
    expect(reservar, findsOneWidget);

    await tester.tap(reservar);
    await tester.pumpAndSettle();

    // Comprobamos la pantalla de fecha.
    expect(find.text('Fecha del viaje'), findsOneWidget);

    // No se puede continuar sin seleccionar fecha y hora.
    await tester.tap(continuar);
    await tester.pump();

    expect(find.text('Elige la fecha y la hora de salida'), findsOneWidget);

    // Comprobamos el botón Atrás del sistema.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Origen'), findsOneWidget);
    expect(reservar, findsOneWidget);
  });

  // ===========================================================================
  // PRUEBA 2: Validación del origen y el destino.
  // ===========================================================================

  testWidgets('No deja reservar con origen y destino iguales', (tester) async {
    await tester.pumpWidget(
      TrainAwayApp(crearReservasModel: crearModeloDePrueba),
    );

    // Seleccionamos como destino la misma estación que el origen.
    await tester.tap(find.text('Estación Sur de Barcelona'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Estación Norte de Madrid').last);
    await tester.pumpAndSettle();

    await tester.tap(reservar);
    await tester.pump();

    expect(
      find.text('El origen y el destino no pueden ser iguales'),
      findsOneWidget,
    );

    // La aplicación permanece en el formulario.
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
  });

  // ===========================================================================
  // PRUEBA 3: Cancelación, confirmación y consulta de una reserva.
  // ===========================================================================

  testWidgets('Cancelar y confirmar una reserva', (tester) async {
    await tester.pumpWidget(
      TrainAwayApp(crearReservasModel: crearModeloDePrueba),
    );

    await tester.tap(find.text('Con equipaje'));
    await tester.pump();

    await abrirResumen(tester);

    // Regresamos mediante el botón Atrás del sistema.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Fecha del viaje'), findsOneWidget);

    await tester.tap(continuar);
    await tester.pumpAndSettle();

    // Rechazamos inicialmente la confirmación.
    await rechazarReserva(tester);

    // El equipaje seleccionado debe conservarse.
    final equipaje = find.widgetWithText(CheckboxListTile, 'Con equipaje');

    expect(tester.widget<CheckboxListTile>(equipaje).value, isTrue);

    await tester.tap(reservar);
    await tester.pumpAndSettle();

    // También se conserva la hora seleccionada.
    expect(find.text('10:30'), findsOneWidget);

    await tester.tap(continuar);
    await tester.pumpAndSettle();

    // Confirmamos la reserva.
    await confirmarReserva(tester);

    // Consultamos las reservas guardadas.
    await consultarMisReservas(tester);

    await tester.tap(find.textContaining('Estación Norte de Madrid →'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de reserva'), findsOneWidget);

    // Desplazamos el detalle hasta las opciones de viaje.
    await tester.scrollUntilVisible(
      find.text('Con equipaje'),
      150.0,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );

    await tester.pumpAndSettle();

    // Comprobamos que se conserva la opción seleccionada.
    expect(find.text('Con equipaje'), findsOneWidget);
  });

  // ===========================================================================
  // PRUEBA 4: Navegación entre las secciones principales.
  // ===========================================================================

  testWidgets('Cambiar entre Reservar y Mis reservas', (tester) async {
    await tester.pumpWidget(
      TrainAwayApp(
        ultimoTrayecto: (origen: 2, destino: 3),
        crearReservasModel: crearModeloDePrueba,
      ),
    );

    await tester.pumpAndSettle();

    // Se muestra el trayecto proporcionado al iniciar la app.
    expect(find.text('Estación Central de Valencia'), findsOneWidget);

    final barra = find.byType(NavigationBar);

    expect(tester.widget<NavigationBar>(barra).selectedIndex, 0);

    await pulsarPestana(tester, 'Mis reservas');

    expect(tester.widget<NavigationBar>(barra).selectedIndex, 1);

    expect(find.textContaining('reservas guardadas'), findsOneWidget);

    await pulsarPestana(tester, 'Reservar');

    expect(tester.widget<NavigationBar>(barra).selectedIndex, 0);

    expect(find.text('Origen'), findsOneWidget);
  });

  // ===========================================================================
  // PRUEBA 5: Flechas de retroceso y conservación de datos.
  // ===========================================================================

  testWidgets('Las flechas permiten volver conservando los datos', (
    tester,
  ) async {
    await tester.pumpWidget(
      TrainAwayApp(crearReservasModel: crearModeloDePrueba),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Con equipaje'));
    await tester.pumpAndSettle();

    await abrirResumen(tester);

    expect(find.text('Confirmación de reserva'), findsOneWidget);

    // Regresamos desde el resumen a fecha y hora.
    final flechaResumen = find.byTooltip('Volver a fecha y hora');

    await tester.ensureVisible(flechaResumen);
    await tester.tap(flechaResumen);
    await tester.pumpAndSettle();

    expect(find.text('Fecha de reserva'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);

    // Regresamos desde fecha al formulario.
    final flechaFecha = find.byTooltip('Volver al formulario');

    await tester.ensureVisible(flechaFecha);
    await tester.tap(flechaFecha);
    await tester.pumpAndSettle();

    expect(find.text('Origen'), findsOneWidget);

    // Comprobamos que el estado compartido conserva los datos.
    expect(find.text('Estación Norte de Madrid'), findsOneWidget);

    expect(find.text('Estación Sur de Barcelona'), findsOneWidget);

    final equipaje = find.widgetWithText(CheckboxListTile, 'Con equipaje');

    expect(tester.widget<CheckboxListTile>(equipaje).value, isTrue);

    // Volvemos a avanzar y verificamos que se mantiene la hora.
    await tester.tap(reservar);
    await tester.pumpAndSettle();

    expect(find.text('10:30'), findsOneWidget);
  });

  // ===========================================================================
  // PRUEBA 6: Una reserva rechazada no debe almacenarse.
  // ===========================================================================

  testWidgets('Una reserva rechazada no se guarda', (tester) async {
    final datos = ReservasEnMemoria();
    final preferencias = PreferenciasDePrueba();

    await tester.pumpWidget(
      TrainAwayApp(
        crearReservasModel: () =>
            ReservasModel(baseDatos: datos, preferencias: preferencias),
      ),
    );

    await tester.pumpAndSettle();

    await abrirResumen(tester);
    await rechazarReserva(tester);

    // No se ha registrado ninguna reserva.
    expect(datos.filas, isEmpty);

    // Tampoco se ha guardado ningún trayecto.
    expect(preferencias.trayectos, isEmpty);

    // Verificamos el listado vacío.
    await pulsarPestana(tester, 'Mis reservas');

    expect(find.textContaining('reservas guardadas'), findsOneWidget);
  });

  // ===========================================================================
  // PRUEBA 7: Conservación del último trayecto confirmado.
  // ===========================================================================

  testWidgets('Un trayecto rechazado no sustituye al confirmado', (
    tester,
  ) async {
    final datos = ReservasEnMemoria();
    final preferencias = PreferenciasDePrueba();

    await tester.pumpWidget(
      TrainAwayApp(
        crearReservasModel: () =>
            ReservasModel(baseDatos: datos, preferencias: preferencias),
      ),
    );

    await tester.pumpAndSettle();

    // Confirmamos la primera reserva.
    await abrirResumen(tester);
    await confirmarReserva(tester);

    expect(datos.filas, hasLength(1));
    expect(preferencias.trayectos, hasLength(1));

    final primeraReserva = Reserva.fromMap(datos.filas.first);
    final trayectoConfirmado = preferencias.trayectos.single;

    // Comenzamos otra reserva.
    await consultarMisReservas(tester);
    await pulsarPestana(tester, 'Reservar');

    // Seleccionamos un destino diferente.
    await cambiarDestino(
      tester,
      primeraReserva.destino.nombre,
      'Estación Central de Valencia',
    );

    await abrirResumen(tester);

    // Verificamos que el nuevo destino es Valencia.
    expect(find.text('Estación Central de Valencia'), findsOneWidget);

    // Rechazamos la nueva reserva.
    await rechazarReserva(tester);

    // Solo debe existir la primera reserva confirmada.
    expect(datos.filas, hasLength(1));

    // Las preferencias deben conservar el trayecto confirmado.
    expect(preferencias.trayectos, [trayectoConfirmado]);
  });

  // ===========================================================================
  // PRUEBA 8: Recuperación del detalle mediante el identificador.
  // ===========================================================================

  testWidgets('El detalle recupera la reserva correcta mediante su ID', (
    tester,
  ) async {
    final datos = ReservasEnMemoria();
    final preferencias = PreferenciasDePrueba();

    await tester.pumpWidget(
      TrainAwayApp(
        crearReservasModel: () =>
            ReservasModel(baseDatos: datos, preferencias: preferencias),
      ),
    );

    await tester.pumpAndSettle();

    // Creamos la primera reserva.
    await abrirResumen(tester);
    await confirmarReserva(tester);

    final primeraReserva = Reserva.fromMap(datos.filas.first);

    // Creamos una segunda reserva con un destino diferente.
    await consultarMisReservas(tester);
    await pulsarPestana(tester, 'Reservar');

    await cambiarDestino(
      tester,
      primeraReserva.destino.nombre,
      'Estación Central de Valencia',
    );

    await abrirResumen(tester);
    await confirmarReserva(tester);

    expect(datos.filas, hasLength(2));

    final segundaReserva = Reserva.fromMap(datos.filas.last);

    // Consultamos las dos reservas.
    await consultarMisReservas(tester);

    final primerTrayecto = find.text(
      '${primeraReserva.origen.nombre} → '
      '${primeraReserva.destino.nombre}',
    );

    final segundoTrayecto = find.text(
      '${segundaReserva.origen.nombre} → '
      '${segundaReserva.destino.nombre}',
    );

    expect(primerTrayecto, findsOneWidget);
    expect(segundoTrayecto, findsOneWidget);

    // Accedemos al detalle de la segunda reserva.
    await tester.ensureVisible(segundoTrayecto);
    await tester.tap(segundoTrayecto);
    await tester.pumpAndSettle();

    // Comprobamos que se ha consultado el identificador correcto.
    expect(datos.idsConsultados, isNotEmpty);
    expect(datos.idsConsultados.last, 2);

    expect(find.text('Detalle de reserva'), findsOneWidget);

    expect(find.text(segundaReserva.destino.nombre), findsOneWidget);

    expect(find.text(primeraReserva.destino.nombre), findsNothing);

    // Comprobamos la flecha de regreso al listado.
    await tester.tap(find.byTooltip('Volver a mis reservas'));
    await tester.pumpAndSettle();

    expect(segundoTrayecto, findsOneWidget);
  });
}

// =============================================================================
// FUNCIONES AUXILIARES
// =============================================================================

// Selecciona la fecha y la hora, y avanza hasta el resumen.
Future<void> abrirResumen(WidgetTester tester) async {
  final reservar = find.widgetWithText(ElevatedButton, 'Reservar');
  final continuar = find.widgetWithText(ElevatedButton, 'Continuar');

  await tester.tap(reservar);
  await tester.pumpAndSettle();

  final hoy = DateTime.now().day.toString();

  final dia = find.descendant(
    of: find.byType(CalendarDatePicker),
    matching: find.text(hoy),
  );

  await tester.ensureVisible(dia);
  await tester.tap(dia);
  await tester.pumpAndSettle();

  final horario = find.byType(DropdownButtonFormField<String>);

  await tester.ensureVisible(horario);
  await tester.tap(horario);
  await tester.pumpAndSettle();

  await tester.tap(find.text('10:30').last);
  await tester.pumpAndSettle();

  await tester.tap(continuar);
  await tester.pumpAndSettle();
}

// Confirma la reserva y comprueba el mensaje final.
Future<void> confirmarReserva(WidgetTester tester) async {
  await tester.tap(find.text('Confirmar'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Sí'));
  await tester.pumpAndSettle();

  expect(find.text('¡Reserva confirmada!'), findsOneWidget);
}

// Rechaza la confirmación de una reserva.
Future<void> rechazarReserva(WidgetTester tester) async {
  await tester.tap(find.text('Confirmar'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('No'));
  await tester.pumpAndSettle();

  expect(find.text('Origen'), findsOneWidget);
}

// Accede al listado desde la pantalla de reserva confirmada.
Future<void> consultarMisReservas(WidgetTester tester) async {
  final consultar = find.text('Consultar mis reservas');

  await tester.ensureVisible(consultar);
  await tester.tap(consultar);
  await tester.pumpAndSettle();
}

// Selecciona una pestaña de la barra de navegación inferior.
Future<void> pulsarPestana(WidgetTester tester, String nombre) async {
  final pestana = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(nombre),
  );

  await tester.tap(pestana);
  await tester.pumpAndSettle();
}

// Cambia la estación de destino del formulario.
Future<void> cambiarDestino(
  WidgetTester tester,
  String destinoActual,
  String nuevoDestino,
) async {
  final desplegable = find.text(destinoActual);

  await tester.ensureVisible(desplegable);
  await tester.tap(desplegable);
  await tester.pumpAndSettle();

  await tester.tap(find.text(nuevoDestino).last);
  await tester.pumpAndSettle();
}

// =============================================================================
// CREACIÓN DEL MODELO DE PRUEBA
// =============================================================================

ReservasModel crearModeloDePrueba() => ReservasModel(
  baseDatos: ReservasEnMemoria(),
  preferencias: PreferenciasDePrueba(),
);

// =============================================================================
// SERVICIOS SIMULADOS
// =============================================================================

// Simula una base de datos de reservas en memoria.
// Permite comprobar las operaciones sin acceder a SQLite.
class ReservasEnMemoria extends BaseDatosReservas {
  final filas = <Map<String, Object?>>[];
  final idsConsultados = <int>[];

  @override
  Future<void> insertar(Reserva reserva) async {
    filas.add({...reserva.toMap(), 'id': filas.length + 1});
  }

  @override
  Future<List<Reserva>> listar() async {
    return filas.map(Reserva.fromMap).toList();
  }

  @override
  Future<Reserva?> buscarPorId(int id) async {
    idsConsultados.add(id);

    for (final fila in filas) {
      if (fila['id'] == id) {
        return Reserva.fromMap(fila);
      }
    }

    return null;
  }
}

// Simula el almacenamiento de preferencias.
// Registra los trayectos guardados para poder verificarlos.
class PreferenciasDePrueba extends PreferenciasTrayecto {
  final trayectos = <(int, int)>[];

  @override
  Future<void> guardar(int origen, int destino) async {
    trayectos.add((origen, destino));
  }
}
