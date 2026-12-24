import 'scan_code.dart';

/// Collapses repeated camera decodes of the same code into one "card"
/// (S2: "повтор того же кода < 2 сек → одна карточка").
///
/// The rule is per code value: the first decode is accepted, any further decode
/// of the same value within [window] is suppressed. Manual entries bypass the
/// debounce because they are explicit user actions.
class ScanDebouncer {
  ScanDebouncer({this.window = const Duration(seconds: 2)});

  final Duration window;

  final Map<String, DateTime> _lastAcceptedAt = <String, DateTime>{};
  int _suppressed = 0;

  /// Number of camera decodes suppressed since creation or the last [reset].
  int get suppressedCount => _suppressed;

  /// Returns `true` if [code] should be presented as a new card.
  bool accept(ScannedCode code) {
    if (code.isManual) {
      return true;
    }

    final DateTime? previous = _lastAcceptedAt[code.value];
    if (previous != null) {
      final Duration elapsed = code.capturedAt.difference(previous);
      // A negative elapsed time means the wall clock moved backwards. Treat it
      // as a fresh decode instead of suppressing everything until the clock
      // catches up.
      if (!elapsed.isNegative && elapsed < window) {
        _suppressed++;
        return false;
      }
    }

    _lastAcceptedAt[code.value] = code.capturedAt;
    _prune(code.capturedAt);
    return true;
  }

  void reset() {
    _lastAcceptedAt.clear();
    _suppressed = 0;
  }

  /// Keeps the map bounded during long scanning sessions.
  void _prune(DateTime now) {
    if (_lastAcceptedAt.length <= 64) {
      return;
    }
    _lastAcceptedAt.removeWhere((String _, DateTime at) {
      final Duration age = now.difference(at);
      return age >= window || age.isNegative;
    });
  }
}
