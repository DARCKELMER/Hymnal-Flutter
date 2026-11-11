import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hymnal_app/styles/glass/glass_tokens.dart';
import 'package:hymnal_app/widgets/glass/loupe_tab_bar/loupe_tab_bar.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

/// Una opción de [GlassSegmented].
@immutable
class GlassSegment<T> {
  const GlassSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Control segmentado de cristal (Numérico/Alfabético/Temático,
/// Instrumental/Cantado, Claro/Oscuro/Sistema…).
///
/// Es **la misma barra del menú** (cápsula de cristal con la gota de agua
/// 3D que recorre las opciones con efecto lupa, se infla al presionar,
/// sigue al dedo y rebota), con opciones de solo texto (o texto e ícono).
/// Debe ir dentro de una zona de cristal (`GlassZone`); trae su propio
/// grupo de mezcla.
class GlassSegmented<T> extends StatelessWidget {
  const GlassSegmented({
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.height = GlassMetrics.minTouchTarget,
    super.key,
  }) : assert(segments.length >= 2, 'Al menos dos opciones');

  final List<GlassSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final index = math.max(0, segments.indexWhere((s) => s.value == selected));
    final withIcons = segments.any((s) => s.icon != null);
    // Alto fijo de 48 dp: con la letra del sistema muy grande las
    // etiquetas crecen solo hasta 1,3× (como los segmentados nativos).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: _bar(tokens, index, withIcons),
    );
  }

  /// La gota de un segmentado está **siempre** a la vista sobre la foto
  /// (en la barra de pestañas solo al tocar): con la lente de la barra, un
  /// paisaje muy cargado se ve ruidoso. Aquí refracta y separa colores
  /// menos. Sin desenfoque: la lente también pasa sobre la etiqueta y la
  /// volvería borrosa.
  static const restingLoupeSettings = LiquidGlassSettings(
    refractionHeight: 12,
    refractionAmount: 6,
    refractionFitsShape: false,
    dispersion: -.12,
    frost: 0,
    contourStrength: .3,
    backdropShrink: 0.08,
  );

  /// Límite de crecimiento de las etiquetas con la letra del sistema.
  static const double maxTextScale = 1.3;

  Widget _bar(GlassTokens tokens, int index, bool withIcons) {
    return SizedBox(
      height: height,
      child: LiquidGlassBlendGroup(
        child: LoupeTabBar(
          tabs: [
            for (final s in segments)
              BottomBarTab(label: s.label, icon: s.icon),
          ],
          selectedIndex: index,
          onSelected: (i) => onChanged(segments[i].value),
          height: height,
          tint: tokens.vivid,
          restingDrop: true,
          loupeSettings: restingLoupeSettings,
          restingIconScale: 1.04,
          labelFontSize: withIcons ? 11 : 14,
        ),
      ),
    );
  }
}
