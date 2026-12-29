import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/group/group_page.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/try_queue/try_queue_page.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';
import 'package:tastememory/l10n/generated/app_localizations.dart';

import '../support/test_harness.dart';

/// Text-scale x width x locale x theme matrix (UI audit P2 finding 20):
/// every combination renders the main screens without layout overflow, with
/// the requested locale and brightness applied.
void main() {
  setUpTestHarness();

  const List<double> scales = <double>[1.0, 1.5, 2.0];
  const List<double> widths = <double>[360, 412];
  const List<Locale> locales = <Locale>[Locale('ru'), Locale('en')];
  const List<ThemeMode> modes = <ThemeMode>[ThemeMode.light, ThemeMode.dark];

  for (final double scale in scales) {
    for (final double width in widths) {
      for (final Locale locale in locales) {
        for (final ThemeMode mode in modes) {
          final String name =
              '${width.toInt()}dp ${scale}x ${locale.languageCode} '
              '${mode == ThemeMode.dark ? 'dark' : 'light'}';
          testWidgets('layout matrix: $name', (WidgetTester tester) async {
            tester.view.physicalSize = Size(width, 1600);
            tester.view.devicePixelRatio = 1.0;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

            final TestHarness h = TestHarness();
            addTearDown(h.close);
            await h.onboard(withFamily: true, name: 'Tester');
            await h.repo.createGroup(name: 'Family');
            final Product product = await h.repo.createManualProduct(
              name: 'Milk',
            );
            await h.repo.putVerdict(
              productRef: product.ref,
              space: Space.group,
              value: VerdictValue.buy,
              stars: 4,
              note: 'Fresh',
            );
            await h.repo.addTryItem(product.ref);
            final ShoppingList list = await h.repo.createShoppingList(
              name: 'Shop',
            );
            await h.repo.addShoppingItem(
              listId: list.id,
              productRef: product.ref,
              qtyNeeded: 2,
              unit: 'kg',
            );

            final AppLocalizations l10n = await AppLocalizations.delegate.load(
              locale,
            );
            final Brightness expectedBrightness = mode == ThemeMode.dark
                ? Brightness.dark
                : Brightness.light;

            Future<void> checkScreen(Widget screen, {String? visibleText}) async {
              await tester.pumpWidget(
                wrapApp(
                  h,
                  screen,
                  locale: locale,
                  themeMode: mode,
                ),
              );
              await settleDatabase(tester);
              expect(tester.takeException(), isNull, reason: '$name: $screen');
              final BuildContext context = tester.element(
                find.byType(Scaffold).first,
              );
              expect(
                Theme.of(context).brightness,
                expectedBrightness,
                reason: '$name: theme',
              );
              expect(
                MediaQuery.textScalerOf(context).scale(100),
                closeTo(100 * scale, 0.1),
                reason: '$name: text scale',
              );
              if (visibleText != null) {
                expect(
                  find.text(visibleText),
                  findsWidgets,
                  reason: '$name: "$visibleText"',
                );
              }
              await unmountApp(tester);
            }

            await checkScreen(
              const CatalogPage(),
              visibleText: '${l10n.filterAll} · 1',
            );
            await checkScreen(
              ProductCardScreen(productRef: product.ref),
              visibleText: l10n.cardMyVerdict,
            );
            await checkScreen(const TryQueuePage());
            await checkScreen(
              ShoppingListScreen(listId: list.id),
              visibleText: 'Milk',
            );
            await checkScreen(const SettingsScreen(), visibleText: l10n.settingsTitle);
            await checkScreen(const GroupPage());
          });
        }
      }
    }
  }
}
