import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/app.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  testWidgets('startup shows a localized error with Retry when a core stream fails', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: harnessOverrides(
          h,
          overrides: [
            productsProvider.overrideWith(
              (Ref ref) => Stream<List<Product>>.error(StateError('db down')),
            ),
          ],
        ),
        child: const TasteMemoryApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Could not load data'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('db down'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Could not load data'), findsOneWidget);

    await unmountApp(tester);
  });
}
