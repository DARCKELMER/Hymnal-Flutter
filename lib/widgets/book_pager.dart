import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

import 'package:hymnal_app/widgets/glass/lyrics_card.dart';

/// Cómo se pasa la hoja.
enum BookTurnStyle {
  /// La hoja se dobla como papel desde donde la toma el dedo (como "Curl"
  /// de Google Play Books).
  curl,

  /// La hoja gira en 3D sobre su borde izquierdo (el lomo).
  turn,

  /// Las páginas se deslizan de lado.
  slide;

  static BookTurnStyle parse(String value) => switch (value) {
    'turn' => turn,
    'slide' => slide,
    _ => curl,
  };
}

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

/// Pasa páginas como un libro, siguiendo el dedo (ver [BookTurnStyle]).
/// Hacia atrás, la hoja anterior vuelve sobre la actual.
///
/// - Un deslizamiento corto basta: pasa si se arrastra un 22 % del ancho
///   o con un gesto rápido.
/// - El arrastre lateral se reconoce con menos recorrido que el vertical:
///   un gesto algo diagonal pasa la hoja en vez de desplazar la letra.
/// - Tocar cerca del borde derecho o izquierdo pasa la hoja.
class BookPager extends StatefulWidget {
  const BookPager({
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    this.style = BookTurnStyle.curl,
    this.onPageChanged,
    this.onTurn,
    super.key,
  });

  final BookPagerController controller;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final BookTurnStyle style;

  /// Al terminar de pasar la hoja.
  final ValueChanged<int>? onPageChanged;

  /// Al soltar la hoja para que termine de pasar (p. ej. el sonido).
  final VoidCallback? onTurn;

  /// Fracción del ancho, en cada borde, que pasa la hoja al tocarla.
  static const double tapEdge = .12;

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
  Size _size = const Size(1, 1);
  bool _settling = false;
  bool _dragging = false;

  /// Dónde tomó el dedo la hoja y dónde está (fracción del alto).
  double _grabY = .85;
  double _fingerY = .85;

  // Toque en el borde.
  Offset? _downAt;
  Duration? _downTime;

  // Doblez: el shader (si cargó) y la imagen de la hoja.
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;
  final _snapshot = SnapshotController();
  final _idle = SnapshotController();
  late final _curl = _CurlPainter(this);
  final _pass = _PassPainter();

  static const double _commitFraction = .22;
  static const double _commitVelocity = 350; // dp/s
  static const Duration _duration = Duration(milliseconds: 520);

  int get _index => widget.controller._index;

  BookTurnStyle get _style =>
      widget.style == BookTurnStyle.curl && _program == null
      ? BookTurnStyle
            .turn // Sin shader: girar.
      : widget.style;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    _progress.addListener(_curl.changed);
    if (_program == null) {
      _loading ??= ui.FragmentProgram.fromAsset('shaders/page_curl.frag')
          .then<void>((p) => _program = p)
          .catchError((Object _) {});
      _loading!.then((_) {
        if (mounted) setState(() {});
      });
    }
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
    _snapshot.dispose();
    _idle.dispose();
    _curl.dispose();
    _pass.dispose();
    super.dispose();
  }

  bool get _canNext => _index < widget.itemCount - 1;
  bool get _canPrev => _index > 0;

  double _clamp(double v) =>
      v.clamp(_canNext ? -1.0 : 0.0, _canPrev ? 1.0 : 0.0).toDouble();

  double _fraction(double y) => (y / _size.height).clamp(0.0, 1.0).toDouble();

  void _onStart(DragStartDetails d) {
    if (_settling) return;
    _dragging = true;
    _progress.stop();
    if (_progress.value == 0) _grabY = _fraction(d.localPosition.dy);
    _fingerY = _fraction(d.localPosition.dy);
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_settling) return;
    _fingerY = _fraction(d.localPosition.dy);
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

  /// Flechas y toques en el borde: pasa la hoja entera desde la esquina
  /// de abajo.
  void _turn(int delta) {
    if (_settling || _progress.value != 0) return;
    if (delta > 0 && !_canNext) return;
    if (delta < 0 && !_canPrev) return;
    _grabY = .85;
    _fingerY = .85;
    _settle(delta > 0 ? -1 : 1);
  }

  void _onPointerDown(PointerDownEvent e) {
    _downAt = e.localPosition;
    _downTime = e.timeStamp;
  }

  void _onPointerUp(PointerUpEvent e) {
    final at = _downAt;
    final time = _downTime;
    _downAt = null;
    if (at == null || time == null || _dragging) return;
    final quick = e.timeStamp - time < const Duration(milliseconds: 300);
    final still = (e.localPosition - at).distance < 12;
    if (!quick || !still) return;
    final x = at.dx / _size.width;
    if (x > 1 - BookPager.tapEdge) _turn(1);
    if (x < BookPager.tapEdge) _turn(-1);
  }

  Future<void> _settle(int target) async {
    _settling = true;
    if (target != 0) widget.onTurn?.call();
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
      _progress.value = 0;
      widget.onPageChanged?.call(next);
    }
    _settling = false;
    setState(() {}); // Suelta la imagen de la hoja.
  }

  /// La hoja que se mueve y cuánto pasó (0 plana … 1 fuera).
  ({int under, int leaf, double turned})? _leaf(double p) {
    if (p == 0) return null;
    final i = _index;
    // Adelante (p < 0): la hoja actual se va y deja ver la siguiente.
    // Atrás (p > 0): la anterior vuelve sobre la actual.
    return p < 0
        ? (under: i + 1, leaf: i, turned: -p)
        : (under: i, leaf: i - 1, turned: 1 - p);
  }

  @override
  Widget build(BuildContext context) {
    final settings = MediaQuery.gestureSettingsOf(context);
    final slop = (settings.touchSlop ?? kTouchSlop) * .5;
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        return Listener(
          onPointerDown: _onPointerDown,
          onPointerUp: _onPointerUp,
          child: RawGestureDetector(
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
                        // También llega con un simple toque: solo si se
                        // estaba arrastrando.
                        if (!_dragging) return;
                        _dragging = false;
                        _settle(0);
                      };
                  }),
            },
            // La hoja doblada no sale del panel del himno (no tapa la
            // barra lateral).
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) => _stack(_progress.value),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _stack(double p) {
    final leaf = _leaf(p);
    final style = _style;
    final curling = style == BookTurnStyle.curl && leaf != null;
    _snapshot.allowSnapshotting = curling;
    if (!curling) _snapshot.clear();
    if (leaf == null) return Stack(children: [_page(_index)]);
    final t = leaf.turned;
    final w = _size.width;
    return Stack(
      children: [
        _page(
          leaf.under,
          transform: style == BookTurnStyle.slide
              ? Matrix4.translationValues((1 - t) * w, 0, 0)
              : null,
        ),
        _page(
          leaf.leaf,
          curl: curling,
          transform: switch (style) {
            BookTurnStyle.turn =>
              Matrix4.identity()
                ..setEntry(3, 2, .0011)
                ..rotateY(-t * math.pi / 2),
            BookTurnStyle.slide => Matrix4.translationValues(-t * w, 0, 0),
            BookTurnStyle.curl => null,
          },
        ),
      ],
    );
  }

  /// Una página. Siempre con la misma forma (y su clave) para no perder su
  /// estado (p. ej. el desplazamiento de la letra) al empezar a moverse.
  Widget _page(int index, {bool curl = false, Matrix4? transform}) {
    return KeyedSubtree(
      key: ValueKey(index),
      child: PaperMode(
        paper: curl,
        child: SnapshotWidget(
          controller: curl ? _snapshot : _idle,
          painter: curl ? _curl : _pass,
          mode: SnapshotMode.permissive,
          child: Transform(
            alignment: Alignment.centerLeft,
            transform: transform ?? Matrix4.identity(),
            child: widget.itemBuilder(context, index),
          ),
        ),
      ),
    );
  }
}

/// Pinta la página tal cual (cuando no se dobla).
class _PassPainter extends SnapshotPainter {
  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) => painter(context, offset);

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    context.canvas.drawImageRect(
      image,
      Offset.zero & sourceSize,
      offset & size,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(_PassPainter oldPainter) => false;
}

/// Dobla la imagen de la hoja con el shader `page_curl.frag`.
class _CurlPainter extends SnapshotPainter {
  _CurlPainter(this.state);

  final _BookPagerState state;

  void changed() => notifyListeners();

  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) => painter(context, offset);

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    final program = _BookPagerState._program;
    final leaf = state._leaf(state._progress.value);
    if (program == null || leaf == null) return;
    final g = curlGeometry(
      size: size,
      turned: leaf.turned,
      grabY: state._grabY,
      fingerY: state._fingerY,
    );
    final dark = Theme.maybeBrightnessOf(state.context) == Brightness.dark;
    final paper = LyricsCard.paper(dark ? Brightness.dark : Brightness.light);
    final shader = program.fragmentShader()
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, offset.dx)
      ..setFloat(3, offset.dy)
      ..setFloat(4, g.point.dx)
      ..setFloat(5, g.point.dy)
      ..setFloat(6, g.direction.dx)
      ..setFloat(7, g.direction.dy)
      ..setFloat(8, g.radius)
      ..setFloat(9, paper.r)
      ..setFloat(10, paper.g)
      ..setFloat(11, paper.b)
      ..setFloat(12, paper.a)
      ..setFloat(13, dark ? .5 : .3)
      ..setImageSampler(0, image);
    // La solapa puede salir un poco por arriba o por abajo.
    final rect = (offset & size).inflate(size.shortestSide * .3);
    context.canvas.drawRect(rect, Paint()..shader = shader);
    shader.dispose();
  }

  @override
  bool shouldRepaint(_CurlPainter oldPainter) => true;
}

/// Línea de doblez para una hoja de [size] que ya pasó [turned] (0 plana,
/// 1 fuera), tomada a la altura [grabY] y con el dedo en [fingerY]
/// (fracciones del alto).
///
/// Como en Play Books: tomada por arriba o por abajo se levanta esa
/// esquina, que sigue al dedo; por el medio se dobla recta.
@visibleForTesting
({Offset point, Offset direction, double radius}) curlGeometry({
  required Size size,
  required double turned,
  required double grabY,
  required double fingerY,
}) {
  final w = size.width;
  final h = size.height;
  final radius = (w * .07).clamp(18.0, 64.0).toDouble();
  final cornerY = grabY < .3
      ? 0.0
      : grabY > .7
      ? h
      : fingerY * h;
  // El dedo lleva la esquina desde el borde derecho hasta más allá del
  // izquierdo (con el cilindro, la hoja sale entera).
  final fingerX = w - turned * (2 * w + 4 * radius);
  final dx = w - fingerX;
  final dy = (cornerY - fingerY * h).clamp(-dx * .7, dx * .7).toDouble();
  final direction = dx < 1e-3
      ? const Offset(1, 0)
      : Offset(dx, dy) / Offset(dx, dy).distance;
  // La línea de doblez pasa a medio camino entre la esquina y el dedo.
  final point = Offset(w, cornerY) - Offset(dx, dy) / 2;
  return (point: point, direction: direction, radius: radius);
}
