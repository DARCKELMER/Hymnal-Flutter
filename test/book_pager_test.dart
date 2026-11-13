import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hymnal_app/widgets/book_pager.dart';

void main() {
  late BookPagerController controller;
  late List<int> changes;

  Future<void> pump(
    WidgetTester tester, {
    int initial = 1,
    BookTurnStyle style = BookTurnStyle.curl,
    VoidCallback? onTurn,
  }) async {
    controller = BookPagerController(initialIndex: initial);
    changes = [];
    await tester.pumpWidget(
      MaterialApp(
        home: BookPager(
          controller: controller,
          style: style,
          onTurn: onTurn,
          itemCount: 3,
          onPageChanged: changes.add,
          itemBuilder: (context, i) => ColoredBox(
            color: Colors.white,
            // Letra que se desplaza en vertical, como en el himno.
            child: ListView(
              children: [
                for (var l = 0; l < 40; l++) Text('Página $i, renglón $l'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('un deslizamiento corto pasa a la siguiente', (tester) async {
    await pump(tester);
    // 25 % del ancho (800 dp), lento.
    await tester.timedDrag(
      find.byType(BookPager),
      const Offset(-200, 0),
      const Duration(milliseconds: 800),
    );
    await tester.pumpAndSettle();
    expect(controller.index, 2);
    expect(changes, [2]);
    expect(find.text('Página 2, renglón 0'), findsOneWidget);
  });

  testWidgets('un arrastre muy corto vuelve a su lugar', (tester) async {
    await pump(tester);
    await tester.timedDrag(
      find.byType(BookPager),
      const Offset(-60, 0),
      const Duration(milliseconds: 800),
    );
    await tester.pumpAndSettle();
    expect(controller.index, 1);
    expect(changes, isEmpty);
  });

  testWidgets('un gesto algo diagonal pasa de página', (tester) async {
    await pump(tester);
    await tester.timedDrag(
      find.byType(BookPager),
      const Offset(-220, 120),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(controller.index, 2);
  });

  testWidgets('hacia atrás y con las flechas', (tester) async {
    await pump(tester);
    await tester.fling(find.byType(BookPager), const Offset(150, 0), 800);
    await tester.pumpAndSettle();
    expect(controller.index, 0);

    // No hay anterior a la primera.
    controller.turn(-1);
    await tester.pumpAndSettle();
    expect(controller.index, 0);

    controller.turn(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    // A mitad del giro se ven las dos páginas.
    expect(find.text('Página 0, renglón 0'), findsOneWidget);
    expect(find.text('Página 1, renglón 0'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(controller.index, 1);
    expect(changes, [0, 1]);
  });

  testWidgets('la última no pasa más allá', (tester) async {
    await pump(tester, initial: 2);
    await tester.fling(find.byType(BookPager), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(controller.index, 2);
    expect(changes, isEmpty);
  });

  testWidgets('tocar el borde derecho o izquierdo pasa la hoja', (
    tester,
  ) async {
    var turns = 0;
    await pump(tester, onTurn: () => turns++);
    await tester.tapAt(const Offset(780, 300));
    await tester.pumpAndSettle();
    expect(controller.index, 2);
    await tester.tapAt(const Offset(20, 300));
    await tester.pumpAndSettle();
    expect(controller.index, 1);
    // Un toque en el centro no pasa.
    await tester.tapAt(const Offset(400, 300));
    await tester.pumpAndSettle();
    expect(controller.index, 1);
    expect(turns, 2);
  });

  for (final style in BookTurnStyle.values) {
    testWidgets('estilo ${style.name}: pasa y vuelve sin errores', (
      tester,
    ) async {
      await pump(tester, style: style);
      await tester.timedDrag(
        find.byType(BookPager),
        const Offset(-300, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(controller.index, 2);
      await tester.timedDrag(
        find.byType(BookPager),
        const Offset(300, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(controller.index, 1);
      expect(tester.takeException(), isNull);
    });
  }

  test('ajuste guardado → estilo', () {
    expect(BookTurnStyle.parse('turn'), BookTurnStyle.turn);
    expect(BookTurnStyle.parse('slide'), BookTurnStyle.slide);
    expect(BookTurnStyle.parse('curl'), BookTurnStyle.curl);
    expect(BookTurnStyle.parse('???'), BookTurnStyle.curl);
  });

  group('Doblez', () {
    const size = Size(400, 600);

    test('quieta: la línea está en el borde derecho', () {
      final g = curlGeometry(size: size, turned: 0, grabY: .5, fingerY: .5);
      expect(g.point.dx, 400);
      expect(g.direction, const Offset(1, 0));
    });

    test('por el medio se dobla recta', () {
      final g = curlGeometry(size: size, turned: .4, grabY: .5, fingerY: .5);
      expect(g.direction.dy, 0);
      expect(g.point.dx, lessThan(400));
    });

    test('por abajo se levanta la esquina inferior', () {
      final g = curlGeometry(size: size, turned: .3, grabY: .9, fingerY: .7);
      // La normal apunta hacia la esquina de abajo a la derecha.
      expect(g.direction.dx, greaterThan(0));
      expect(g.direction.dy, greaterThan(0));
    });

    test('al final la hoja salió entera', () {
      final g = curlGeometry(size: size, turned: 1, grabY: .5, fingerY: .5);
      // Todo punto de la hoja queda más allá del cilindro.
      expect(g.point.dx + g.radius, lessThan(0));
    });
  });
}
