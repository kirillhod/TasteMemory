import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom navigation tabs of [HomeShell] in display order (ADR-066: Scan is
/// the centre tab, equally reachable by both thumbs).
enum HomeTab { products, tryQueue, scan, shopping, group }

final NotifierProvider<HomeTabNotifier, HomeTab> homeTabProvider =
    NotifierProvider<HomeTabNotifier, HomeTab>(HomeTabNotifier.new);

class HomeTabNotifier extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.products;

  void select(HomeTab tab) => state = tab;
}
