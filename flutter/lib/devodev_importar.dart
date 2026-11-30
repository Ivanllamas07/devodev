// DevoDev: traer de RustDesk el historial de conexiones y los favoritos.
//
// RustDesk y DevoDev guardan su configuración en carpetas distintas del mismo
// usuario (se llaman como el programa). Aquí se copian, sin tocar nada de
// RustDesk:
// - las fichas de cada equipo (carpeta «peers»): nombre puesto, contraseña
//   guardada y ajustes de la conexión. La contraseña va cifrada con la huella
//   de este ordenador, así que sirve porque se copia en el mismo ordenador.
// - los favoritos (lista «fav» de RustDesk_local.toml).
// Nunca se copian el ID ni la contraseña de este ordenador: DevoDev conserva
// los suyos para poder convivir con RustDesk.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// Opción local que marca que ya se intentó traer al abrir DevoDev por primera vez.
const String kDevoImportadoRustdesk = 'devodev-importado-rustdesk';

class ResultadoImportacion {
  const ResultadoImportacion({
    required this.hayRustdesk,
    this.equipos = 0,
    this.favoritos = 0,
  });

  /// Si había configuración de RustDesk en este ordenador.
  final bool hayRustdesk;

  /// Equipos del historial copiados (los que DevoDev ya tenía no se tocan).
  final int equipos;

  /// Favoritos añadidos.
  final int favoritos;

  bool get algo => equipos > 0 || favoritos > 0;

  String get resumen {
    if (!hayRustdesk) {
      return 'No hay RustDesk en este ordenador.';
    }
    if (!algo) {
      return 'Ya estaba todo traído de RustDesk.';
    }
    final partes = <String>[
      if (equipos > 0) '$equipos ${equipos == 1 ? 'equipo' : 'equipos'} del historial',
      if (favoritos > 0) '$favoritos ${favoritos == 1 ? 'favorito' : 'favoritos'}',
    ];
    return 'Traído de RustDesk: ${partes.join(' y ')}.';
  }
}

/// Carpetas de configuración (RustDesk, DevoDev) de este usuario, o null si
/// el sistema no tiene RustDesk de escritorio (Android, iOS, web).
@visibleForTesting
(String, String)? carpetasConfiguracion({Map<String, String>? entorno}) {
  if (kIsWeb) {
    return null;
  }
  final env = entorno ?? Platform.environment;
  if (Platform.isWindows) {
    final appData = env['APPDATA'];
    if (appData == null || appData.isEmpty) {
      return null;
    }
    return ('$appData\\RustDesk\\config', '$appData\\DevoDev\\config');
  }
  final home = env['HOME'];
  if (home == null || home.isEmpty) {
    return null;
  }
  if (Platform.isMacOS) {
    return (
      '$home/Library/Preferences/com.carriez.RustDesk',
      '$home/Library/Preferences/com.carriez.DevoDev'
    );
  }
  if (Platform.isLinux) {
    return ('$home/.config/rustdesk', '$home/.config/devodev');
  }
  return null;
}

/// Lee la lista «fav» de un archivo *_local.toml de RustDesk.
@visibleForTesting
List<String> leerFavoritos(String toml) {
  final coincidencia =
      RegExp(r'^\s*fav\s*=\s*\[(.*?)\]', multiLine: true, dotAll: true)
          .firstMatch(toml);
  if (coincidencia == null) {
    return [];
  }
  return RegExp(r"""["']([^"']+)["']""")
      .allMatches(coincidencia.group(1)!)
      .map((m) => m.group(1)!.trim())
      .where((id) => id.isNotEmpty)
      .toList();
}

/// Copia las fichas de equipos de [origen]/peers a [destino]/peers sin pisar
/// las que ya existen. Devuelve cuántas copió.
@visibleForTesting
Future<int> copiarEquipos(String origen, String destino) async {
  final carpetaOrigen = Directory('$origen${Platform.pathSeparator}peers');
  if (!await carpetaOrigen.exists()) {
    return 0;
  }
  final carpetaDestino = Directory('$destino${Platform.pathSeparator}peers');
  await carpetaDestino.create(recursive: true);
  var copiados = 0;
  await for (final entrada in carpetaOrigen.list(followLinks: false)) {
    if (entrada is! File || !entrada.path.toLowerCase().endsWith('.toml')) {
      continue;
    }
    final nombre = entrada.uri.pathSegments.last;
    final copia = File('${carpetaDestino.path}${Platform.pathSeparator}$nombre');
    if (await copia.exists()) {
      continue;
    }
    try {
      await entrada.copy(copia.path);
      copiados++;
    } catch (e) {
      debugPrint('DevoDev: no se pudo copiar $nombre de RustDesk: $e');
    }
  }
  return copiados;
}

/// Favoritos de RustDesk ([origen]/RustDesk_local.toml) que aún no están en [actuales].
@visibleForTesting
Future<List<String>> favoritosNuevos(String origen, List<String> actuales) async {
  final archivo =
      File('$origen${Platform.pathSeparator}RustDesk_local.toml');
  if (!await archivo.exists()) {
    return [];
  }
  try {
    final deRustdesk = leerFavoritos(await archivo.readAsString());
    return deRustdesk.where((id) => !actuales.contains(id)).toSet().toList();
  } catch (e) {
    debugPrint('DevoDev: no se pudieron leer los favoritos de RustDesk: $e');
    return [];
  }
}

/// Trae de RustDesk el historial y los favoritos y refresca las listas.
Future<ResultadoImportacion> importarDeRustdesk() async {
  final carpetas = carpetasConfiguracion();
  if (carpetas == null) {
    return const ResultadoImportacion(hayRustdesk: false);
  }
  final (origen, destino) = carpetas;
  if (!await Directory(origen).exists()) {
    return const ResultadoImportacion(hayRustdesk: false);
  }

  final equipos = await copiarEquipos(origen, destino);

  final actuales = (await bind.mainGetFav()).toList();
  final nuevos = await favoritosNuevos(origen, actuales);
  if (nuevos.isNotEmpty) {
    await bind.mainStoreFav(favs: [...actuales, ...nuevos]);
  }

  if (equipos > 0) {
    bind.mainLoadRecentPeers();
  }
  if (nuevos.isNotEmpty) {
    bind.mainLoadFavPeers();
  }
  return ResultadoImportacion(
      hayRustdesk: true, equipos: equipos, favoritos: nuevos.length);
}

/// La primera vez que se abre DevoDev en este ordenador, trae lo de RustDesk
/// solo. Devuelve el resultado si trajo algo, o null.
Future<ResultadoImportacion?> importarDeRustdeskLaPrimeraVez() async {
  if (bind.mainGetLocalOption(key: kDevoImportadoRustdesk) == 'Y') {
    return null;
  }
  try {
    final resultado = await importarDeRustdesk();
    return resultado.algo ? resultado : null;
  } catch (e) {
    debugPrint('DevoDev: fallo al traer de RustDesk: $e');
    return null;
  } finally {
    await bind.mainSetLocalOption(key: kDevoImportadoRustdesk, value: 'Y');
  }
}
