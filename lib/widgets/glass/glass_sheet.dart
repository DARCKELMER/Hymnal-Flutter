import 'package:flutter/material.dart';

import 'package:hymnal_app/widgets/glass/glass_card.dart';

/// Hoja de opciones (p. ej. elegir himnario).
///
/// - En el celular (la pantalla de [context] ocupa todo el ancho) es la hoja
///   de abajo de siempre.
/// - En tableta, con el menú y el himno lado a lado, es una **tarjeta de
///   cristal flotante** dentro del panel de [context]. El fondo se oscurece
///   solo un poco: más junto al panel y se desvanece hacia los costados, sin
///   volver opaca toda la pantalla.
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool showDragHandle = false,
}) {
  final size = MediaQuery.sizeOf(context);
  final box = context.findRenderObject() as RenderBox?;
  final anchor = box != null && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : Offset.zero & size;
  if (anchor.width >= size.width - 1) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: showDragHandle,
      constraints: BoxConstraints(maxHeight: size.height * 0.9),
      builder: builder,
    );
  }
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, _) =>
        _GlassSheet(anchor: anchor, animation: animation, builder: builder),
  );
}

class _GlassSheet extends StatelessWidget {
  const _GlassSheet({
    required this.anchor,
    required this.animation,
    required this.builder,
  });

  final Rect anchor;
  final Animation<double> animation;
  final WidgetBuilder builder;

  /// Margen de la tarjeta dentro del panel.
  static const double _margin = 16;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return Stack(
      children: [
        // Velo leve: más oscuro sobre el panel y se desvanece a los lados.
        Positioned.fill(
          child: IgnorePointer(
            child: FadeTransition(
              opacity: curved,
              child: CustomPaint(
                painter: _VeilPainter(anchor: anchor, alpha: dark ? .34 : .22),
              ),
            ),
          ),
        ),
        Positioned(
          left: anchor.left + _margin,
          right: size.width - anchor.right + _margin,
          bottom: padding.bottom + _margin,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: size.height * .82),
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(0, 1.15 * (1 - curved.value)),
                child: child,
              ),
              child: GlassCard(
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  removeTop: true,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Degradado horizontal: [alpha] de negro sobre [anchor] y nada a cierta
/// distancia de sus bordes.
class _VeilPainter extends CustomPainter {
  _VeilPainter({required this.anchor, required this.alpha});

  final Rect anchor;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final fade = w * .35;
    double at(double x) => (x / w).clamp(0.0, 1.0);
    final solid = Colors.black.withValues(alpha: alpha);
    final soft = Colors.black.withValues(alpha: alpha * .35);
    const clear = Color(0x00000000);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [clear, soft, solid, solid, soft, clear],
          stops: [
            at(anchor.left - fade),
            at(anchor.left - fade * .45),
            at(anchor.left),
            at(anchor.right),
            at(anchor.right + fade * .45),
            at(anchor.right + fade),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_VeilPainter old) =>
      old.anchor != anchor || old.alpha != alpha;
}
