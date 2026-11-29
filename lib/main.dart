// =============================================================================
// main.dart
// -----------------------------------------------------------------------------
// Punto de entrada de la aplicación Train Away.
// Aquí solo hacemos dos cosas:
//   1. Arrancar la app con runApp().
//   2. Configurar el MaterialApp: colores, idioma y cuál es la primera pantalla.
// =============================================================================

import 'package:flutter/material.dart';
// Este paquete trae los textos de Flutter traducidos (por ejemplo los nombres
// de los meses del calendario). Sin él, el calendario saldría en inglés.
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:provider/provider.dart';

import 'colores.dart';
import 'models/reserva_model.dart';
import 'models/reservas_model.dart';
import 'rutas.dart';
import 'services/preferencias_trayecto.dart';

// main() es la primera función que se ejecuta en cualquier programa Dart.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Leemos las preferencias antes de dibujar los desplegables.
  final ultimoTrayecto = await PreferenciasTrayecto().leer().catchError(
    (Object error) => null,
  );
  // runApp() recibe el widget raíz y lo dibuja en pantalla.
  runApp(TrainAwayApp(ultimoTrayecto: ultimoTrayecto));
}

// El router se crea una vez para conservar su pila al redibujar la app.
class TrainAwayApp extends StatefulWidget {
  const TrainAwayApp({super.key, this.ultimoTrayecto, this.crearReservasModel});

  final ({int origen, int destino})? ultimoTrayecto;
  final ReservasModel Function()? crearReservasModel;

  @override
  State<TrainAwayApp> createState() => _TrainAwayAppState();
}

class _TrainAwayAppState extends State<TrainAwayApp> {
  final _router = crearRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  // build() describe qué hay que dibujar. Flutter lo llama cuando lo necesita.
  @override
  Widget build(BuildContext context) {
    // Colocamos el modelo por encima del navegador para compartirlo.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
              ReservaModel(ultimoTrayecto: widget.ultimoTrayecto),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              widget.crearReservasModel?.call() ?? ReservasModel(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: _router,
        title: 'Train Away',
        debugShowCheckedModeBanner: false, // quita la etiqueta "DEBUG"
        // Tema: colores y estilo común para toda la app.
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: colorPrincipal),
          scaffoldBackgroundColor: Colors.white,
          // Todos los ElevatedButton de la app tendrán este estilo.
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorPrincipal,
              foregroundColor: Colors.white,
              minimumSize: const Size(140, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),

        // Idioma: español de España.
        locale: const Locale('es', 'ES'),
        supportedLocales: const [Locale('es', 'ES')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}
