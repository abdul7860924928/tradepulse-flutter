import 'package:flutter/material.dart';

import '../../models/stock_model.dart';


class StockAvatar extends StatelessWidget {
  const StockAvatar({super.key, required this.stock, this.size = 42});

  final StockInfo stock;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = Color(stock.badgeColorHex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint.withValues(alpha: 0.16), tint.withValues(alpha: 0.08)],
        ),
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(color: tint.withValues(alpha: 0.22), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        stock.initials,
        style: TextStyle(
          color: tint,
          fontSize: size * 0.33,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
