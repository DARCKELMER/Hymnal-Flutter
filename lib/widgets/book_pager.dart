import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Controla un [BookPager] desde fuera (las flechas ‹ ›).
class BookPagerController extends ChangeNotifier {
  BookPagerController({int initialIndex = 0}) : _index = initialIndex;

  int _index;
  _BookPagerState? _state;

  /// Página actual.
  int get index => _index;

  /// Pasa la hoja: +1 siguiente, -1 anterior (con la misma animación).
  void turn(int delta) => _state?._turn(delta);

  void _set(int index) {
    _index = index;
    notifyListeners();
  }
}

/// Pasa páginas como un libro: la hoja gira sobre su borde izquierdo (el
/// lomo) siguiendo el dedo y deja ver debajo la siguiente. Hacia atrás,
/// la hoja anterior vuelve a caer sobre la actual.
///
/// Un deslizamiento corto basta: pasa si se arrastra un 22 % del ancho o
/// con un gesto rápido. El arrastre lateral se reconoce con menos
/// recorrido que el vertical, así un gesto algo diagonal pasa de himno en
/// vez de desplazar la letra.
class BookPager extends StatefulWidget {
  const BookPager({
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    this.onPageChanged,
    super.key,
  });

  final BookPagerController controller;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Al terminar de pasar la hoja.
  final ValueChanged<int>? onPageChanged;

  @override
  State<BookPager> createState() => _BookPagerState();
}

class _BookPagerState extends State<BookPager>
    with SingleTickerProviderStateMixin {
  /// Avance de la hoja: 0 quieta, -1 pasó a la siguiente, +1 volvió a la
  /// anterior.
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
  );
  double _width = 1;
  bool _settling = false;

  static const double _commitFraction = .22;
  static const double _commitVelocity = 350; // dp/s
  static const Duration _duration = Duration(milliseconds: 420);

  int get _index => widget.controller._index;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
  }

  @override
  void didUpdateWidget(BookPager old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller._state = null;
      widget.controller._state = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    _progress.dispose();
    super.dispose();
  }

  bool get _canNext => _index < widget.itemCount - 1;
  bool get _canPrev => _index > 0;

  double _clamp(double v) =>
      v.clamp(_canNext ? -1.0 : 0.0, _canPrev ? 1.0 : 0.0).toDouble();

  void _onStart(DragStartDetails _) {
    if (_settling) return;
    _progress.stop();
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_settling) return;
    _progress.value = _clamp(_progress.value + (d.primaryDelta ?? 0) / _width);
  }

  void _onEnd(DragEndDetails d) {
    if (_settling) return;
    final v = d.primaryVelocity ?? 0;
    final p = _progress.value;
    int target = 0;
    if (v.abs() > _commitVelocity) {
      target = v < 0 ? -1 : 1;
    } else if (p.abs() > _commitFraction) {
      target = p < 0 ? -1 : 1;
    }
    if (target == -1 && !_canNext) target = 0;
    if (target == 1 && !_canPrev) target = 0;
    _settle(target);
  }

  /// Flechas: pasa la hoja entera.
  void _turn(int delta) {
    if (_settling) return;
    if (delta > 0 && !_canNext) return;
    if (delta < 0 && !_canPrev) return;
    _settle(delta > 0 ? -1 : 1);
  }

  Future<void> _settle(int target) async {
    _settling = true;
    final remaining = (target - _progress.value).abs().clamp(.15, 1.0);
    await _progress.animateTo(
      target.toDouble(),
      duration: _duration * remaining,
      curve: Curves.easeOutCubic,
    );
    if (!mounted) return;
    if (target != 0) {
      final next = _index - target; // -1 → siguiente
      widget.controller._set(next);
      _progress.value = 0;
      setState(() {});
      widget.onPageChanged?.call(next);
    }
    _settling = false;
  }

  /// Ángulo de giro sobre el lomo (izquierda). 0 plana, π/2 de canto.
  static Matrix4 _leaf(double turned) => Matrix4.identity()
    ..setEntry(3, 2, .0011)
    ..rotateY(-turned * math.pi / 2);

  /// Una página; [turned] la gira sobre el lomo. Siempre con la misma
  /// forma (y su clave) para no perder el estado al empezar a girar.
  Widget _page(int index, {double turned = 0}) => KeyedSubtree(
    key: ValueKey(index),
    child: Transform(
      alignment: Alignment.centerLeft,
      transform: _leaf(turned),
      child: widget.itemBuilder(context, index),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final settings = MediaQuery.gestureSettingsOf(context);
    final slop = (settings.touchSlop ?? kTouchSlop) * .5;
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = math.max(1, constraints.maxWidth);
        return RawGestureDetector(
          behavior: HitTestBehavior.translucent,
          gestures: {
            HorizontalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  HorizontalDragGestureRecognizer
                >(() => HorizontalDragGestureRecognizer(), (r) {
                  r
                    ..gestureSettings = DeviceGestureSettings(touchSlop: slop)
                    ..onStart = _onStart
                    ..onUpdate = _onUpdate
                    ..onEnd = _onEnd
                    ..onCancel = () => _settle(0);
                }),
          },
          child: AnimatedBuilder(
            animation: _progress,
            builder: (context, _) => _stack(_progress.value),
          ),
        );
      },
    );
  }

  Widget _stack(double p) {
    final i = _index;
    if (p == 0) return Stack(children: [_page(i)]);
    // Adelante (p < 0): la hoja actual gira y deja ver la siguiente.
    // Atrás (p > 0): la anterior vuelve a caer sobre la actual.
    final forward = p < 0;
    final under = forward ? i + 1 : i;
    final leaf = forward ? i : i - 1;
    final turned = forward ? -p : 1 - p; // 0 plana … 1 de canto
    return Stack(
      children: [
        _page(under),
        _page(leaf, turned: turned),
      ],
    );
  }
}
