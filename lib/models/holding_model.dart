import 'package:flutter/foundation.dart';

import '../app/utils/money.dart';

/// Persisted portfolio holding using exact integer paise cost basis.
///
/// Storing [totalInvestedPaise] guarantees that `sum(row.pnl) == totalCurrent - totalInvested`
/// down to the exact paisa (`₹0.01`) at all times with zero rounding drift.
@immutable
class HoldingModel {
  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.totalInvestedPaise,
  });

  final String symbol;
  final int quantity;
  final int totalInvestedPaise;

  /// Rounded average cost per share in paise (derived from exact total cost basis).
  int get avgCostPaise =>
      quantity <= 0 ? 0 : Money.roundDiv(totalInvestedPaise, quantity);

  /// Live current market value in paise at [ltpPaise].
  int currentValuePaise(int ltpPaise) => Money.multiply(quantity, ltpPaise);

  /// Live unrealized P&L in paise at [ltpPaise].
  int pnlPaise(int ltpPaise) =>
      currentValuePaise(ltpPaise) - totalInvestedPaise;

  /// Adds a buy fill to this holding using exact integer paise math.
  HoldingModel addBuy({required int buyQty, required int execPricePaise}) {
    final addedCost = Money.multiply(buyQty, execPricePaise);
    return HoldingModel(
      symbol: symbol,
      quantity: quantity + buyQty,
      totalInvestedPaise: totalInvestedPaise + addedCost,
    );
  }

  /// Reduces quantity on sell, proportionally releasing cost basis.
  /// Returns `null` when quantity hits zero so the holding is removed.
  HoldingModel? applySell({required int sellQty}) {
    final remainingQty = quantity - sellQty;
    if (remainingQty <= 0) return null;

    final remainingInvested = Money.roundDiv(
      totalInvestedPaise * remainingQty,
      quantity,
    );
    return HoldingModel(
      symbol: symbol,
      quantity: remainingQty,
      totalInvestedPaise: remainingInvested,
    );
  }

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'totalInvestedPaise': totalInvestedPaise,
  };

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    final qty = (json['quantity'] as num?)?.toInt() ?? 0;
    final invested =
        (json['totalInvestedPaise'] as num?)?.toInt() ??
        (((json['avgCostPaise'] as num?)?.toInt() ?? 0) * qty);
    return HoldingModel(
      symbol: json['symbol'] as String? ?? '',
      quantity: qty,
      totalInvestedPaise: invested,
    );
  }
}
