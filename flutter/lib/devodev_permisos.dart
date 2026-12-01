// DevoDev: de serie, quien entra con la contraseña tiene todos los permisos.
//
// La primera vez que se abre DevoDev en un ordenador se pone «Permisos →
// Acceso completo» (teclado y ratón, portapapeles, archivos, sonido, reiniciar,
// cambiar ajustes a distancia…). Después se puede cambiar en Ajustes →
// Seguridad y DevoDev ya no lo vuelve a tocar.

import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// Opción local que marca que ya se puso el acceso completo en este ordenador.
const String kDevoAccesoCompleto = 'devodev-acceso-completo';

Future<void> ponerAccesoCompletoLaPrimeraVez() async {
  if (bind.mainGetLocalOption(key: kDevoAccesoCompleto) == 'Y') {
    return;
  }
  try {
    if (bind.mainGetOptionSync(key: kOptionAccessMode).isEmpty) {
      await bind.mainSetOption(key: kOptionAccessMode, value: 'full');
    }
    // Solo se da por hecho si el servicio lo ha guardado; si no, se reintenta
    // la próxima vez que se abra.
    if (await bind.mainGetOption(key: kOptionAccessMode) == 'full') {
      await bind.mainSetLocalOption(key: kDevoAccesoCompleto, value: 'Y');
    }
  } catch (e) {
    debugPrint('DevoDev: no se pudo poner el acceso completo: $e');
  }
}
