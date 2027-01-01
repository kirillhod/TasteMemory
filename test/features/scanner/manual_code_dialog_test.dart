import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/barcode/code_resolver.dart';
import 'package:tastememory/core/gtin/gtin.dart';
import 'package:tastememory/features/scanner/presentation/widgets/manual_code_dialog.dart';
import 'package:tastememory/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pumpHost(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: _DialogHost(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
  }

  FilledButton applyButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Применить'));

  testWidgets('dialog opens with disabled apply button', (WidgetTester tester) async {
    await pumpHost(tester);

    expect(find.text('Ввод кода вручную'), findsOneWidget);
    expect(find.text('8–14 цифр штрихкода'), findsOneWidget);
    expect(applyButton(tester).onPressed, isNull);
  });

  testWidgets('validates length and check digit live, then returns GTIN-14', (
    WidgetTester tester,
  ) async {
    await pumpHost(tester);

    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump();
    expect(find.text('Нужно 8, 12, 13 или 14 цифр'), findsOneWidget);
    expect(applyButton(tester).onPressed, isNull);

    // EAN-8 shaped, but the check digit is wrong (96385074 is the valid one).
    await tester.enterText(find.byType(TextField), '96385075');
    await tester.pump();
    expect(find.text('Неверная контрольная цифра'), findsOneWidget);
    expect(applyButton(tester).onPressed, isNull);

    // Valid EAN-13 (Coca-Cola).
    await tester.enterText(find.byType(TextField), '5449000000996');
    await tester.pump();
    expect(
      find.text('Контрольная цифра верна · GTIN-14: 05449000000996'),
      findsOneWidget,
    );
    expect(applyButton(tester).onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'Применить'));
    await tester.pumpAndSettle();

    expect(find.text('Ввод кода вручную'), findsNothing);
    expect(find.text('Результат: 05449000000996'), findsOneWidget);
  });

  testWidgets('weight EAN-13 keeps its raw 13-digit form for classification', (
    WidgetTester tester,
  ) async {
    await pumpHost(tester);
    await tester.enterText(find.byType(TextField), '2010003007911');
    await tester.pump();
    expect(applyButton(tester).onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Применить'));
    await tester.pumpAndSettle();
    // The helper shows the padded GTIN-14; the host also receives the raw
    // 13-digit input needed to classify the weight code.
    expect(find.text('Результат: 02010003007911'), findsOneWidget);
    expect(find.text('Ввод: 2010003007911'), findsOneWidget);
  });

  test('weight EAN-13 entry exposes raw digits for WeightProductCode classification', () async {
    // Mirrors _enterCode: the typed digits, not the zero-padded GTIN-14, are
    // resolved so the key matches a camera scan of the same label.
    final ResolvedCode code = resolveBarcode(rawValue: '2010003007911', format: null);
    expect(code, isA<WeightProductCode>());
    expect((code as WeightProductCode).code, '2010003007911');
    final ResolvedCode padded = resolveBarcode(
      rawValue: normalizeToGtin14('2010003007911'),
      format: null,
    );
    expect((padded as GtinProductCode).gtin14, '02010003007911');
  });

  testWidgets('non-digit characters are filtered out', (WidgetTester tester) async {
    await pumpHost(tester);

    await tester.enterText(find.byType(TextField), '9638-5074');
    await tester.pump();

    final TextField field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, '96385074');
    expect(
      find.text('Контрольная цифра верна · GTIN-14: 00000096385074'),
      findsOneWidget,
    );
  });

  testWidgets('cancel returns null and leaves the result untouched', (
    WidgetTester tester,
  ) async {
    await pumpHost(tester);

    await tester.enterText(find.byType(TextField), '5449000000996');
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, 'Отмена'));
    await tester.pumpAndSettle();

    expect(find.text('Ввод кода вручную'), findsNothing);
    expect(find.text('Результат: —'), findsOneWidget);
  });
}

class _DialogHost extends StatefulWidget {
  const _DialogHost();

  @override
  State<_DialogHost> createState() => _DialogHostState();
}

class _DialogHostState extends State<_DialogHost> {
  String? _result;
  String? _input;

  Future<void> _open() async {
    final ManualCodeEntry? entry = await showManualCodeDialog(context);
    if (mounted) {
      setState(() {
        _result = entry?.gtin14;
        _input = entry?.raw;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FilledButton(onPressed: _open, child: const Text('Открыть')),
            Text('Результат: ${_result ?? '—'}'),
            Text('Ввод: ${_input ?? '—'}'),
          ],
        ),
      ),
    );
  }
}
