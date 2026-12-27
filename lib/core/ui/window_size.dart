import 'package:material_ui/material_ui.dart';

/// Material 3 window size classes used to choose the primary navigation:
/// compact phones keep the bottom [NavigationBar], medium (landscape phones,
/// small tablets) and expanded (tablets) switch to a [NavigationRail].
enum AppWindowSize {
  /// Width below [mediumBreakpoint] — phone portrait.
  compact,

  /// Width from [mediumBreakpoint] up to [expandedBreakpoint] — landscape
  /// phones and small tablets.
  medium,

  /// Width from [expandedBreakpoint] — tablets and desktops.
  expanded;

  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = 840;

  static AppWindowSize fromWidth(double width) {
    if (width >= expandedBreakpoint) {
      return AppWindowSize.expanded;
    }
    if (width >= mediumBreakpoint) {
      return AppWindowSize.medium;
    }
    return AppWindowSize.compact;
  }

  static AppWindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  /// Whether the shell should use a [NavigationRail] instead of the bottom
  /// [NavigationBar].
  bool get usesRail => this != AppWindowSize.compact;
}
