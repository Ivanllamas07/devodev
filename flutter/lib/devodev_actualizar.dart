// DevoDev: actualizaciones lanzadas desde Barba (Ajustes → Soporte).
//
// DevoDev pregunta a Barba qué compilación está lanzada. Si es más nueva que
// la suya (kDevoCompilacion), avisa con una tarjeta «Actualizar»:
// - Windows: baja el instalador, comprueba su huella SHA-256 y lo ejecuta con
//   --silent-install (Windows pide permiso; instala encima y vuelve a abrir).
// - Mac: baja el .dmg, comprueba la huella y lo abre para arrastrarlo.
// - Android: abre la descarga en el navegador y el móvil lo instala encima
//   (mismo identificador y misma firma).

import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/devodev_version.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// Barba: qué compilación de DevoDev está lanzada y de dónde bajarla.
const String kDevoUrlActualizacion =
    'https://barbavestir.es/devodev/actualizacion';

/// Cada cuánto se vuelve a preguntar mientras DevoDev está abierto.
const Duration kDevoCadaCuantoBuscar = Duration(minutes: 30);

class ActualizacionDevo {
  const ActualizacionDevo({
    required this.compilacion,
    required this.url,
    required this.sha256,
    required this.tamano,
  });

  final int compilacion;
  final String url;
  final String sha256;
  final int tamano;
}

/// La actualización pendiente, si la hay (la pinta la pantalla principal).
final Rxn<ActualizacionDevo> actualizacionDevo = Rxn<ActualizacionDevo>();

/// Qué instalador de Barba corresponde a este aparato.
@visibleForTesting
String? sistemaDeEsteAparato() {
  if (kIsWeb) {
    return null;
  }
  if (Platform.isWindows) {
    return 'windows';
  }
  if (Platform.isMacOS) {
    return Abi.current() == Abi.macosArm64 ? 'mac' : 'mac-intel';
  }
  if (Platform.isAndroid) {
    return 'android';
  }
  return null;
}

/// Lee la respuesta de Barba y devuelve la actualización para [sistema] si es
/// más nueva que [compilacionActual].
@visibleForTesting
ActualizacionDevo? leerActualizacion(
    String cuerpo, String sistema, int compilacionActual) {
  final datos = jsonDecode(cuerpo);
  if (datos is! Map) {
    return null;
  }
  final compilacion = datos['compilacion'];
  if (compilacion is! int || compilacion <= compilacionActual) {
    return null;
  }
  final archivos = datos['archivos'];
  if (archivos is! Map) {
    return null;
  }
  final archivo = archivos[sistema];
  if (archivo is! Map) {
    return null;
  }
  final url = archivo['url'];
  final huella = archivo['sha256'];
  final tamano = archivo['tamano'];
  if (url is! String ||
      !url.startsWith('https://') ||
      huella is! String ||
      huella.length != 64 ||
      tamano is! int) {
    return null;
  }
  return ActualizacionDevo(
      compilacion: compilacion,
      url: url,
      sha256: huella.toLowerCase(),
      tamano: tamano);
}

/// Pregunta a Barba y deja el resultado en [actualizacionDevo].
Future<ActualizacionDevo?> buscarActualizacion() async {
  final sistema = sistemaDeEsteAparato();
  if (sistema == null) {
    return null;
  }
  try {
    final respuesta = await http
        .get(Uri.parse(kDevoUrlActualizacion),
            headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    if (respuesta.statusCode != 200) {
      return null;
    }
    final encontrada =
        leerActualizacion(respuesta.body, sistema, kDevoCompilacion);
    actualizacionDevo.value = encontrada;
    return encontrada;
  } catch (e) {
    debugPrint('DevoDev: no se pudo buscar actualización: $e');
    return null;
  }
}

Timer? _temporizador;

/// Busca ahora (con un pequeño retraso) y luego cada [kDevoCadaCuantoBuscar].
void empezarABuscarActualizaciones() {
  if (_temporizador != null || sistemaDeEsteAparato() == null) {
    return;
  }
  Future.delayed(const Duration(seconds: 8), buscarActualizacion);
  _temporizador =
      Timer.periodic(kDevoCadaCuantoBuscar, (_) => buscarActualizacion());
}

/// Baja el instalador a una carpeta temporal y comprueba su huella.
/// [progreso] recibe de 0 a 1.
Future<File> bajarActualizacion(
    ActualizacionDevo actualizacion, void Function(double) progreso) async {
  final cliente = http.Client();
  try {
    final respuesta =
        await cliente.send(http.Request('GET', Uri.parse(actualizacion.url)));
    if (respuesta.statusCode != 200) {
      throw 'Barba respondió ${respuesta.statusCode}';
    }
    final carpeta = await Directory.systemTemp.createTemp('devodev-');
    final extension = Platform.isWindows ? 'exe' : 'dmg';
    final archivo = File(
        '${carpeta.path}${Platform.pathSeparator}DevoDev-actualizacion.$extension');
    final escritura = archivo.openWrite();
    final huella = AccumulatorSink<Digest>();
    final calculo = sha256.startChunkedConversion(huella);
    var recibido = 0;
    final total = respuesta.contentLength ?? actualizacion.tamano;
    await for (final trozo in respuesta.stream) {
      escritura.add(trozo);
      calculo.add(trozo);
      recibido += trozo.length;
      if (total > 0) {
        progreso((recibido / total).clamp(0, 1).toDouble());
      }
    }
    await escritura.close();
    calculo.close();
    if (huella.events.single.toString() != actualizacion.sha256) {
      await carpeta.delete(recursive: true);
      throw 'La descarga no coincide con la de Barba; no se instala.';
    }
    return archivo;
  } finally {
    cliente.close();
  }
}

/// Pone en marcha la actualización ya bajada (o la descarga en Android).
Future<void> instalarActualizacion(
    ActualizacionDevo actualizacion, void Function(double) progreso) async {
  if (Platform.isAndroid) {
    await launchUrl(Uri.parse(actualizacion.url),
        mode: LaunchMode.externalApplication);
    return;
  }
  final archivo = await bajarActualizacion(actualizacion, progreso);
  if (Platform.isWindows) {
    // El instalador desinstala la versión abierta (cierra DevoDev), instala la
    // nueva encima conservando ID y ajustes, y la vuelve a abrir.
    await Process.start(archivo.path, ['--silent-install'],
        mode: ProcessStartMode.detached);
  } else if (Platform.isMacOS) {
    await Process.run('open', [archivo.path]);
  }
}

/// Recoge lo que emite el cálculo de la huella (como AccumulatorSink de
/// package:convert, sin añadir esa dependencia).
class AccumulatorSink<T> implements Sink<T> {
  final List<T> events = [];

  @override
  void add(T event) => events.add(event);

  @override
  void close() {}
}
