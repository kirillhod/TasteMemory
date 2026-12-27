import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/features/group/family_page.dart';
import 'package:tastememory/features/shopping/presentation/shopping_lists_page.dart';
import 'package:tastememory/features/try_queue/try_queue_page.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('Try tab shows a spinner instead of an empty queue while pending', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    final Completer<List<TryEntry>> pending = Completer<List<TryEntry>>();

    await tester.pumpWidget(
      wrapApp(
        h,
        const TryQueuePage(),
        overrides: [
          tryItemsProvider.overrideWith((Ref ref) => pending.future.asStream()),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Очередь пуста'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('Try tab shows a localized error with Retry on stream failure', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(
      wrapApp(
        h,
        const TryQueuePage(),
        overrides: [
          tryItemsProvider.overrideWith(
            (Ref ref) => Stream<List<TryEntry>>.error(StateError('db down')),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Не удалось загрузить данные'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.textContaining('db down'), findsNothing);
    expect(find.text('Очередь пуста'), findsNothing);

    await tester.tap(find.text('Повторить'));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Не удалось загрузить данные'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('Shopping lists tab shows an error with Retry instead of an empty state', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(
      wrapApp(
        h,
        const ShoppingListsPage(),
        overrides: [
          shoppingListsProvider.overrideWith(
            (Ref ref) => Stream<List<ShoppingList>>.error(StateError('db down')),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Не удалось загрузить данные'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.textContaining('db down'), findsNothing);
    expect(find.text('Списков пока нет'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('Group tab waits for settings before deciding there is no group', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    final Completer<Map<String, String>> pending = Completer<Map<String, String>>();

    await tester.pumpWidget(
      wrapApp(
        h,
        const FamilyPage(),
        overrides: [
          settingsProvider.overrideWith((Ref ref) => pending.future.asStream()),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Групповая база'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('Group tab shows an error with Retry when group data fails', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true);
    await h.repo.createGroup(name: 'Семья');

    await tester.pumpWidget(
      wrapApp(
        h,
        const FamilyPage(),
        overrides: [
          authorsProvider.overrideWith(
            (Ref ref) => Stream<List<AuthorProfile>>.error(StateError('db down')),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Не удалось загрузить данные'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.textContaining('db down'), findsNothing);

    await unmountApp(tester);
  });

  testWidgets('Product card shows an error with Retry instead of an endless spinner', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);

    await tester.pumpWidget(
      wrapApp(
        h,
        const ProductCardScreen(productRef: '04605825007430'),
        overrides: [
          productsProvider.overrideWith(
            (Ref ref) => Stream<List<Product>>.error(StateError('db down')),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(find.text('Не удалось загрузить данные'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.textContaining('db down'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await unmountApp(tester);
  });
}
