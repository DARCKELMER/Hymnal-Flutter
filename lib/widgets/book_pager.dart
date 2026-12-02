import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:hymnal_app/widgets/glass/lyrics_card.dart';

/// Controla un [BookPager] desde fuera (las flechas ‹ ›).
class BookPagerController extends ChangeNotifier {
  BookPagerController({int initialIndex = 0}) : _index = initialIndex;

  int _index;
  _BookPagerState? _state;

  /// Página actual.
  int get index => _index;

  /// Cambia de página: +1 siguiente, -1 anterior. El himno nuevo aparece
  /// con un desvanecido corto (sin deslizar tarjetas).
  void turn(int delta) => _state?._jump(delta);

  void _set(int index) {
    _index = index;
    notifyListeners();
  }
}

/// Pasa de himno como una **pila de tarjetas**, siguiendo el dedo:
/// - Adelante: la tarjeta actual sale hacia la izquierda y deja ver la
///   siguiente, que espera debajo algo más pequeña y crece hasta su lugar.
/// - Atrás: la anterior vuelve desde la izquierda sobre la actual, que se
///   achica debajo.
///
/// - Un deslizamiento corto basta: pasa si se arrastra un 22 % del ancho
///   o con un gesto rápido.
/// - El arrastre lateral se reconoce con menos recorrido que el vertical:
///   un gesto algo diagonal cambia de himno en vez de desplazar la letra.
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

  /// Al llegar a otra página.
  final ValueChanged<int>? onPageChanged;

  @override
  State<BookPager> createState() => _BookPagerState();
}

class _BookPagerState extends State<BookPager> with TickerProviderStateMixin {
  /// Avance del arrastre: 0 quieta, -1 pasó a la siguiente, +1 volvió a la
  /// anterior.
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
  );

  /// Entrada suave del himno nuevo (0 → 1): con las flechas, o para
  /// terminar de aparecer con calma después de soltar el dedo.
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );

  /// Desde cuánto se veía el himno nuevo al empezar a entrar (0–1) y si
  /// además sube un poco (solo con las flechas).
  double _arriveFrom = 0;
  bool _arriveLift = true;

  /// Al soltar para pasar al siguiente, cuánto se veía el de abajo: se
  /// mantiene así mientras sale la tarjeta y luego sigue con calma.
  double? _held;

  Size _size = const Size(1, 1);
  bool _settling = false;
  bool _dragging = false;

  static const double _commitFraction = .22;
  static const double _commitVelocity = 350; // dp/s
  static const Duration _duration = Duration(milliseconds: 420);

  /// Difuminado de la letra de la tarjeta de abajo al empezar a verse.
  static const double _maxBlur = 12;

  /// Tamaño de la tarjeta que espera debajo.
  static const double _underScale = .92;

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
      if (old.controller._state == this) old.controller._state = null;
      widget.controller._state = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    _progress.dispose();
    _arrive.dispose();
    super.dispose();
  }

  bool get _canNext => _index < widget.itemCount - 1;
  bool get _canPrev => _index > 0;

  double _clamp(double v) =>
      v.clamp(_canNext ? -1.0 : 0.0, _canPrev ? 1.0 : 0.0).toDouble();

  void _onStart(DragStartDetails d) {
    if (_settling) return;
    _dragging = true;
    _progress.stop();
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_settling) return;
    _progress.value = _clamp(
      _progress.value + (d.primaryDelta ?? 0) / _size.width,
    );
  }

  void _onEnd(DragEndDetails d) {
    _dragging = false;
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

  /// Flechas: cambia de inmediato y el himno nuevo aparece suave.
  void _jump(int delta) {
    if (_settling || _dragging || _progress.value != 0) return;
    if (delta > 0 && !_canNext) return;
    if (delta < 0 && !_canPrev) return;
    final next = _index + delta;
    widget.controller._set(next);
    _arriveFrom = 0;
    _arriveLift = true;
    _arrive.forward(from: 0);
    widget.onPageChanged?.call(next);
  }

  Future<void> _settle(int target) async {
    _settling = true;
    if (target == -1) _held = _show(-_progress.value);
    final remaining = (target - _progress.value).abs().clamp(.2, 1.0);
    await _progress.animateTo(
      target.toDouble(),
      duration: _duration * remaining,
      curve: Curves.easeOutCubic,
    );
    if (!mounted) return;
    if (target != 0) {
      final next = _index - target; // -1 → siguiente
      widget.controller._set(next);
      if (target == -1) {
        _arriveFrom = _held ?? 0;
        _arriveLift = false;
        _arrive.forward(from: 0);
      }
      _progress.value = 0;
      widget.onPageChanged?.call(next);
    }
    _held = null;
    _settling = false;
  }

  @override
  Widget build(BuildContext context) {
    final settings = MediaQuery.gestureSettingsOf(context);
    final slop = (settings.touchSlop ?? kTouchSlop) * .5;
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = Size(
          constraints.maxWidth.clamp(1, double.infinity).toDouble(),
          constraints.maxHeight.clamp(1, double.infinity).toDouble(),
        );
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
                    ..onCancel = () {
                      if (!_dragging) return;
                      _dragging = false;
                      _settle(0);
                    };
                }),
          },
          // La tarjeta que sale no tapa la barra lateral.
          child: ClipRect(
            child: AnimatedBuilder(
              animation: Listenable.merge([_progress, _arrive]),
              builder: (context, _) => _stack(_progress.value),
            ),
          ),
        );
      },
    );
  }

  Widget _stack(double p) {
    if (p == 0) {
      final v = Curves.easeOutCubic.transform(_arrive.value);
      final s = _arriveFrom + (1 - _arriveFrom) * v;
      final lift = _arriveLift ? 1 - v : 0.0;
      return Stack(
        children: [
          _card(
            _index,
            scale: 1 - .02 * lift,
            dy: 14 * lift,
            opacity: s,
            blur: _maxBlur * (1 - s),
            glass: s,
          ),
        ],
      );
    }
    final w = _size.width;
    // Adelante (p < 0): la actual sale y la siguiente crece debajo.
    // Atrás (p > 0): la anterior entra y la actual se achica debajo.
    final forward = p < 0;
    final t = p.abs(); // 0 … 1
    final under = forward ? _index + 1 : _index;
    final top = forward ? _index : _index - 1;
    // Cuánto de la tarjeta de abajo ya "llegó" (1 = en su lugar).
    final rise = Curves.easeOut.transform(forward ? t : 1 - t);
    final out = forward ? t : 1 - t; // cuánto salió la de arriba
    final show = forward && _held != null ? _held! : _show(out);
    return Stack(
      children: [
        _card(
          under,
          scale: _underScale + (1 - _underScale) * rise,
          opacity: show,
          blur: _maxBlur * (1 - show),
          glass: show,
        ),
        _card(top, dx: -out * w * 1.04),
      ],
    );
  }

  /// Cuánto se ve la tarjeta de abajo según cuánto salió la de arriba: sin
  /// vista previa de golpe, no se ve hasta la mitad del recorrido y luego
  /// aparece con calma, borrosa, hasta quedar nítida.
  static double _show(double out) =>
      Curves.easeOut.transform(((out - .5) / .5).clamp(0.0, 1.0));

  /// Una tarjeta. Siempre con la misma forma (y su clave) para no perder su
  /// estado (p. ej. el desplazamiento de la letra) al cambiar de lugar.
  Widget _card(
    int index, {
    double scale = 1,
    double dx = 0,
    double dy = 0,
    double opacity = 1,
    double blur = 0,
    double glass = 1,
  }) {
    return KeyedSubtree(
      key: ValueKey(index),
      child: LyricsFade(
        opacity: opacity.clamp(0.0, 1.0),
        blur: blur,
        glass: glass,
        child: Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.translationValues(dx, dy, 0)
            ..scaleByDouble(scale, scale, 1, 1),
          child: widget.itemBuilder(context, index),
        ),
      ),
    );
  }
}
