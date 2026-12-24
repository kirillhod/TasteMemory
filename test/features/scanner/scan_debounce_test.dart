import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/features/scanner/domain/scan_code.dart';
import 'package:tastememory/features/scanner/domain/scan_debounce.dart';

void main() {
  final DateTime t0 = DateTime(2026, 12, 24, 12);

  ScannedCode ean13(String value, int offsetMs) => ScannedCode(
    value: value,
    format: BarcodeFormat.ean13,
    capturedAt: t0.add(Duration(milliseconds: offsetMs)),
  );

  group('ScanDebouncer', () {
    test('accepts the first decode and suppresses the same code for 2 s', () {
      final ScanDebouncer debouncer = ScanDebouncer();

      expect(debouncer.accept(ean13('4607034110019', 0)), isTrue);
      expect(debouncer.accept(ean13('4607034110019', 250)), isFalse);
      expect(debouncer.accept(ean13('4607034110019', 1999)), isFalse);
      expect(debouncer.suppressedCount, 2);
    });

    test('accepts the same code again at exactly 2 s', () {
      final ScanDebouncer debouncer = ScanDebouncer();

      expect(debouncer.accept(ean13('4607034110019', 0)), isTrue);
      expect(debouncer.accept(ean13('4607034110019', 2000)), isTrue);
      expect(debouncer.suppressedCount, 0);
    });

    test('a different code is accepted immediately and does not reset others', () {
      final ScanDebouncer debouncer = ScanDebouncer();

      expect(debouncer.accept(ean13('4607034110019', 0)), isTrue);
      expect(debouncer.accept(ean13('5449000000996', 100)), isTrue);
      expect(debouncer.accept(ean13('4607034110019', 500)), isFalse);
      expect(debouncer.accept(ean13('5449000000996', 2099)), isFalse);
      expect(debouncer.accept(ean13('5449000000996', 2100)), isTrue);
    });

    test('manual entries always pass and do not affect camera debounce', () {
      final ScanDebouncer debouncer = ScanDebouncer();
      final ScannedCode manual = ScannedCode.manual(
        value: '05449000000996',
        capturedAt: t0,
      );

      expect(debouncer.accept(manual), isTrue);
      expect(debouncer.accept(manual), isTrue);
      expect(debouncer.suppressedCount, 0);
      expect(debouncer.accept(ean13('4607034110019', 0)), isTrue);
    });

    test('clock moved backwards does not suppress the code forever', () {
      final ScanDebouncer debouncer = ScanDebouncer();

      expect(debouncer.accept(ean13('4607034110019', 10_000)), isTrue);
      expect(debouncer.accept(ean13('4607034110019', 0)), isTrue);
      expect(debouncer.accept(ean13('4607034110019', 500)), isFalse);
    });

    test('reset clears state and counters', () {
      final ScanDebouncer debouncer = ScanDebouncer();

      expect(debouncer.accept(ean13('4607034110019', 0)), isTrue);
      expect(debouncer.accept(ean13('4607034110019', 100)), isFalse);
      debouncer.reset();

      expect(debouncer.suppressedCount, 0);
      expect(debouncer.accept(ean13('4607034110019', 200)), isTrue);
    });

    test('stays bounded during a long session and forgets old codes', () {
      final ScanDebouncer debouncer = ScanDebouncer();
      for (var i = 0; i < 100; i++) {
        expect(debouncer.accept(ean13('code-$i', i * 10)), isTrue);
      }
      // The first code was last seen more than 2 s ago and is accepted again.
      expect(debouncer.accept(ean13('code-0', 5000)), isTrue);
      expect(debouncer.accept(ean13('code-0', 5100)), isFalse);
    });
  });
}
