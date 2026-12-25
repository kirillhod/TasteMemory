import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/ui/product_photo_viewer.dart';
import 'package:tastememory/core/ui/product_thumb.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

const String _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

void main() {
  setUpTestHarness();

  testWidgets('tapping the product thumbnail opens the full-screen photo viewer', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    final Directory dir = Directory.systemTemp.createTempSync('tm_viewer_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final File photo = File('${dir.path}/photo.png')
      ..writeAsBytesSync(base64Decode(_pngBase64));
    await h.onboard(withFamily: false);
    final Product product = await h.repo.createManualProduct(
      name: 'Сыр',
      photoPath: photo.path,
    );
    expect(productHasPhoto(product), isTrue);

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: product.ref)));
    await settleDatabase(tester);
    expect(find.byTooltip('Открыть фото'), findsOneWidget);

    await tester.tap(find.byType(ProductThumb).first);
    await tester.pumpAndSettle();
    expect(find.byType(ProductPhotoViewer), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProductPhotoViewer), findsNothing);
    await unmountApp(tester);
  });

  testWidgets('a product without a photo does not open the viewer', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Product product = await h.repo.createManualProduct(name: 'Хлеб');
    expect(productHasPhoto(product), isFalse);

    await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: product.ref)));
    await settleDatabase(tester);
    expect(find.byTooltip('Открыть фото'), findsNothing);
    await tester.tap(find.byType(ProductThumb).first);
    await tester.pumpAndSettle();
    expect(find.byType(ProductPhotoViewer), findsNothing);
    await unmountApp(tester);
  });
}
