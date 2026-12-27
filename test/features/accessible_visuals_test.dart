import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/theme/app_theme.dart';
import 'package:tastememory/core/ui/verdict_style.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/scanner/presentation/scanner_colors.dart';
import 'package:tastememory/features/scanner/presentation/widgets/scanner_overlay.dart';
import 'package:tastememory/features/shopping/presentation/shopping_list_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

bool _hasLabel(Widget w, String label) =>
    w is Semantics && w.properties.label == label;

void main() {
  setUpTestHarness();

  group('semantic labels for colour-only and custom visuals', () {
    testWidgets('catalog row announces my verdict and family verdict counts', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      const String gtin = '04605825007430';
      await seedFamilyOpinion(
        h,
        productRef: gtin,
        productName: 'Milk',
        value: VerdictValue.buy,
        stars: 4,
      );
      await h.repo.setActiveSpace(Space.group);
      await h.repo.putVerdict(
        productRef: gtin,
        space: Space.group,
        value: VerdictValue.never,
      );

      await tester.pumpWidget(wrapApp(h, const CatalogPage()));
      await settleDatabase(tester);

      expect(find.text('Milk'), findsOneWidget);
      expect(
        find.byWidgetPredicate((Widget w) => _hasLabel(w, 'Беру: 1')),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget w) => _hasLabel(w, 'Мой вердикт: Не беру'),
        ),
        findsOneWidget,
      );
      semantics.dispose();
      await unmountApp(tester);
    });

    testWidgets('family opinion stars are announced as a rating, not symbols', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      const String gtin = '04605825007430';
      await seedFamilyOpinion(
        h,
        productRef: gtin,
        productName: 'Milk',
        value: VerdictValue.buy,
        stars: 4,
      );
      await h.repo.setActiveSpace(Space.group);
      await h.repo.putVerdict(
        productRef: gtin,
        space: Space.group,
        value: VerdictValue.buy,
      );

      await tester.pumpWidget(
        wrapApp(h, const ProductCardScreen(productRef: gtin)),
      );
      await settleDatabase(tester);

      expect(
        find.byWidgetPredicate((Widget w) => _hasLabel(w, 'Оценка 4 из 5')),
        findsWidgets,
      );
      await unmountApp(tester);
    });

    testWidgets('scanner frame exposes a localized label', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      await tester.pumpWidget(
        wrapApp(
          h,
          const Scaffold(
            body: ScannerOverlay(hint: 'Наведите камеру на штрихкод'),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (Widget w) => _hasLabel(w, 'Рамка сканирования кода'),
        ),
        findsOneWidget,
      );
      await unmountApp(tester);
    });

    testWidgets('quantity steppers in the item editor are labelled and 48dp', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final Product p = await h.repo.createManualProduct(name: 'Bananas');
      final ShoppingList list = await h.repo.createShoppingList(name: 'Shop');
      await h.repo.addShoppingItem(
        listId: list.id,
        productRef: p.ref,
        qtyNeeded: 2,
        unit: 'kg',
      );

      await tester.pumpWidget(
        wrapApp(h, ShoppingListScreen(listId: list.id)),
      );
      await settleDatabase(tester);
      await tester.tap(find.text('Bananas'));
      await tester.pumpAndSettle();

      // Two steppers: needed quantity and taken quantity.
      final Finder minus = find.byTooltip('Уменьшить количество');
      final Finder plus = find.byTooltip('Увеличить количество');
      expect(minus, findsNWidgets(2));
      expect(plus, findsNWidgets(2));
      for (final Element element in minus.evaluate()) {
        final Finder button = find.ancestor(
          of: find.byWidget(element.widget),
          matching: find.byType(IconButton),
        );
        expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      }
      semantics.dispose();
      await unmountApp(tester);
    });
  });

  group('WCAG AA contrast of semantic tokens', () {
    test('verdict colours keep white text readable in both themes', () {
      for (final VerdictValue value in VerdictValue.values) {
        expect(
          _contrast(verdictColor(value), Colors.white),
          greaterThanOrEqualTo(4.5),
          reason: '$value on white',
        );
      }
    });

    test('warning, star and success colours pass AA on theme surfaces', () {
      final ColorScheme light = AppTheme.light().colorScheme;
      final ColorScheme dark = AppTheme.dark().colorScheme;
      for (final Color color in <Color>[
        AppSemanticColors.warningFor(Brightness.light),
        AppSemanticColors.starFor(Brightness.light),
        AppSemanticColors.successFor(Brightness.light),
      ]) {
        expect(
          _contrast(color, light.surface),
          greaterThanOrEqualTo(4.5),
          reason: '$color on light surface',
        );
      }
      for (final Color color in <Color>[
        AppSemanticColors.warningFor(Brightness.dark),
        AppSemanticColors.starFor(Brightness.dark),
        AppSemanticColors.successFor(Brightness.dark),
      ]) {
        expect(
          _contrast(color, dark.surface),
          greaterThanOrEqualTo(4.5),
          reason: '$color on dark surface',
        );
      }
      for (final AppAccent accent in AppAccent.values) {
        final ColorScheme scheme = AppTheme.light(accent: accent).colorScheme;
        expect(
          _contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
          reason: 'onPrimary on primary for $accent',
        );
        final ColorScheme darkScheme = AppTheme.dark(accent: accent).colorScheme;
        expect(
          _contrast(darkScheme.onPrimary, darkScheme.primary),
          greaterThanOrEqualTo(4.5),
          reason: 'dark onPrimary on primary for $accent',
        );
      }
    });

    test('scanner overlay tokens stay readable on the dark camera surface', () {
      final Color mutedOnBlack = Color.alphaBlend(
        ScannerColors.muted,
        ScannerColors.background,
      );
      for (final Color color in <Color>[
        ScannerColors.onSurface,
        mutedOnBlack,
        ScannerColors.accent,
        ScannerColors.success,
        ScannerColors.danger,
      ]) {
        expect(
          _contrast(color, ScannerColors.background),
          greaterThanOrEqualTo(4.5),
          reason: '$color on scanner background',
        );
      }
    });
  });
}
