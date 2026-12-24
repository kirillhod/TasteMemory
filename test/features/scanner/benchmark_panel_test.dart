import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mytaste/features/scanner/application/scanner_providers.dart';
import 'package:mytaste/features/scanner/domain/scan_code.dart';
import 'package:mytaste/features/scanner/presentation/widgets/benchmark_panel.dart';
import 'package:mytaste/l10n/generated/app_localizations.dart';

void main() {
  Future<ProviderContainer> pumpPanel(
    WidgetTester tester, {
    VoidCallback? onClose,
  }) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: BenchmarkPanel(onClose: onClose ?? () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('idle state shows target, progress and the start button', (
    WidgetTester tester,
  ) async {
    await pumpPanel(tester);

    expect(find.text('Замер корзины · 50 позиций'), findsOneWidget);
    expect(find.text('Оценено 0 из 50'), findsOneWidget);
    expect(find.textContaining('Наведите камеру на штрихкод товара'), findsOneWidget);
    expect(find.text('Начать позицию 1'), findsOneWidget);
  });

  testWidgets('hit and miss flow ends with an honest summary', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpPanel(tester);

    // Position 1: aimed, decoded by the camera.
    await tester.tap(find.text('Начать позицию 1'));
    await tester.pump();
    expect(find.text('Идёт позиция 1…'), findsOneWidget);
    expect(find.textContaining('Прошло:'), findsOneWidget);
    final String elapsedBefore = tester
        .widget<Text>(find.textContaining('Прошло:'))
        .data!;

    // The live timer repaints while aiming.
    await tester.pump(const Duration(milliseconds: 250));
    final String elapsedAfter = tester
        .widget<Text>(find.textContaining('Прошло:'))
        .data!;
    expect(elapsedAfter, isNot(elapsedBefore));

    container
        .read(basketProvider.notifier)
        .recordCameraDecode(
          ScannedCode(
            value: '4607034110019',
            format: BarcodeFormat.ean13,
            capturedAt: DateTime.now(),
          ),
        );
    await tester.pump();
    expect(find.textContaining('✓ Позиция 1: распознано за'), findsOneWidget);
    expect(find.text('Начать позицию 2'), findsOneWidget);
    expect(find.text('Оценено 1 из 50'), findsOneWidget);

    // Position 2: not recognised.
    await tester.tap(find.text('Начать позицию 2'));
    await tester.pump();
    expect(find.text('Идёт позиция 2…'), findsOneWidget);
    await tester.tap(find.text('Не распознано'));
    await tester.pump();
    expect(find.text('✗ Позиция 2: не распознано'), findsOneWidget);
    expect(find.text('Оценено 2 из 50'), findsOneWidget);

    // Finish early: 1 of 2 recognised, misses listed.
    await tester.tap(find.text('Завершить'));
    await tester.pump();
    expect(find.text('Итоги замера'), findsOneWidget);
    expect(find.textContaining('1 из 2'), findsOneWidget);
    expect(find.textContaining('Время до декода, мс'), findsOneWidget);
    expect(find.textContaining('Не распознаны позиции: 2'), findsOneWidget);
    expect(find.text('Скопировать отчёт'), findsOneWidget);

    // New run resets to idle.
    await tester.tap(find.text('Новый замер'));
    await tester.pump();
    expect(find.text('Оценено 0 из 50'), findsOneWidget);
    expect(find.text('Начать позицию 1'), findsOneWidget);
  });

  testWidgets('finishing a run with only misses shows no latency stats', (
    WidgetTester tester,
  ) async {
    await pumpPanel(tester);

    await tester.tap(find.text('Начать позицию 1'));
    await tester.pump();
    await tester.tap(find.text('Не распознано'));
    await tester.pump();
    await tester.tap(find.text('Завершить'));
    await tester.pump();

    expect(find.text('Итоги замера'), findsOneWidget);
    expect(find.textContaining('0 из 1'), findsOneWidget);
    expect(
      find.text('Нет успешных распознаваний — статистика времени недоступна.'),
      findsOneWidget,
    );
    expect(find.textContaining('Время до декода, мс'), findsNothing);
  });

  testWidgets('close button calls onClose', (WidgetTester tester) async {
    var closed = 0;
    await pumpPanel(tester, onClose: () => closed++);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(closed, 1);
  });
}
