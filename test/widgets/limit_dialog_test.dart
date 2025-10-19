import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/widgets/limit_dialog.dart';

void main() {
  group('LimitDialog', () {
    testWidgets('should display app name in title',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LimitDialog(
              appName: 'Test App',
              initialLimit: null,
              onRemoveLimit: () async {},
            ),
          ),
        ),
      );

      expect(find.text('Ustaw limit dla Test App'), findsOneWidget);
    });

    testWidgets('should pre-fill text field with initial limit',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LimitDialog(
              appName: 'Test App',
              initialLimit: 60,
              onRemoveLimit: () async {},
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, '60');
    });

    testWidgets('should have empty text field when initialLimit is null',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LimitDialog(
              appName: 'Test App',
              initialLimit: null,
              onRemoveLimit: () async {},
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, '');
    });

    testWidgets('should have three action buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LimitDialog(
              appName: 'Test App',
              initialLimit: null,
              onRemoveLimit: () async {},
            ),
          ),
        ),
      );

      expect(find.text('Anuluj'), findsOneWidget);
      expect(find.text('Usuń limit'), findsOneWidget);
      expect(find.text('Zapisz'), findsOneWidget);
    });

    testWidgets('should close dialog when Anuluj is pressed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => LimitDialog(
                      appName: 'Test App',
                      initialLimit: null,
                      onRemoveLimit: () async {},
                    ),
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

      expect(find.text('Ustaw limit dla Test App'), findsOneWidget);

      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();

      expect(find.text('Ustaw limit dla Test App'), findsNothing);
    });

    testWidgets('should return limit value when Zapisz is pressed',
        (WidgetTester tester) async {
      int? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<int>(
                    context: context,
                    builder: (context) => LimitDialog(
                      appName: 'Test App',
                      initialLimit: null,
                      onRemoveLimit: () async {},
                    ),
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

      await tester.enterText(find.byType(TextField), '120');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();

      expect(result, 120);
    });

    testWidgets('should not close when invalid value is entered',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => LimitDialog(
                      appName: 'Test App',
                      initialLimit: null,
                      onRemoveLimit: () async {},
                    ),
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

      await tester.enterText(find.byType(TextField), 'invalid');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();

      expect(find.text('Ustaw limit dla Test App'), findsOneWidget);
    });

    testWidgets('should not close when zero or negative value is entered',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => LimitDialog(
                      appName: 'Test App',
                      initialLimit: null,
                      onRemoveLimit: () async {},
                    ),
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

      await tester.enterText(find.byType(TextField), '0');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();

      expect(find.text('Ustaw limit dla Test App'), findsOneWidget);
    });

    testWidgets('should call onRemoveLimit and return -1 when Usuń limit is pressed',
        (WidgetTester tester) async {
      bool onRemoveLimitCalled = false;
      int? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<int>(
                    context: context,
                    builder: (context) => LimitDialog(
                      appName: 'Test App',
                      initialLimit: 60,
                      onRemoveLimit: () async {
                        onRemoveLimitCalled = true;
                      },
                    ),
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

      await tester.tap(find.text('Usuń limit'));
      await tester.pumpAndSettle();

      expect(onRemoveLimitCalled, true);
      expect(result, -1);
    });

    testWidgets('should have numeric keyboard type',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LimitDialog(
              appName: 'Test App',
              initialLimit: null,
              onRemoveLimit: () async {},
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.keyboardType, TextInputType.number);
    });

    testWidgets('should autofocus text field', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LimitDialog(
              appName: 'Test App',
              initialLimit: null,
              onRemoveLimit: () async {},
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.autofocus, true);
    });
  });
}
