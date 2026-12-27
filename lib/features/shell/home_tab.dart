import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom navigation tabs of [HomeShell] in display order (ADR-065: Scan is
/// the rightmost tab, closest to a right-hand thumb).
enum HomeTab { products, tryQueue, shopping, group, scan }

final NotifierProvider<HomeTabNotifier, HomeTab> homeTabProvider =
    NotifierProvider<HomeTabNotifier, HomeTab>(HomeTabNotifier.new);

class HomeTabNotifier extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.products;

  void select(HomeTab tab) => state = tab;
}
