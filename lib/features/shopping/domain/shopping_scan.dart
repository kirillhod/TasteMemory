import '../../../core/models/models.dart';

/// What scanning a product should do while a shopping list is active (S9).
enum ShoppingScanDecision {
  /// The product is not in the active list yet.
  notInList,

  /// The product is already fully taken (takenQty >= qtyNeeded).
  alreadyTaken,

  /// Exactly one unit remains: mark it taken immediately with Undo.
  autoTakeLast,

  /// More than one unit remains: open the confirmation sheet.
  confirmPartial,
}

/// Pure decision rule for shopping-mode scanning (ADR-035): only the last
/// remaining unit is auto-taken; more than one remaining asks for confirmation.
ShoppingScanDecision shoppingScanDecision(ShoppingItem? item) {
  if (item == null) {
    return ShoppingScanDecision.notInList;
  }
  final int remaining = item.remaining;
  if (remaining <= 0) {
    return ShoppingScanDecision.alreadyTaken;
  }
  if (remaining == 1) {
    return ShoppingScanDecision.autoTakeLast;
  }
  return ShoppingScanDecision.confirmPartial;
}
