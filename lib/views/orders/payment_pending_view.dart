import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/add_funds_controller.dart';
import '../widgets/gradient_button.dart';

/// Placeholder gateway status page showing that live UPI/Card payment flow
/// integration is pending, while providing a Demo User Bypass to credit funds.
class PaymentPendingView extends StatelessWidget {
  const PaymentPendingView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AddFundsController>();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final amountPaise = (args['amountPaise'] as int?) ?? 0;
    final method =
        args['method'] as FundPaymentMethod? ?? FundPaymentMethod.upi;
    final detail =
        (args['detail'] as String?) ??
        (method == FundPaymentMethod.upi ? 'UPI' : 'Card');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Responsive.centeredContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.warningSurface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: const SizedBox(
                      width: 84,
                      height: 84,
                      child: Icon(
                        Icons.construction_rounded,
                        size: 42,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Payment Integration Pending',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Live UPI / Card payment gateway integration is pending and intentionally stopped here (no real backend/PSP connected).',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),

                // Payment Summary Card
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _DetailRow(
                          label: 'Selected Method',
                          value: method == FundPaymentMethod.upi
                              ? 'UPI'
                              : 'Debit / Credit Card',
                        ),
                        const SizedBox(height: 10),
                        _DetailRow(label: 'Account / Details', value: detail),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1),
                        ),
                        _DetailRow(
                          label: 'Requested Amount',
                          value: Money.format(amountPaise),
                          bold: true,
                        ),
                        const SizedBox(height: 10),
                        const _DetailRow(
                          label: 'Gateway Status',
                          value: 'INTEGRATION PENDING',
                          valueColor: Color(0xFFB45309),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Demo Bypass Callout
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.softMintGradient,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.emeraldBright.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 20,
                          color: AppColors.emeraldDeep,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Demo User Bypass: You can bypass the pending payment gateway below to credit this exact virtual amount directly into your TradePulse wallet for testing.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: AppColors.forestDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                Obx(
                  () => GradientButton(
                    label: 'Demo Bypass · Add ${Money.format(amountPaise)}',
                    icon: Icons.bolt_rounded,
                    isLoading: ctrl.isProcessing.value,
                    onPressed: amountPaise > 0
                        ? () => ctrl.bypassAndAddDemoFunds(amountPaise)
                        : null,
                  ),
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
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Change Payment Method',
                    style: TextStyle(
                      fontSize: 14,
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: bold ? 16 : 12.5,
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
