// DevoDev: marca de Devo (devodev.es) sobre RustDesk.
// Colores, servidor propio y el dibujo de la portada. El dibujo sale de
// /root/devodev/diseno/ilustracion.py (no editar los SVG a mano).

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Colores de devodev.es (mismos tokens que su hoja de estilos).
class Devo {
  Devo._();

  static const Color verde = Color(0xFF34B24A);
  static const Color verdeHover = Color(0xFF2DA142);
  static const Color verdeTexto = Color(0xFF1B7530);
  static const Color verdeTextoOscuro = Color(0xFF6CD47F);
  static const Color verdeSuave = Color(0xFFE1F1E2);
  static const Color verdeSuaveOscuro = Color(0xFF12241A);
  static const Color sobreVerde = Color(0xFF0A100B);

  // Modo claro
  static const Color fondo = Color(0xFFF3F5F2);
  static const Color fondo2 = Color(0xFFEAEEE8);
  static const Color superficie = Color(0xFFFBFCFA);
  static const Color linea = Color(0xFFD9E0D7);
  static const Color texto = Color(0xFF111612);
  static const Color texto2 = Color(0xFF47524A);
  static const Color texto3 = Color(0xFF5F6B63);

  // Modo oscuro
  static const Color fondoOscuro = Color(0xFF0B0E0C);
  static const Color fondo2Oscuro = Color(0xFF0F1310);
  static const Color superficieOscuro = Color(0xFF141915);
  static const Color suaveOscuro = Color(0xFF1B221D);
  static const Color lineaOscuro = Color(0xFF232B25);
  static const Color textoOscuro = Color(0xFFE8EDE9);
  static const Color texto2Oscuro = Color(0xFFA2AEA5);
  static const Color texto3Oscuro = Color(0xFF85918A);

  /// Fondo de las ventanas (diálogos). Con Flutter 3.44 (Mac con chip Apple)
  /// lo pone .github/patches/apply_flutter_3.44_source_patches.sh.
  static const Color ventana = superficie;
  static const Color ventanaOscura = superficieOscuro;

  static const String fuente = 'Geist';

  /// Servidor de Devo, el mismo que llevan dentro RENDEZVOUS_SERVERS y RS_PUB_KEY
  /// (libs/hbb_common/src/config.rs). Si las casillas del servidor se dejan
  /// vacías, DevoDev usa estos.
  static const String servidor = '45.90.237.211';
  static const String clave = 'b9yXWzf7TOHzNclKdFOTtbw5obUMsQtMjdAbmwaff1o=';

  static bool oscuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color verdeLegible(BuildContext context) =>
      oscuro(context) ? verdeTextoOscuro : verdeTexto;
}

/// Dibujo de la portada al estilo de devodev.es (persona, pantalla y móvil).
class DevoIlustracion extends StatelessWidget {
  const DevoIlustracion({Key? key, this.width, this.height}) : super(key: key);

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      Devo.oscuro(context) ? _ilustracionOscura : _ilustracionClara,
      width: width,
      height: height,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}

const String _ilustracionClara = r'''<svg viewBox="0 0 480 300" xmlns="http://www.w3.org/2000/svg">
<path d="M70 60C150 8 310 4 400 48s86 160 30 214c-56 50-232 46-310 16C58 256 14 196 24 136c6-34 20-56 46-76Z" fill="#E1F1E2"/>
<circle cx="446" cy="58" r="16" fill="#F6C445"/>
<path d="M14 288a30 30 0 0 1 60 0Z" fill="#F2785C"/>
<path d="M292 280q12-16 24 0t24 0t24 0" fill="none" stroke="#34B24A" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
<g fill="#5F6B63" opacity=".35"><circle cx="34" cy="96" r="3.5"/><circle cx="48" cy="96" r="3.5"/><circle cx="34" cy="110" r="3.5"/><circle cx="48" cy="110" r="3.5"/><circle cx="34" cy="124" r="3.5"/><circle cx="48" cy="124" r="3.5"/></g>
<rect x="222" y="206" width="26" height="26" fill="#D9E0D7"/>
<rect x="194" y="228" width="82" height="9" rx="4.5" fill="#D9E0D7"/>
<rect x="120" y="54" width="232" height="154" rx="16" fill="#FBFCFA" stroke="#D9E0D7" stroke-width="2"/>
<g fill="#5F6B63" opacity=".35"><circle cx="140" cy="74" r="4"/><circle cx="153" cy="74" r="4"/><circle cx="166" cy="74" r="4"/></g>
<rect x="138" y="90" width="96" height="100" rx="10" fill="#EEF2ED"/>
<rect x="150" y="103" width="40" height="6" rx="3" fill="#5F6B63" opacity=".45"/>
<rect x="150" y="117" width="72" height="12" rx="4" fill="#111612" opacity=".85"/>
<rect x="150" y="139" width="52" height="6" rx="3" fill="#5F6B63" opacity=".35"/>
<rect x="150" y="160" width="66" height="20" rx="10" fill="#34B24A"/>
<path d="M161 170l4 4 8-8" fill="none" stroke="#0A100B" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="178" y="167" width="30" height="5" rx="2.5" fill="#0A100B" opacity=".7"/>
<rect x="246" y="90" width="90" height="62" rx="10" fill="#E1F1E2"/>
<path d="M254 144l18-22 14 14 10-10 32 18Z" fill="#34B24A" opacity=".55"/>
<circle cx="318" cy="106" r="7" fill="#F6C445"/>
<circle cx="252" cy="172" r="5" fill="#34B24A"/>
<rect x="262" y="169" width="46" height="6" rx="3" fill="#5F6B63" opacity=".45"/>
<circle cx="294" cy="126" r="13" fill="none" stroke="#34B24A" stroke-width="3" opacity=".7"/>
<path d="M294 126v27l7-7 5 11 5-2-5-11h10Z" fill="#111612" stroke="#FBFCFA" stroke-width="2" stroke-linejoin="round"/>
<circle cx="77.1" cy="134.4" r="2.6" fill="#F2785C"/><circle cx="75.8" cy="122.3" r="2.6" fill="#F2785C"/><circle cx="75.9" cy="111.8" r="2.6" fill="#F2785C"/><circle cx="77.4" cy="102.9" r="2.6" fill="#F2785C"/><circle cx="80.5" cy="95.5" r="2.6" fill="#F2785C"/><circle cx="85.0" cy="89.7" r="2.6" fill="#F2785C"/><circle cx="91.1" cy="85.4" r="2.6" fill="#F2785C"/><circle cx="98.6" cy="82.7" r="2.6" fill="#F2785C"/><circle cx="107.5" cy="81.6" r="2.6" fill="#F2785C"/>
<g transform="rotate(-10 86 206)">
<rect x="58" y="152" width="58" height="104" rx="12" fill="#1A221C"/>
<rect x="64" y="164" width="46" height="80" rx="6" fill="#34B24A"/>
<rect x="72" y="174" width="30" height="5" rx="2.5" fill="#0A100B" opacity=".6"/>
<path d="M76 206l8 8 16-17" fill="none" stroke="#0A100B" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="72" y="228" width="22" height="5" rx="2.5" fill="#0A100B" opacity=".45"/>
</g>
<path d="M394 230L386 282" fill="none" stroke="#1F3D2A" stroke-width="16" stroke-linecap="round"/>
<path d="M410 230L424 282" fill="none" stroke="#1F3D2A" stroke-width="16" stroke-linecap="round"/>
<ellipse cx="380" cy="287" rx="14" ry="6" fill="#1A221C"/>
<ellipse cx="430" cy="287" rx="14" ry="6" fill="#1A221C"/>
<path d="M382 162c8-10 36-10 44 0 6 12 2 46-6 70h-34c-8-24-10-58-4-70Z" fill="#34B24A"/>
<path d="M388 172Q366 160 346 140" fill="none" stroke="#E9B48A" stroke-width="10" stroke-linecap="round"/>
<path d="M422 174Q440 204 426 230" fill="none" stroke="#E9B48A" stroke-width="10" stroke-linecap="round"/>
<rect x="398" y="144" width="10" height="18" rx="4" fill="#E9B48A"/>
<circle cx="404" cy="132" r="14" fill="#E9B48A"/>
<path d="M389 130c-2-20 22-28 32-12 3 6 2 12-1 14-3-8-11-11-18-9-6 2-9 4-13 7Z" fill="#F2785C"/>
</svg>''';

const String _ilustracionOscura = r'''<svg viewBox="0 0 480 300" xmlns="http://www.w3.org/2000/svg">
<path d="M70 60C150 8 310 4 400 48s86 160 30 214c-56 50-232 46-310 16C58 256 14 196 24 136c6-34 20-56 46-76Z" fill="#12241A"/>
<circle cx="446" cy="58" r="16" fill="#F6C445"/>
<path d="M14 288a30 30 0 0 1 60 0Z" fill="#F2785C"/>
<path d="M292 280q12-16 24 0t24 0t24 0" fill="none" stroke="#34B24A" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
<g fill="#85918A" opacity=".35"><circle cx="34" cy="96" r="3.5"/><circle cx="48" cy="96" r="3.5"/><circle cx="34" cy="110" r="3.5"/><circle cx="48" cy="110" r="3.5"/><circle cx="34" cy="124" r="3.5"/><circle cx="48" cy="124" r="3.5"/></g>
<rect x="222" y="206" width="26" height="26" fill="#232B25"/>
<rect x="194" y="228" width="82" height="9" rx="4.5" fill="#232B25"/>
<rect x="120" y="54" width="232" height="154" rx="16" fill="#141915" stroke="#232B25" stroke-width="2"/>
<g fill="#85918A" opacity=".35"><circle cx="140" cy="74" r="4"/><circle cx="153" cy="74" r="4"/><circle cx="166" cy="74" r="4"/></g>
<rect x="138" y="90" width="96" height="100" rx="10" fill="#1B221D"/>
<rect x="150" y="103" width="40" height="6" rx="3" fill="#85918A" opacity=".45"/>
<rect x="150" y="117" width="72" height="12" rx="4" fill="#E8EDE9" opacity=".85"/>
<rect x="150" y="139" width="52" height="6" rx="3" fill="#85918A" opacity=".35"/>
<rect x="150" y="160" width="66" height="20" rx="10" fill="#34B24A"/>
<path d="M161 170l4 4 8-8" fill="none" stroke="#0A100B" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="178" y="167" width="30" height="5" rx="2.5" fill="#0A100B" opacity=".7"/>
<rect x="246" y="90" width="90" height="62" rx="10" fill="#12241A"/>
<path d="M254 144l18-22 14 14 10-10 32 18Z" fill="#34B24A" opacity=".55"/>
<circle cx="318" cy="106" r="7" fill="#F6C445"/>
<circle cx="252" cy="172" r="5" fill="#34B24A"/>
<rect x="262" y="169" width="46" height="6" rx="3" fill="#85918A" opacity=".45"/>
<circle cx="294" cy="126" r="13" fill="none" stroke="#34B24A" stroke-width="3" opacity=".7"/>
<path d="M294 126v27l7-7 5 11 5-2-5-11h10Z" fill="#E8EDE9" stroke="#141915" stroke-width="2" stroke-linejoin="round"/>
<circle cx="77.1" cy="134.4" r="2.6" fill="#F2785C"/><circle cx="75.8" cy="122.3" r="2.6" fill="#F2785C"/><circle cx="75.9" cy="111.8" r="2.6" fill="#F2785C"/><circle cx="77.4" cy="102.9" r="2.6" fill="#F2785C"/><circle cx="80.5" cy="95.5" r="2.6" fill="#F2785C"/><circle cx="85.0" cy="89.7" r="2.6" fill="#F2785C"/><circle cx="91.1" cy="85.4" r="2.6" fill="#F2785C"/><circle cx="98.6" cy="82.7" r="2.6" fill="#F2785C"/><circle cx="107.5" cy="81.6" r="2.6" fill="#F2785C"/>
<g transform="rotate(-10 86 206)">
<rect x="58" y="152" width="58" height="104" rx="12" fill="#34413A"/>
<rect x="64" y="164" width="46" height="80" rx="6" fill="#34B24A"/>
<rect x="72" y="174" width="30" height="5" rx="2.5" fill="#0A100B" opacity=".6"/>
<path d="M76 206l8 8 16-17" fill="none" stroke="#0A100B" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="72" y="228" width="22" height="5" rx="2.5" fill="#0A100B" opacity=".45"/>
</g>
<path d="M394 230L386 282" fill="none" stroke="#2F5A3D" stroke-width="16" stroke-linecap="round"/>
<path d="M410 230L424 282" fill="none" stroke="#2F5A3D" stroke-width="16" stroke-linecap="round"/>
<ellipse cx="380" cy="287" rx="14" ry="6" fill="#34413A"/>
<ellipse cx="430" cy="287" rx="14" ry="6" fill="#34413A"/>
<path d="M382 162c8-10 36-10 44 0 6 12 2 46-6 70h-34c-8-24-10-58-4-70Z" fill="#34B24A"/>
<path d="M388 172Q366 160 346 140" fill="none" stroke="#E9B48A" stroke-width="10" stroke-linecap="round"/>
<path d="M422 174Q440 204 426 230" fill="none" stroke="#E9B48A" stroke-width="10" stroke-linecap="round"/>
<rect x="398" y="144" width="10" height="18" rx="4" fill="#E9B48A"/>
<circle cx="404" cy="132" r="14" fill="#E9B48A"/>
<path d="M389 130c-2-20 22-28 32-12 3 6 2 12-1 14-3-8-11-11-18-9-6 2-9 4-13 7Z" fill="#F2785C"/>
</svg>''';
