import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/order_model.dart';
import '../widgets/gradient_button.dart';

/// Crisp animated receipt shown immediately after a Buy or Sell executes.
class OrderConfirmationView extends StatelessWidget {
  const OrderConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final order = arg is OrderModel ? arg : null;
    final portfolio = Get.find<PortfolioController>();
    final home = Get.find<HomeController>();

    if (order == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Get.back(),
            child: const Text('Return to Home'),
          ),
        ),
      );
    }

    final isBuy = order.isBuy;
    final dateText = DateFormat('dd MMM yyyy · hh:mm:ss a')
        .format(order.executedAt);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Responsive.centeredContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: isBuy
                          ? AppColors.heroGradient
                          : AppColors.sellGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (isBuy
                                      ? AppColors.emeraldPrimary
                                      : AppColors.loss)
                                  .withValues(alpha: 0.3),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 46,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isBuy ? 'Buy Order Executed' : 'Sell Order Executed',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${order.quantity} share${order.quantity == 1 ? '' : 's'} of ${order.symbol} filled at ${Money.format(order.executedPricePaise)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _ReceiptRow(label: 'Order ID', value: order.id),
                      const SizedBox(height: 12),
                      _ReceiptRow(
                        label: 'Side',
                        value: isBuy ? 'BUY' : 'SELL',
                        valueColor: isBuy ? AppColors.gain : AppColors.loss,
                      ),
                      const SizedBox(height: 12),
                      _ReceiptRow(label: 'Symbol', value: order.symbol),
                      const SizedBox(height: 12),
                      _ReceiptRow(
                        label: 'Quantity',
                        value: '${order.quantity}',
                      ),
                      const SizedBox(height: 12),
                      _ReceiptRow(
                        label: 'Execution LTP',
                        value: Money.format(order.executedPricePaise),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1),
                      ),
                      _ReceiptRow(
                        label: 'Total Order Value',
                        value: Money.format(order.totalValuePaise),
                        bold: true,
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => _ReceiptRow(
                          label: 'Updated Cash Balance',
                          value: Money.format(
                            portfolio.walletBalancePaise.value,
                          ),
                          valueColor: AppColors.emeraldDeep,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ReceiptRow(label: 'Executed At', value: dateText),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GradientButton(
                  label: 'View Holdings',
                  icon: Icons.account_balance_wallet_rounded,
                  onPressed: () {
                    home.selectTab(2);
                    Get.back();
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    side: const BorderSide(color: AppColors.borderStrong),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    home.selectTab(0);
                    Get.back();
                  },
                  child: const Text(
                    'Back to Markets',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final bool bold;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 14 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: bold ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              color: valueColor,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}
