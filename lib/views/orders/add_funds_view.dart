import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/add_funds_controller.dart';
import '../widgets/gradient_button.dart';

/// Wallet deposit page where users enter an amount and select UPI or Card
/// before proceeding to the gateway pending / demo bypass screen.
class AddFundsView extends StatelessWidget {
  const AddFundsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AddFundsController>();
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            // Gradient Header showing current wallet balance
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(26),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, topPad + 8, 16, 18),
                  child: Responsive.centeredContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Get.back(),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const Expanded(
                              child: Text(
                                'Add Funds to Wallet',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Obx(
                            () => DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.24),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.account_balance_wallet_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'CURRENT AVAILABLE BALANCE',
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.78,
                                              ),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            Money.format(
                                              ctrl
                                                  .portfolio
                                                  .walletBalancePaise
                                                  .value,
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 21,
                                              fontWeight: FontWeight.w800,
                                              fontFeatures:
                                                  AppTheme.tabularFigures,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Form Content
            Expanded(
              child: Responsive.centeredContainer(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Amount Input Card
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Enter Deposit Amount',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: ctrl.amountTextController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                                decoration: const InputDecoration(
                                  prefixText: '₹ ',
                                  prefixStyle: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.emeraldDeep,
                                  ),
                                  hintText: '50,000',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final amt in [
                                    10000,
                                    25000,
                                    50000,
                                    100000,
                                    500000,
                                  ])
                                    InkWell(
                                      onTap: () =>
                                          ctrl.setQuickAmountRupees(amt),
                                      borderRadius: BorderRadius.circular(10),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: AppColors.mintTint,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppColors.emeraldBright
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 7,
                                          ),
                                          child: Text(
                                            amt >= 100000
                                                ? '+₹${amt ~/ 100000}L'
                                                : '+₹${amt ~/ 1000}K',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.forestDark,
                                              fontFeatures:
                                                  AppTheme.tabularFigures,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Payment Method Selector (UPI / Card)
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Choose Payment Method',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Obx(
                        () => Column(
                          children: [
                            _MethodOptionCard(
                              title: 'UPI',
                              subtitle: 'Google Pay, PhonePe, Paytm or UPI ID',
                              icon: Icons.qr_code_scanner_rounded,
                              selected:
                                  ctrl.method.value == FundPaymentMethod.upi,
                              onTap: () =>
                                  ctrl.setMethod(FundPaymentMethod.upi),
                              expandedContent:
                                  ctrl.method.value == FundPaymentMethod.upi
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 12),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            for (final app in [
                                              'Google Pay',
                                              'PhonePe',
                                              'Paytm',
                                              'BHIM',
                                            ])
                                              ChoiceChip(
                                                label: Text(app),
                                                selected:
                                                    ctrl.selectedUpiApp.value ==
                                                    app,
                                                selectedColor:
                                                    AppColors.mintSoft,
                                                onSelected: (_) =>
                                                    ctrl.selectedUpiApp.value =
                                                        app,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        TextField(
                                          controller: ctrl.upiIdController,
                                          decoration: const InputDecoration(
                                            labelText: 'UPI ID',
                                            hintText: 'yourname@okaxis',
                                            prefixIcon: Icon(
                                              Icons.alternate_email_rounded,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            _MethodOptionCard(
                              title: 'Debit / Credit Card',
                              subtitle: 'Visa, Mastercard, RuPay cards',
                              icon: Icons.credit_card_rounded,
                              selected:
                                  ctrl.method.value == FundPaymentMethod.card,
                              onTap: () =>
                                  ctrl.setMethod(FundPaymentMethod.card),
                              expandedContent:
                                  ctrl.method.value == FundPaymentMethod.card
                                  ? Column(
                                      children: [
                                        const SizedBox(height: 12),
                                        TextField(
                                          controller: ctrl.cardNumberController,
                                          decoration: const InputDecoration(
                                            labelText: 'Card Number (Demo)',
                                            prefixIcon: Icon(
                                              Icons.credit_card_rounded,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller:
                                                    ctrl.cardNameController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText:
                                                          'Cardholder Name',
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            SizedBox(
                                              width: 110,
                                              child: TextField(
                                                controller:
                                                    ctrl.cardExpiryController,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: 'MM/YY',
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),

                      Obx(() {
                        final msg = ctrl.errorMessage.value;
                        if (msg.isEmpty) return const SizedBox(height: 14);
                        return Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.lossSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.loss.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 18,
                                    color: AppColors.loss,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      msg,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.lossDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Sticky Proceed button
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.forestDark.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  MediaQuery.paddingOf(context).bottom + 14,
                ),
                child: Responsive.centeredContainer(
                  child: Obx(() {
                    final paise = ctrl.parsedAmountPaise ?? 0;
                    final methodLabel =
                        ctrl.method.value == FundPaymentMethod.upi
                        ? 'UPI'
                        : 'Card';
                    return GradientButton(
                      label:
                          'Proceed via $methodLabel · ${Money.format(paise)}',
                      icon: Icons.lock_outline_rounded,
                      onPressed: ctrl.proceedToPayment,
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodOptionCard extends StatelessWidget {
  const _MethodOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.expandedContent,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Widget? expandedContent;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.emeraldPrimary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected ? AppColors.mintSoft : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      icon,
                      size: 22,
                      color: selected
                          ? AppColors.emeraldDeep
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected
                      ? AppColors.emeraldPrimary
                      : AppColors.textMuted,
                ),
              ],
            ),
            ?expandedContent,
          ],
        ),
      ),
    );
  }
}
