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
/// El texto se puede seleccionar (copiar / compartir con [contextMenu]).
class HymnLyricsCard extends StatelessWidget {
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

  /// Si una tarjeta de [width] dp muestra la letra en dos columnas: solo
  /// en horizontal y si cada columna tiene unos 17 em de [fontSize] (ya
  /// escalado): una línea típica del himnario cabe sin partirse.
  static bool twoColumns(HymnLayout layout, double width, double fontSize) {
    if (layout != HymnLayout.tabletLandscape) return false;
    final column = (width - _cardPadding - _columnGap) / 2;
    return column >= fontSize * 17;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final lyrics = GlassTypography.lyrics(
      layout,
      tokens.textPrimary,
      userFontSize: userFontSize,
    );
    final fontSize = lyrics.fontSize ?? 19;
    final scaled = MediaQuery.textScalerOf(context).scale(fontSize);
    final authors = authorsLine(author);
    final stanzas = parseStanzas(content);

    List<Widget> column(Iterable<Stanza> items) => [
      for (final stanza in items) ...[
        _StanzaView(stanza: stanza, style: lyrics),
        SizedBox(height: fontSize * 1.1),
      ],
    ];

    return LyricsCard(
      tablet: layout != HymnLayout.phone,
      child: SelectionArea(
        onSelectionChanged: (content) =>
            onSelectionChanged?.call(content?.plainText),
        contextMenuBuilder: contextMenu,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final split =
                twoColumns(layout, constraints.maxWidth + _cardPadding, scaled)
                ? splitStanzas(stanzas)
                : stanzas.length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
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
                  title,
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
                if (split >= stanzas.length)
                  ...column(stanzas)
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: column(stanzas.take(split)),
                        ),
                      ),
                      const SizedBox(width: _columnGap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: column(stanzas.skip(split)),
                        ),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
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
