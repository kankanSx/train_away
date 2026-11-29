import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasTrayecto {
  static const _clave = 'ultimo_trayecto';
  late final _preferencias = SharedPreferencesAsync();

  Future<({int origen, int destino})?> leer() async {
    final datos = await _preferencias.getStringList(_clave);
    if (datos == null || datos.length != 2) return null;

    final origen = int.tryParse(datos[0]);
    final destino = int.tryParse(datos[1]);
    if (origen == null || destino == null || origen == destino) return null;
    return (origen: origen, destino: destino);
  }

  Future<void> guardar(int origen, int destino) {
    // Usamos una sola clave para que los dos identificadores se guarden juntos.
    return _preferencias.setStringList(_clave, ['$origen', '$destino']);
  }
}
