import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hymnal_app/widgets/book_pager.dart';

void main() {
  late BookPagerController controller;
  late List<int> changes;

  Future<void> pump(WidgetTester tester, {int initial = 1}) async {
    controller = BookPagerController(initialIndex: initial);
    changes = [];
    await tester.pumpWidget(
      MaterialApp(
        home: BookPager(
          controller: controller,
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
}
