import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mytaste/features/scanner/application/scanner_providers.dart';
import 'package:mytaste/features/scanner/domain/scan_code.dart';
import 'package:mytaste/features/scanner/presentation/widgets/scan_status_panel.dart';
import 'package:mytaste/l10n/generated/app_localizations.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: ThemeData(brightness: Brightness.dark),
      locale: const Locale('ru'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets('shows last scan card, counters, timing chips and zoom', (
    WidgetTester tester,
  ) async {
    var enterTapped = 0;
    var benchmarkTapped = 0;

    await tester.pumpWidget(
      wrap(
        ScanStatusPanel(
          session: ScanSessionState(
            lastCode: ScannedCode.manual(
              value: '05449000000996',
              capturedAt: DateTime(2026, 12, 24),
            ),
            acceptedCount: 2,
            suppressedCount: 3,
          ),
          metrics: const CameraMetrics(
            phase: CameraWarmupPhase.ready,
            dartWarmupMs: 900,
            processWarmupMs: 1200,
            cameraToFirstDecodeMs: 350,
            processToFirstDecodeMs: 1550,
            firstCode: '05449000000996',
          ),
          torchOn: false,
          zoomScale: 0.25,
          onToggleTorch: () {},
          onZoomChanged: (_) {},
          onEnterCode: () => enterTapped++,
          onOpenBenchmark: () => benchmarkTapped++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('05449000000996'), findsOneWidget);
    expect(find.text('Последний скан · Ввод вручную'), findsOneWidget);
    expect(find.text('Принято сканов: 2'), findsOneWidget);
    expect(find.text('Отсечено дублей: 3'), findsOneWidget);
    expect(find.text('Камера → первый декод: 350 мс'), findsOneWidget);
    expect(find.text('Старт приложения → первый декод: 1550 мс'), findsOneWidget);
    expect(find.text('Зум: 25%'), findsOneWidget);

    await tester.tap(find.text('Ввести код'));
    await tester.tap(find.byTooltip('Фонарик'));
    await tester.tap(find.text('Замер корзины'));
    expect(enterTapped, 1);
    expect(benchmarkTapped, 1);
  });

  testWidgets('camera decode shows its format label and hides zero duplicates', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ScanStatusPanel(
          session: ScanSessionState(
            lastCode: ScannedCode(
              value: '4607034110019',
              format: BarcodeFormat.ean13,
              capturedAt: DateTime(2026, 12, 24),
            ),
            acceptedCount: 1,
          ),
          metrics: const CameraMetrics(phase: CameraWarmupPhase.ready),
          torchOn: true,
          zoomScale: 0,
          onToggleTorch: () {},
          onZoomChanged: (_) {},
          onEnterCode: () {},
          onOpenBenchmark: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Последний скан · EAN-13'), findsOneWidget);
    expect(find.text('4607034110019'), findsOneWidget);
    expect(find.textContaining('Отсечено дублей'), findsNothing);
    expect(find.text('Первый декод: ожидание…'), findsOneWidget);
    expect(find.text('Зум: 0%'), findsOneWidget);
    expect(find.byTooltip('Выключить фонарик'), findsOneWidget);
  });

  testWidgets('without any scan shows pending first decode and no counters', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ScanStatusPanel(
          session: const ScanSessionState(),
          metrics: const CameraMetrics(),
          torchOn: false,
          zoomScale: 1,
          onToggleTorch: () {},
          onZoomChanged: (_) {},
          onEnterCode: () {},
          onOpenBenchmark: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Последний скан'), findsNothing);
    expect(find.text('Первый декод: ожидание…'), findsOneWidget);
    expect(find.textContaining('Принято сканов'), findsNothing);
    expect(find.text('Зум: 100%'), findsOneWidget);
  });
}
