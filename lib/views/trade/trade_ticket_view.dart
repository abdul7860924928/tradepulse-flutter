import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/trade_ticket_controller.dart';
import '../../models/auto_trade_rule_model.dart';
import '../../models/order_model.dart';
import '../../models/stock_model.dart';
import '../widgets/gradient_button.dart';
import '../widgets/live_price_chart.dart';
import '../widgets/stock_avatar.dart';

/// Feature 3: Simulated market Buy/Sell ticket with live price chart,
/// real-time LTP/value updates, strict validation, AND Auto Buy / Auto Sell
/// price-trigger rule automation.
class TradeTicketView extends StatelessWidget {
  const TradeTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<TradeTicketController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Obx(() {
          final symbol = ctrl.selectedSymbol.value;
          final stock = StockCatalog.find(symbol)!;
          final side = ctrl.side.value;
          final isBuy = side == OrderSide.buy;
          final mode = ctrl.mode.value;
          final isAuto = mode == TicketMode.autoTrigger;
          final quote = ctrl.marketFeed.quoteRx(symbol).value;
          final ltpPaise = quote.ltpPaise;
          final isPos = quote.isPositive;
          final heldQty = ctrl.portfolio.heldQuantity(symbol);
          final balancePaise = ctrl.portfolio.walletBalancePaise.value;
          final symbolRules = ctrl.portfolio.rulesForSymbol(symbol);
          final activeRules = symbolRules.where((r) => r.isActive).toList();

          final projectedPaise = isAuto
              ? ctrl.projectedAutoValuePaise()
              : ctrl.projectedOrderValuePaise(ltpPaise);
          final liveError = isAuto
              ? ctrl.validateAutoRule()
              : ctrl.validateAtPrice(ltpPaise);
          final isSoftNote = liveError != null && liveError.startsWith('Note:');
          final shownError = ctrl.submissionError.value.isNotEmpty
              ? ctrl.submissionError.value
              : liveError;
          final canSubmit =
              (liveError == null || isSoftNote) && !ctrl.isSubmitting.value;

          return Column(
            children: [
              // Adaptive gradient header (emerald for Buy, crimson for Sell)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  12,
                  MediaQuery.paddingOf(context).top + 8,
                  16,
                  16,
                ),
                decoration: BoxDecoration(
                  gradient: isBuy
                      ? AppColors.heroGradient
                      : AppColors.sellGradient,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(26),
                  ),
                ),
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
                          Expanded(
                            child: Text(
                              isAuto
                                  ? (isBuy
                                        ? 'Auto Buy Trigger'
                                        : 'Auto Sell Trigger')
                                  : (isBuy
                                        ? 'Buy Order Ticket'
                                        : 'Sell Order Ticket'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'Switch stock',
                            onSelected: ctrl.setSymbol,
                            itemBuilder: (_) => StockCatalog.all
                                .map(
                                  (s) => PopupMenuItem<String>(
                                    value: s.symbol,
                                    child: Text(
                                      s.symbol,
                                      style: TextStyle(
                                        fontWeight: s.symbol == symbol
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Change',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: StockAvatar(stock: stock, size: 42),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    stock.symbol,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  Text(
                                    stock.companyName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.84,
                                      ),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    Money.format(ltpPaise),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: AppTheme.tabularFigures,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      child: Text(
                                        '${isPos ? '▲' : '▼'} ${Money.format(quote.changePaise, showSymbol: false, showSign: true)} (${Money.formatPercent(quote.changePaise, quote.previousClosePaise)})',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: AppTheme.tabularFigures,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Scrollable ticket body
              Expanded(
                child: Responsive.centeredContainer(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Live Price Chart with previous-close & auto-trigger lines
                        LivePriceChart(
                          symbol: symbol,
                          activeRules: activeRules,
                          previewTargetPaise: isAuto
                              ? ctrl.parseTargetPricePaise()
                              : null,
                          previewIsBuy: isBuy,
                        ),
                        const SizedBox(height: 12),

                        // Mode Toggle: Instant Market vs Auto Buy / Auto Sell
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ModeTab(
                                    label: 'Instant Order',
                                    icon: Icons.flash_on_rounded,
                                    selected: !isAuto,
                                    onTap: () =>
                                        ctrl.setMode(TicketMode.instant),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _ModeTab(
                                    label: 'Auto Buy / Sell',
                                    icon: Icons.auto_mode_rounded,
                                    selected: isAuto,
                                    onTap: () =>
                                        ctrl.setMode(TicketMode.autoTrigger),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Buy / Sell Segmented Toggle
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SideTab(
                                    label: isAuto ? 'AUTO BUY' : 'BUY',
                                    selected: isBuy,
                                    activeGradient: AppColors.buttonGradient,
                                    onTap: () => ctrl.setSide(OrderSide.buy),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _SideTab(
                                    label: isAuto ? 'AUTO SELL' : 'SELL',
                                    selected: !isBuy,
                                    activeGradient: AppColors.sellGradient,
                                    onTap: () => ctrl.setSide(OrderSide.sell),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Auto Trigger Target Price Card (shown only in Auto mode)
                        if (isAuto) ...[
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppColors.softMintGradient,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color:
                                    (isBuy
                                            ? AppColors.emeraldPrimary
                                            : AppColors.loss)
                                        .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.track_changes_rounded,
                                        size: 18,
                                        color: isBuy
                                            ? AppColors.emeraldDeep
                                            : AppColors.loss,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          isBuy
                                              ? 'Trigger when LTP drops ≤'
                                              : 'Trigger when LTP rises ≥',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isBuy
                                        ? 'Automatically places a market Buy the instant live price touches or goes below your target.'
                                        : 'Automatically places a market Sell the instant live price touches or goes above your target.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: ctrl.targetPriceTextController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                      fontFeatures: AppTheme.tabularFigures,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Target Price (₹)',
                                      prefixText: '₹ ',
                                      fillColor: AppColors.surface,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 7,
                                    children: [
                                      for (final pct
                                          in isBuy
                                              ? [-2.0, -1.0, -0.5, -0.2]
                                              : [0.2, 0.5, 1.0, 2.0])
                                        InkWell(
                                          onTap: () => ctrl
                                              .setTargetByOffsetPercent(pct),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: AppColors.surface,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 11,
                                                    vertical: 6,
                                                  ),
                                              child: Text(
                                                '${pct > 0 ? '+' : ''}${pct.toStringAsFixed(1)}%',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: isBuy
                                                      ? AppColors.emeraldDeep
                                                      : AppColors.lossDark,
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
                          const SizedBox(height: 12),
                        ],

                        // Quantity & Quick Chips Card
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
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Quantity (Shares)',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: isAuto
                                            ? AppColors.warningSurface
                                            : AppColors.mintTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        child: Text(
                                          isAuto
                                              ? 'AUTO TRIGGER'
                                              : 'MARKET ORDER',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: isAuto
                                                ? const Color(0xFFB45309)
                                                : AppColors.emeraldDeep,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: ctrl.quantityTextController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                        signed: true,
                                      ),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter whole shares',
                                    prefixIcon: const Icon(
                                      Icons.numbers_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                    suffixIcon: TextButton(
                                      onPressed: ctrl.setMaxQuantity,
                                      child: Text(
                                        'MAX',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: isBuy
                                              ? AppColors.emeraldDeep
                                              : AppColors.loss,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final preset in [1, 5, 10, 25, 50])
                                      InkWell(
                                        onTap: () =>
                                            ctrl.setQuickQuantity(preset),
                                        borderRadius: BorderRadius.circular(10),
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceAlt,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 13,
                                              vertical: 7,
                                            ),
                                            child: Text(
                                              '$preset',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                                fontFeatures:
                                                    AppTheme.tabularFigures,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (shownError != null) ...[
                                  const SizedBox(height: 12),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: isSoftNote
                                          ? AppColors.warningSurface
                                          : AppColors.lossSurface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color:
                                            (isSoftNote
                                                    ? AppColors.warning
                                                    : AppColors.loss)
                                                .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            isSoftNote
                                                ? Icons.info_outline_rounded
                                                : Icons.error_outline_rounded,
                                            size: 18,
                                            color: isSoftNote
                                                ? AppColors.warning
                                                : AppColors.loss,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              shownError,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: isSoftNote
                                                    ? const Color(0xFF92400E)
                                                    : AppColors.lossDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Live Order Summary Card
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _SummaryLine(
                                  label: isAuto
                                      ? 'Current Live LTP'
                                      : 'Execution Price (Live LTP)',
                                  value: Money.format(ltpPaise),
                                ),
                                const SizedBox(height: 10),
                                _SummaryLine(
                                  label: 'Available Cash Margin',
                                  value: Money.format(balancePaise),
                                ),
                                const SizedBox(height: 10),
                                _SummaryLine(
                                  label: 'Currently Held ($symbol)',
                                  value:
                                      '$heldQty share${heldQty == 1 ? '' : 's'}',
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(height: 1),
                                ),
                                _SummaryLine(
                                  label: isAuto
                                      ? 'Est. Value at Trigger'
                                      : (isBuy
                                            ? 'Est. Order Value'
                                            : 'Est. Proceeds'),
                                  value: Money.format(projectedPaise),
                                  bold: true,
                                  valueColor: isBuy
                                      ? AppColors.forestDark
                                      : AppColors.lossDark,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Rules for this stock (Auto Buy / Auto Sell history & active rules)
                        if (symbolRules.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _StockAutoRulesSection(
                            rules: symbolRules,
                            onCancel: ctrl.portfolio.cancelAutoRule,
                            onDelete: ctrl.portfolio.removeAutoRule,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // Sticky Bottom CTA bar
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: const Border(
                    top: BorderSide(color: AppColors.border),
                  ),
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
                    child: GradientButton(
                      label: isAuto
                          ? (isBuy
                                ? 'Set Auto Buy · ${Money.format(projectedPaise)}'
                                : 'Set Auto Sell · ${Money.format(projectedPaise)}')
                          : (isBuy
                                ? 'Buy $symbol · ${Money.format(projectedPaise)}'
                                : 'Sell $symbol · ${Money.format(projectedPaise)}'),
                      icon: isAuto
                          ? Icons.bolt_rounded
                          : (isBuy
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded),
                      gradient: isBuy
                          ? AppColors.buttonGradient
                          : AppColors.sellGradient,
                      isLoading: ctrl.isSubmitting.value,
                      onPressed: canSubmit
                          ? (isAuto ? ctrl.submitAutoRule : ctrl.submitOrder)
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.mintSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.forestDark : AppColors.textMuted,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppColors.forestDark
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideTab extends StatelessWidget {
  const _SideTab({
    required this.label,
    required this.selected,
    required this.activeGradient,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final LinearGradient activeGradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: selected ? activeGradient : null,
          color: selected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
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
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 17 : 13.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _StockAutoRulesSection extends StatelessWidget {
  const _StockAutoRulesSection({
    required this.rules,
    required this.onCancel,
    required this.onDelete,
  });

  final List<AutoTradeRuleModel> rules;
  final Future<void> Function(String id) onCancel;
  final Future<void> Function(String id) onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.auto_mode_rounded,
              size: 16,
              color: AppColors.emeraldDeep,
            ),
            const SizedBox(width: 6),
            Text(
              'Auto Rules (${rules.length})',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final rule in rules) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: rule.isActive
                    ? AppColors.emeraldBright.withValues(alpha: 0.45)
                    : AppColors.border,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: rule.isBuy
                          ? AppColors.gainSurface
                          : AppColors.lossSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      child: Text(
                        rule.isBuy ? 'BUY' : 'SELL',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: rule.isBuy ? AppColors.gain : AppColors.loss,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rule.quantity} share${rule.quantity == 1 ? '' : 's'} if LTP ${rule.condition == AutoRuleCondition.atOrBelow ? '≤' : '≥'} ${Money.format(rule.targetPricePaise)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          switch (rule.status) {
                            AutoRuleStatus.active =>
                              'ACTIVE · Watching live ticks',
                            AutoRuleStatus.triggered =>
                              'TRIGGERED @ ${Money.format(rule.executedPricePaise ?? rule.targetPricePaise)}',
                            AutoRuleStatus.failed =>
                              rule.failureReason ?? 'FAILED',
                            AutoRuleStatus.cancelled => 'CANCELLED',
                          },
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: switch (rule.status) {
                              AutoRuleStatus.active => AppColors.emeraldDeep,
                              AutoRuleStatus.triggered => AppColors.gain,
                              AutoRuleStatus.failed => AppColors.loss,
                              AutoRuleStatus.cancelled => AppColors.textMuted,
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (rule.isActive)
                    TextButton(
                      onPressed: () => onCancel(rule.id),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.loss,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    IconButton(
                      tooltip: 'Remove entry',
                      onPressed: () => onDelete(rule.id),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),
        ],
      ],
    );
  }
}
