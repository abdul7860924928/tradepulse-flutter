import 'package:flutter/foundation.dart';

enum OrderSide { buy, sell }

enum OrderStatus { executed }


@immutable
class OrderModel {
  const OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executedPricePaise,
    required this.totalValuePaise,
    required this.status,
    required this.executedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executedPricePaise;
  final int totalValuePaise;
  final OrderStatus status;
  final DateTime executedAt;

  bool get isBuy => side == OrderSide.buy;

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'executedPricePaise': executedPricePaise,
    'totalValuePaise': totalValuePaise,
    'status': status.name,
    'executedAt': executedAt.toIso8601String(),
  };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final sideStr = json['side'] as String? ?? 'buy';
    return OrderModel(
      id: json['id'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      side: sideStr == 'sell' ? OrderSide.sell : OrderSide.buy,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      executedPricePaise: (json['executedPricePaise'] as num?)?.toInt() ?? 0,
      totalValuePaise: (json['totalValuePaise'] as num?)?.toInt() ?? 0,
      status: OrderStatus.executed,
      executedAt:
          DateTime.tryParse(json['executedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
