import 'package:flutter/foundation.dart';

import 'order_model.dart';

enum AutoRuleCondition {
  atOrBelow, // Trigger when LTP <= targetPricePaise (typical for Auto Buy)
  atOrAbove, // Trigger when LTP >= targetPricePaise (typical for Auto Sell)
}

enum AutoRuleStatus { active, triggered, failed, cancelled }


@immutable
class AutoTradeRuleModel {
  const AutoTradeRuleModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.condition,
    required this.targetPricePaise,
    required this.quantity,
    required this.status,
    required this.createdAt,
    this.triggeredAt,
    this.executedPricePaise,
    this.failureReason,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final AutoRuleCondition condition;
  final int targetPricePaise;
  final int quantity;
  final AutoRuleStatus status;
  final DateTime createdAt;
  final DateTime? triggeredAt;
  final int? executedPricePaise;
  final String? failureReason;

  bool get isBuy => side == OrderSide.buy;
  bool get isActive => status == AutoRuleStatus.active;

  /// Checks whether [ltpPaise] satisfies this rule's trigger condition.
  bool matchesPrice(int ltpPaise) {
    if (!isActive) return false;
    return switch (condition) {
      AutoRuleCondition.atOrBelow => ltpPaise <= targetPricePaise,
      AutoRuleCondition.atOrAbove => ltpPaise >= targetPricePaise,
    };
  }

  AutoTradeRuleModel copyWith({
    AutoRuleStatus? status,
    DateTime? triggeredAt,
    int? executedPricePaise,
    String? failureReason,
  }) {
    return AutoTradeRuleModel(
      id: id,
      symbol: symbol,
      side: side,
      condition: condition,
      targetPricePaise: targetPricePaise,
      quantity: quantity,
      status: status ?? this.status,
      createdAt: createdAt,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      executedPricePaise: executedPricePaise ?? this.executedPricePaise,
      failureReason: failureReason ?? this.failureReason,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'condition': condition.name,
    'targetPricePaise': targetPricePaise,
    'quantity': quantity,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'triggeredAt': triggeredAt?.toIso8601String(),
    'executedPricePaise': executedPricePaise,
    'failureReason': failureReason,
  };

  factory AutoTradeRuleModel.fromJson(Map<String, dynamic> json) {
    final sideStr = json['side'] as String? ?? 'buy';
    final condStr = json['condition'] as String? ?? 'atOrBelow';
    final statusStr = json['status'] as String? ?? 'active';

    return AutoTradeRuleModel(
      id: json['id'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      side: sideStr == 'sell' ? OrderSide.sell : OrderSide.buy,
      condition: condStr == 'atOrAbove'
          ? AutoRuleCondition.atOrAbove
          : AutoRuleCondition.atOrBelow,
      targetPricePaise: (json['targetPricePaise'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      status: AutoRuleStatus.values.firstWhere(
        (s) => s.name == statusStr,
        orElse: () => AutoRuleStatus.cancelled,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      triggeredAt: json['triggeredAt'] is String
          ? DateTime.tryParse(json['triggeredAt'] as String)
          : null,
      executedPricePaise: (json['executedPricePaise'] as num?)?.toInt(),
      failureReason: json['failureReason'] as String?,
    );
  }
}
