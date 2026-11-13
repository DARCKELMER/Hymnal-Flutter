import 'package:flutter/material.dart';
import 'package:hymnal_app/styles/glass/glass_tokens.dart';
import 'package:hymnal_app/styles/glass/glass_typography.dart';
import 'package:hymnal_app/widgets/glass/lyrics_card.dart';

/// Una estrofa de la letra.
@immutable
class Stanza {
  const Stanza({required this.lines, this.number, this.header});

  /// Número de la estrofa ("1." en el texto), si lo tiene.
  final int? number;

  /// Encabezado sin número (p. ej. "Coro"), si lo tiene.
  final String? header;
  final List<String> lines;
}

/// Encabezados de coro en los cuatro idiomas.
final RegExp _chorusHeader = RegExp(
  r'^(coro|chorus|refrain|refr[aã]o|estribillo|припев)\s*:?$',
  caseSensitive: false,
  unicode: true,
);

/// Divide la letra en estrofas (separadas por una línea en blanco). La
/// línea "1." pasa a ser el número de la estrofa (se muestra en una
/// insignia y se quita del texto); "Coro" pasa a ser su encabezado.
List<Stanza> parseStanzas(String content) {
  final stanzas = <Stanza>[];
  for (final block in content.trim().split(RegExp(r'\n\s*\n'))) {
    final lines = block
        .split('\n')
        .map((l) => l.trimRight())
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) continue;
    final first = lines.first.trim();
    final numbered = RegExp(r'^(\d+)\.$').firstMatch(first);
    if (numbered != null) {
      stanzas.add(
        Stanza(number: int.parse(numbered[1]!), lines: lines.sublist(1)),
      );
    } else if (_chorusHeader.hasMatch(first)) {
      stanzas.add(Stanza(header: first, lines: lines.sublist(1)));
    } else {
      stanzas.add(Stanza(lines: lines));
    }
  }
  return stanzas;
}

/// Autores en una línea ("Letra: … · Música: …").
String? authorsLine(String? author) {
  final parts = (author ?? '')
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  return parts.isEmpty ? null : parts.join(' · ');
}

/// Reparte [stanzas] en dos columnas en orden (la primera baja y sigue
/// en la segunda, como en un himnario impreso), lo más parejas posible en
/// número de líneas. Devuelve el índice donde empieza la segunda columna.
int splitStanzas(List<Stanza> stanzas) {
  int weight(Stanza s) => s.lines.length + (s.header != null ? 1 : 0) + 1;
  final total = stanzas.fold<int>(0, (sum, s) => sum + weight(s));
  var best = stanzas.length;
  var bestDiff = total;
  var left = 0;
  for (var i = 0; i < stanzas.length; i++) {
    left += weight(stanzas[i]);
    final diff = (total - 2 * left).abs();
    // Ante un empate, la primera columna queda más larga.
    if (diff < bestDiff || (diff == bestDiff && 2 * left >= total)) {
      bestDiff = diff;
      best = i + 1;
    }
  }
  return best;
}

/// Tarjeta de letra del himno (lienzo, pantalla 3): etiqueta "HIMNO 1 ·
/// ADORACIÓN Y ALABANZA" en el color de acento, título en Literata,
/// autores y estrofas con su número en un círculo fino. En horizontal,
/// si hay espacio, las estrofas van en dos columnas.
///
/// Con altura limitada, la etiqueta, el título y los autores quedan fijos
/// y las estrofas se deslizan dentro de la tarjeta, que siempre se ve
/// entera. Si queda letra abajo o arriba, se desvanece en ese borde (no
/// se ve cortada). El cristal no va dentro de la máscara del fundido:
/// ahí pierde su efecto.
/// El texto se puede seleccionar (copiar / compartir con [contextMenu]).
class HymnLyricsCard extends StatefulWidget {
  const HymnLyricsCard({
    required this.label,
    required this.title,
    required this.content,
    required this.layout,
    required this.userFontSize,
    this.author,
    this.onSelectionChanged,
    this.contextMenu,
    super.key,
  });

  final String label;
  final String title;
  final String content;
  final String? author;
  final HymnLayout layout;

  /// Tamaño de letra de Ajustes (escala solo la letra).
  final double userFontSize;
  final ValueChanged<String?>? onSelectionChanged;
  final SelectableRegionContextMenuBuilder? contextMenu;

  /// Relleno horizontal de [LyricsCard] (izquierda + derecha).
  static const double _cardPadding = 44;

  /// Separación entre las dos columnas.
  static const double _columnGap = 40;

  /// Ancho máximo de la tarjeta con dos columnas.
  static const double twoColumnMaxWidth = 1200;

  /// Altura mínima para dejar fijo el título (si no, todo se desliza).
  static const double _fixedHeaderMinHeight = 420;

  /// Alto del fundido de la letra abajo y arriba (bajo el título).
  static const double _bottomFade = 64;
  static const double _topFade = 40;

  /// Si una tarjeta de [width] dp muestra la letra en dos columnas: solo
  /// en horizontal y si cada columna tiene unos 17 em de [fontSize] (ya
  /// escalado): una línea típica del himnario cabe sin partirse.
  static bool twoColumns(HymnLayout layout, double width, double fontSize) {
    if (layout != HymnLayout.tabletLandscape) return false;
    final column = (width - _cardPadding - _columnGap) / 2;
    return column >= fontSize * 17;
  }

  @override
  State<HymnLyricsCard> createState() => _HymnLyricsCardState();
}

class _HymnLyricsCardState extends State<HymnLyricsCard> {
  /// Hay letra oculta (arriba, abajo).
  final _hidden = ValueNotifier<(bool, bool)>((false, false));

  @override
  void dispose() {
    _hidden.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return false;
    _hidden.value = (metrics.extentBefore > 1, metrics.extentAfter > 1);
    return false;
  }

  /// Degradado para [ShaderMask] (dstIn): opaco salvo [top] / [bottom]
  /// dp en cada borde. El último cuarto del fundido es del todo
  /// transparente: así el renglón que queda cortado en el borde no deja
  /// una línea visible. Con 0 no oculta nada (el árbol no cambia: así no
  /// se pierde la posición del desplazamiento).
  static Shader _fadeShader(Rect rect, {double top = 0, double bottom = 0}) {
    final h = rect.height <= 0 ? 1.0 : rect.height;
    double at(double dp) => (dp / h).clamp(0.0, .5);
    const clear = Color(0x00000000);
    const half = Color(0x73000000); // 45 %
    const solid = Color(0xFF000000);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        if (top > 0) ...[clear, clear, half],
        solid,
        solid,
        if (bottom > 0) ...[half, clear, clear],
      ],
      stops: [
        if (top > 0) ...[0, at(top * .25), at(top * .6)],
        at(top),
        1 - at(bottom),
        if (bottom > 0) ...[1 - at(bottom * .6), 1 - at(bottom * .25), 1],
      ],
    ).createShader(rect);
  }

  /// Desplazamiento con fundido arriba cuando hay letra oculta arriba.
  Widget _scroller(Widget child) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _onMetrics(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _onMetrics(n.metrics),
        child: ValueListenableBuilder<(bool, bool)>(
          valueListenable: _hidden,
          builder: (context, hidden, child) => ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => _fadeShader(
              rect,
              top: hidden.$1 ? HymnLyricsCard._topFade : 0,
              bottom: hidden.$2 ? HymnLyricsCard._bottomFade : 0,
            ),
            child: child,
          ),
          // El recorte del desplazamiento queda 2 dp dentro de la máscara:
          // en el borde exacto, el renglón cortado dejaba una línea de
          // píxeles sin enmascarar.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final layout = widget.layout;
    final tokens = GlassTokens.of(context);
    final lyrics = GlassTypography.lyrics(
      layout,
      tokens.textPrimary,
      userFontSize: widget.userFontSize,
    );
    final fontSize = lyrics.fontSize ?? 19;
    final scaled = MediaQuery.textScalerOf(context).scale(fontSize);
    final authors = authorsLine(widget.author);
    final stanzas = parseStanzas(widget.content);

    List<Widget> column(Iterable<Stanza> items) => [
      for (final stanza in items) ...[
        _StanzaView(stanza: stanza, style: lyrics),
        SizedBox(height: fontSize * 1.1),
      ],
    ];

    final header = <Widget>[
      Text(
        widget.label.toUpperCase(),
        style: TextStyle(
          fontFamily: GlassTypography.ui,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: .6,
          color: tokens.accent,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        widget.title,
        style: GlassTypography.hymnTitle(layout, tokens.textPrimary),
      ),
      if (authors != null) ...[
        const SizedBox(height: 6),
        Text(
          authors,
          style: TextStyle(
            fontFamily: GlassTypography.ui,
            fontSize: 12,
            color: tokens.textSecondary,
          ),
        ),
      ],
      const SizedBox(height: 18),
    ];

    return LayoutBuilder(
      builder: (context, outer) {
        final bounded = outer.maxHeight.isFinite;
        // Con letra del sistema muy grande el título ocuparía la tarjeta:
        // entonces todo se desliza junto.
        final fixedHeader =
            bounded &&
            outer.maxHeight >= HymnLyricsCard._fixedHeaderMinHeight &&
            MediaQuery.textScalerOf(context).scale(10) <= 13;

        final card = LyricsCard(
          tablet: layout != HymnLayout.phone,
          child: SelectionArea(
            onSelectionChanged: (content) =>
                widget.onSelectionChanged?.call(content?.plainText),
            contextMenuBuilder: widget.contextMenu,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final split =
                    HymnLyricsCard.twoColumns(
                      layout,
                      constraints.maxWidth + HymnLyricsCard._cardPadding,
                      scaled,
                    )
                    ? splitStanzas(stanzas)
                    : stanzas.length;
                final body = split >= stanzas.length
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: column(stanzas),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: column(stanzas.take(split)),
                            ),
                          ),
                          const SizedBox(width: HymnLyricsCard._columnGap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: column(stanzas.skip(split)),
                            ),
                          ),
                        ],
                      );
                if (fixedHeader) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...header,
                      Flexible(child: _scroller(body)),
                    ],
                  );
                }
                final all = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [...header, body],
                );
                return bounded ? _scroller(all) : all;
              },
            ),
          ),
        );
        return card;
      },
    );
  }
}

class _StanzaView extends StatelessWidget {
  const _StanzaView({required this.stanza, required this.style});

  final Stanza stanza;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final number = stanza.number;
    final header = stanza.header;
    final fontSize = style.fontSize ?? 19;
    final text = _Verses(lines: stanza.lines, style: style);
    // Sin número: tal cual. El coro, con su encabezado, en cursiva y
    // sangrado.
    if (number == null) {
      if (header == null) return text;
      return Padding(
        padding: EdgeInsets.only(left: fontSize * .87),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              header,
              style: style.copyWith(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: tokens.accent,
              ),
            ),
            _Verses(
              lines: stanza.lines,
              style: style.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );
    }
    // Número sutil: círculo pequeño de contorno fino en el color de
    // acento, centrado en la altura de la primera línea.
    final scaled = MediaQuery.textScalerOf(context).scale(fontSize);
    final badge = scaled * 1.05;
    final lineHeight = scaled * (style.height ?? 1.6);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // El número no se selecciona como texto.
        SelectionContainer.disabled(
          child: Container(
            width: badge,
            height: badge,
            margin: EdgeInsets.only(
              top: (lineHeight - badge) / 2,
              right: scaled * .7,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: tokens.accent.withValues(alpha: .55),
                width: 1.2,
              ),
            ),
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: GlassTypography.ui,
                fontSize: badge * .52,
                height: 1,
                fontWeight: FontWeight.w600,
                color: tokens.accent,
              ),
            ),
          ),
        ),
        Expanded(child: text),
      ],
    );
  }
}

/// Versos de una estrofa, uno por renglón. Si un verso no cabe en el
/// ancho, su continuación va con sangría (como en un himnario impreso)
/// para que no parezca otro verso.
class _Verses extends StatelessWidget {
  const _Verses({required this.lines, required this.style});

  final List<String> lines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final indent = scaler.scale(style.fontSize ?? 19) * 1.4;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in lines)
              ..._verse(line, width, indent, scaler, direction),
          ],
        );
      },
    );
  }

  /// Un verso: entero si cabe; si no, su primer renglón y el resto
  /// sangrado.
  List<Widget> _verse(
    String line,
    double width,
    double indent,
    TextScaler scaler,
    TextDirection direction,
  ) {
    if (!width.isFinite || width <= indent) return [Text(line, style: style)];
    final painter = TextPainter(
      text: TextSpan(text: line, style: style),
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final end = painter.computeLineMetrics().length > 1
        ? painter.getLineBoundary(const TextPosition(offset: 0)).end
        : line.length;
    painter.dispose();
    final first = line.substring(0, end).trimRight();
    final rest = line.substring(end).trimLeft();
    if (rest.isEmpty || first.isEmpty) return [Text(line, style: style)];
    return [
      Text(first, style: style),
      Padding(
        padding: EdgeInsetsDirectional.only(start: indent),
        child: Text(rest, style: style),
      ),
    ];
  }
}
