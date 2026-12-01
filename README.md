# Train Away · Estado, navegación y almacenamiento

**Unidad 3 · Actividad 3 de Desarrollo para Dispositivos Móviles**

Aplicación de reserva de billetes de tren desarrollada con Flutter y Dart
a partir del prototipo diseñado en Penpot.

La Actividad 3 amplía la aplicación desarrollada en la Actividad 2
mediante la incorporación de estado compartido, navegación declarativa
y almacenamiento local persistente.

Las reservas confirmadas se almacenan en SQLite y pueden consultarse
desde la sección Mis reservas. Además, la aplicación recuerda el último
trayecto confirmado para facilitar futuras reservas.

## 1. Requisitos y ejecución

### Entorno de desarrollo

- Flutter 3.47.9.
- Dart 3.13.7.
- Android SDK.
- Visual Studio Code.
- Android Studio para la gestión del SDK y del emulador.
- Git para el control de versiones.

El proyecto requiere Dart `^3.13.7`.

Las comprobaciones de funcionamiento y persistencia se han realizado
en un emulador Pixel 6 con Android 15 (API 35).

### Instalación y ejecución

Clonar el repositorio:

```bash
git clone https://github.com/kankanSx/train_away.git
cd train_away
```

Instalar las dependencias:

```bash
flutter pub get
```

Consultar los dispositivos disponibles:

```bash
flutter devices
```

Ejecutar la aplicación:

```bash
flutter run
```

Seleccionar un emulador o dispositivo Android.

Para ejecutar directamente en un dispositivo concreto:

```bash
flutter run -d <identificador_dispositivo>
```

Se recomienda utilizar Android para comprobar todas las funcionalidades,
ya que la implementación de SQLite mediante `sqflite` utilizada en
este proyecto no está preparada para ejecutarse directamente en Chrome.

## 2. Funcionalidades

### Reserva de billetes

1. Selección de la estación de origen y destino.
2. Selección del número de pasajeros.
3. Selección de la categoría del viaje.
4. Selección de servicios opcionales.
5. Elección de la fecha mediante un calendario.
6. Selección del horario de salida.
7. Revisión de los datos de la reserva.
8. Confirmación mediante un cuadro de diálogo.
9. Almacenamiento local de la reserva confirmada.

### Consulta de reservas

- Listado de las reservas confirmadas.
- Visualización del trayecto, fecha y hora de salida.
- Consulta del detalle completo mediante su identificador.
- Mensaje informativo cuando no existen reservas guardadas.
- Navegación entre el listado y el detalle.

Las reservas confirmadas no pueden modificarse ni eliminarse desde
la aplicación.

### Preferencias del usuario

- Almacenamiento del último trayecto confirmado.
- Preselección de origen y destino al volver a abrir la aplicación.
- Conservación del último trayecto confirmado cuando se rechaza
  una nueva reserva.

### Validaciones

La aplicación muestra avisos cuando:

- El origen y el destino coinciden.
- Se intenta continuar sin seleccionar fecha y hora.
- No se puede guardar una reserva.

## 3. Flujo de navegación

```text
Formulario de reserva
        |
        v
Fecha y hora
        |
        v
Confirmación de reserva
        |
        v
¿Confirmas la reserva?
        |
        +-- No --> Formulario de reserva con los datos conservados
        |
        +-- Sí --> Almacenamiento de la reserva
                          |
                          v
                   Reserva confirmada
                          |
                          +-- Entendido --> Formulario
                          |
                          +-- Consultar mis reservas
                                      |
                                      v
                                 Mis reservas
                                      |
                                      v
                               Detalle de reserva
```

Las pantallas de fecha, confirmación y detalle incorporan flechas
de retroceso para facilitar la navegación.

Durante el proceso de reserva se mantienen los datos introducidos
al regresar a una pantalla anterior.

## 4. Navegación declarativa

La navegación se implementa mediante `go_router` y
`MaterialApp.router`.

Se utiliza `ShellRoute` para mantener una barra de navegación inferior
compartida entre las pantallas de la aplicación.

Las dos secciones principales son:

- Reservar.
- Mis reservas.

La pestaña activa se determina a partir de la ruta actual.

### Mapa de rutas

| Ruta                     | Pantalla                     |
| ------------------------ | ---------------------------- |
| `/reservar`              | Formulario inicial           |
| `/reservar/fecha`        | Fecha y hora                 |
| `/reservar/confirmacion` | Resumen y confirmación       |
| `/reserva-confirmada`    | Resultado de la confirmación |
| `/mis-reservas`          | Listado de reservas          |
| `/mis-reservas/:id`      | Detalle de una reserva       |

### Decisiones de navegación

Se utiliza `context.push()` para avanzar desde el formulario
hasta la fecha, desde la fecha hasta el resumen y desde el
listado hasta el detalle de una reserva.

Esto permite conservar la pila de navegación y recuperar
la pantalla anterior mediante el botón Atrás.

Se utiliza `context.pop()` para regresar a la pantalla anterior
mediante las flechas de retroceso.

Cuando no existe una pantalla anterior en la pila, las flechas
utilizan una ruta alternativa mediante `context.go()`.

Se utiliza `context.go()` para cambiar de sección, rechazar
la confirmación o acceder a la pantalla de reserva confirmada.

El resumen conserva la URL literal indicada en el enunciado,
`/reservar/confirmacion`, aunque se accede desde la pantalla
de fecha mediante `push()`.

De esta forma se mantiene la URL solicitada y se conserva
un comportamiento coherente del botón Atrás.

## 5. Gestión del estado

### Estado compartido

La reserva en curso se gestiona mediante `ReservaModel`,
que extiende `ChangeNotifier`.

Este modelo permite compartir los siguientes datos entre
las pantallas:

- Origen.
- Destino.
- Número de pasajeros.
- Categoría.
- Opciones de viaje.
- Fecha.
- Hora.

Las modificaciones del modelo se notifican mediante
`notifyListeners()`.

Se utiliza Provider para acceder al estado compartido:

- `context.watch()` para observar cambios y actualizar
  la interfaz.
- `context.read()` para acceder al modelo desde las acciones
  del usuario.

Esta solución evita transmitir los datos de la reserva
mediante los constructores de las pantallas.

### Estado local

El estado local se reserva para elementos propios de una
pantalla que no necesitan compartirse con el resto de
la aplicación.

### Gestión de reservas almacenadas

`ReservasModel` conecta la interfaz con los servicios
de almacenamiento.

Centraliza las operaciones de guardado y consulta de
las reservas confirmadas.

También permite identificar cuándo se está guardando una
reserva, deshabilitando el botón de confirmación y la flecha
de retroceso del resumen durante esa operación.

## 6. Almacenamiento local

La aplicación utiliza dos mecanismos de almacenamiento
complementarios.

| Tecnología             | Finalidad                              |
| ---------------------- | -------------------------------------- |
| SQLite (`sqflite`)     | Almacenar reservas confirmadas         |
| SharedPreferencesAsync | Recordar el último trayecto confirmado |

### SQLite

SQLite almacena los datos completos de las reservas confirmadas.

La clase `BaseDatosReservas` encapsula las operaciones de
acceso a la base de datos, separándolas de la interfaz.

Las principales operaciones son:

- Insertar una reserva.
- Listar las reservas almacenadas.
- Buscar una reserva mediante su identificador.

El modelo `Reserva` utiliza los métodos `toMap()` y `fromMap()`
para convertir los objetos en estructuras compatibles con
el almacenamiento y recuperar posteriormente sus datos.

El detalle de reserva obtiene el identificador desde la ruta
y consulta la información almacenada.

### SharedPreferencesAsync

La clase `PreferenciasTrayecto` almacena únicamente los
identificadores de origen y destino del último trayecto
confirmado.

Estos valores permiten preseleccionar las estaciones al
volver a iniciar la aplicación.

No se almacenan como preferencias las fechas, los horarios
ni los demás datos de la reserva.

Una reserva rechazada no modifica el último trayecto
confirmado.

### Justificación de las tecnologías

SQLite resulta adecuado para almacenar múltiples reservas
estructuradas y recuperarlas de forma individual.

SharedPreferencesAsync resulta adecuado para guardar
preferencias sencillas mediante pares clave-valor.

La separación evita utilizar una base de datos relacional
para preferencias simples o almacenar registros completos
de reservas mediante un mecanismo de preferencias.

## 7. Arquitectura del proyecto

```text
train_away/
├── android/
├── assets/
│   └── fonts/
│       └── Corinthia-Bold.ttf
├── lib/
│   ├── main.dart
│   ├── colores.dart
│   ├── rutas.dart
│   ├── models/
│   │   ├── categoria.dart
│   │   ├── estacion.dart
│   │   ├── opcion_viaje.dart
│   │   ├── reserva.dart
│   │   ├── reserva_model.dart
│   │   └── reservas_model.dart
│   ├── screens/
│   │   ├── pantalla_formulario.dart
│   │   ├── pantalla_fecha.dart
│   │   ├── pantalla_resumen.dart
│   │   ├── pantalla_confirmada.dart
│   │   └── pantalla_mis_reservas.dart
│   ├── services/
│   │   ├── base_datos_reservas.dart
│   │   ├── preferencias_trayecto.dart
│   │   └── servicio_datos_mock.dart
│   └── widgets/
│       ├── boton_inferior.dart
│       ├── cabecera_train_away.dart
│       ├── etiqueta.dart
│       └── menu_lateral.dart
├── test/
│   └── widget_test.dart
├── pubspec.yaml
└── README.md
```

El árbol representa los principales archivos relacionados
con las funcionalidades desarrolladas en la actividad.

### Responsabilidades

| Componente     | Responsabilidad                             |
| -------------- | ------------------------------------------- |
| `main.dart`    | Inicio, tema, idioma e inyección de modelos |
| `rutas.dart`   | Configuración de la navegación              |
| `colores.dart` | Paleta de colores de la aplicación          |
| `models/`      | Modelos de datos y gestión del estado       |
| `screens/`     | Presentación e interacción con el usuario   |
| `services/`    | Datos simulados y almacenamiento local      |
| `widgets/`     | Componentes visuales reutilizables          |
| `test/`        | Pruebas automatizadas                       |
| `assets/`      | Recursos gráficos y tipográficos            |

La aplicación mantiene una separación de responsabilidades
entre la presentación, los modelos y los servicios.

El servicio de datos simulados proporciona las estaciones,
categorías, opciones de viaje y horarios disponibles.

## 8. Diseño y usabilidad

La interfaz toma como referencia el prototipo original
desarrollado en Penpot.

El logotipo utiliza la tipografía Corinthia Bold,
incorporada como recurso del proyecto.

Se mantiene la identidad visual de Train Away mediante
la reutilización de colores, tipografía, cabecera,
menú lateral y componentes comunes.

### Mejoras incorporadas

- Sustitución del botón Reservar por Continuar en la
  pantalla de fecha y hora.
- Incorporación de flechas de retroceso.
- Presentación del listado de reservas mediante tarjetas.
- Utilización de iconos para identificar el trayecto,
  la fecha y la hora.
- Rediseño de la pantalla de detalle de reserva.
- Incorporación de un mensaje explicativo en el listado vacío.
- Optimización de los márgenes y espacios verticales.
- Conservación del desplazamiento vertical para adaptarse
  a diferentes tamaños de pantalla.

Estas mejoras favorecen la comprensión del flujo de reserva,
la legibilidad y la coherencia visual de la aplicación.

## 9. Pruebas automatizadas

Las pruebas están centralizadas en:

```text
test/widget_test.dart
```

Para ejecutarlas:

```bash
flutter test
```

Se han implementado ocho pruebas automatizadas.

| Nº  | Prueba                                                            | Resultado |
| --- | ----------------------------------------------------------------- | --------- |
| 1   | Navegación entre formulario y fecha, y validación de fecha y hora | Superada  |
| 2   | Validación de origen y destino iguales                            | Superada  |
| 3   | Cancelación, confirmación y consulta de una reserva               | Superada  |
| 4   | Cambio entre Reservar y Mis reservas                              | Superada  |
| 5   | Flechas de retroceso y conservación de datos                      | Superada  |
| 6   | Reserva rechazada y listado vacío                                 | Superada  |
| 7   | Conservación del último trayecto confirmado                       | Superada  |
| 8   | Recuperación de una reserva mediante su identificador             | Superada  |

Las pruebas utilizan servicios simulados de almacenamiento,
permitiendo verificar el comportamiento de la aplicación
sin depender de una base de datos física.

Se han incorporado funciones auxiliares para reutilizar
las operaciones de navegación, selección de datos y
confirmación de reservas.

### Análisis estático

```bash
flutter analyze
```

### Resultados

```text
flutter pub get: dependencias resueltas.
flutter analyze: No issues found!
flutter test: +8: All tests passed!
```

## 10. Pruebas funcionales en Android

Además de las pruebas automatizadas, se han realizado
comprobaciones funcionales utilizando un emulador Android.

| Comprobación                                                        | Resultado |
| ------------------------------------------------------------------- | --------- |
| Selección de estaciones, pasajeros y servicios                      | Correcto  |
| Selección de fecha y hora                                           | Correcto  |
| Conservación de los datos al rechazar la confirmación               | Correcto  |
| Confirmación y almacenamiento de reservas                           | Correcto  |
| Visualización del listado de reservas                               | Correcto  |
| Consulta del detalle de una reserva                                 | Correcto  |
| Persistencia de reservas tras cerrar y volver a abrir la aplicación | Correcto  |
| Recuperación del último trayecto confirmado                         | Correcto  |
| Conservación del trayecto confirmado tras rechazar otra reserva     | Correcto  |
| Visualización del mensaje cuando no existen reservas                | Correcto  |

Las comprobaciones de persistencia se han realizado
cerrando y volviendo a abrir la aplicación.

Estas pruebas complementan las pruebas automatizadas,
ya que permiten comprobar el funcionamiento real de
SQLite y SharedPreferencesAsync en Android.

## 11. Alcance y limitaciones

Train Away es una aplicación desarrollada con fines
académicos.

Las estaciones, horarios, categorías y servicios
disponibles proceden de datos simulados.

La aplicación no se conecta a sistemas reales de
reserva ferroviaria ni realiza pagos.

Las reservas se almacenan localmente en el dispositivo.

La ejecución y la persistencia se han validado en Android.

## 12. Orden recomendado para leer el código

1. `lib/models/reserva.dart`: estructura de una reserva.
2. `lib/models/reserva_model.dart`: estado compartido.
3. `lib/models/reservas_model.dart`: gestión de reservas.
4. `lib/services/servicio_datos_mock.dart`: datos simulados.
5. `lib/services/base_datos_reservas.dart`: persistencia SQLite.
6. `lib/services/preferencias_trayecto.dart`: preferencias.
7. `lib/main.dart`: configuración general.
8. `lib/rutas.dart`: navegación declarativa.
9. `lib/screens/pantalla_formulario.dart`: formulario inicial.
10. `lib/screens/pantalla_fecha.dart`: fecha y hora.
11. `lib/screens/pantalla_resumen.dart`: confirmación.
12. `lib/screens/pantalla_confirmada.dart`: resultado.
13. `lib/screens/pantalla_mis_reservas.dart`: listado y detalle.
14. `test/widget_test.dart`: pruebas automatizadas.

## 13. Repositorio

https://github.com/kankanSx/train_away

Proyecto desarrollado como parte de la asignatura
Desarrollo para Dispositivos Móviles.
Grupo 1
