import 'package:flutter/widgets.dart';

/// App-wide route observer used to pause the scanner camera while another
/// route (product card, manual add, invite, dialog, ...) covers the shell.
final RouteObserver<ModalRoute<void>> appRouteObserver =
    RouteObserver<ModalRoute<void>>();
