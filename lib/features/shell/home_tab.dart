import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom navigation tabs of [HomeShell] in display order.
enum HomeTab { products, scan, tryQueue, shopping, group }

final NotifierProvider<HomeTabNotifier, HomeTab> homeTabProvider =
    NotifierProvider<HomeTabNotifier, HomeTab>(HomeTabNotifier.new);

class HomeTabNotifier extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.products;

  void select(HomeTab tab) => state = tab;
}
