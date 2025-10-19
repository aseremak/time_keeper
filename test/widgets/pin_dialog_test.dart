import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/widgets/pin_dialog.dart';

void main() {
  group('PinDialog', () {
    const correctPin = '12345';

    testWidgets('should display title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      expect(find.text('Wprowadź PIN'), findsOneWidget);
    });

    testWidgets('should display pin dots', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      // Should have 5 dots (length of pin)
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(Row),
          matching: find.byType(Container),
        ),
      );

      final dots = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration) {
          return decoration.shape == BoxShape.circle;
        }
        return false;
      });

      expect(dots.length, 5);
    });

    testWidgets('should display number buttons 0-9',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      for (int i = 0; i <= 9; i++) {
        expect(find.text(i.toString()), findsOneWidget);
      }
    });

    testWidgets('should display backspace button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      expect(find.byIcon(Icons.backspace), findsOneWidget);
    });

    testWidgets('should display cancel button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      expect(find.text('Anuluj'), findsOneWidget);
    });

    testWidgets('should fill dots when numbers are entered',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      // Initially all dots should be grey
      await tester.pump();

      // Tap number 1
      await tester.tap(find.text('1'));
      await tester.pump();

      // Verify first dot is filled (blue)
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(Row),
          matching: find.byType(Container),
        ),
      );

      final dots = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration) {
          return decoration.shape == BoxShape.circle;
        }
        return false;
      }).toList();

      final firstDot = dots[0].decoration as BoxDecoration;
      expect(firstDot.color, Colors.blue);
    });

    testWidgets('should remove digit when backspace is pressed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      // Enter a number
      await tester.tap(find.text('1'));
      await tester.pump();

      // Tap backspace
      await tester.tap(find.byIcon(Icons.backspace));
      await tester.pump();

      // All dots should be grey again
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(Row),
          matching: find.byType(Container),
        ),
      );

      final dots = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration) {
          return decoration.shape == BoxShape.circle;
        }
        return false;
      }).toList();

      for (final dot in dots) {
        final decoration = dot.decoration as BoxDecoration;
        expect(decoration.color, isNot(Colors.blue));
      }
    });

    testWidgets('should return false when cancel is pressed',
        (WidgetTester tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<bool>(
                    context: context,
                    builder: (context) => const PinDialog(correctPin: correctPin),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();

      expect(result, false);
    });

    testWidgets('should return true when correct PIN is entered',
        (WidgetTester tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<bool>(
                    context: context,
                    builder: (context) => const PinDialog(correctPin: correctPin),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Enter correct PIN: 12345
      await tester.tap(find.text('1'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.tap(find.text('4'));
      await tester.pump();
      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();

      expect(result, true);
    });

    testWidgets('should return false when incorrect PIN is entered',
        (WidgetTester tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<bool>(
                    context: context,
                    builder: (context) => const PinDialog(correctPin: correctPin),
                  );
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Enter incorrect PIN: 54321
      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text('4'));
      await tester.pump();
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(result, false);
    });

    testWidgets('should not accept more than 5 digits',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PinDialog(correctPin: correctPin),
          ),
        ),
      );

      // Try to enter 6 digits
      for (int i = 1; i <= 6; i++) {
        await tester.tap(find.text('1'), warnIfMissed: false);
        await tester.pump();
      }

      // Verify only 5 dots are filled
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(Row),
          matching: find.byType(Container),
        ),
      );

      final dots = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration) {
          return decoration.shape == BoxShape.circle;
        }
        return false;
      }).toList();

      int filledDots = 0;
      for (final dot in dots) {
        final decoration = dot.decoration as BoxDecoration;
        if (decoration.color == Colors.blue) {
          filledDots++;
        }
      }

      expect(filledDots, 5);
    });
  });
}
