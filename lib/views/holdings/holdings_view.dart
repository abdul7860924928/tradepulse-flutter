import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/stock_model.dart';
import '../../services/mock_market_feed_service.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/stock_avatar.dart';

/// Feature 4: Live portfolio holdings with exact aggregate P&L summary card,
/// automatic reordering on P&L crosses, and isolated per-row tick updates.
class HoldingsView extends StatelessWidget {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final portfolio = Get.find<PortfolioController>();
    final home = Get.find<HomeController>();
    final topPad = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        // Gradient Portfolio Summary Header
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, topPad + 12, 16, 18),
              child: Responsive.centeredContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Holdings',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Live unrealized P&L · Exact paisa math',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'CASH MARGIN',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  Money.formatCompact(
                                    portfolio.walletBalancePaise.value,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Aggregate Summary Card (always equals exact sum of holding rows)
                    Obx(() {
                      final invested = portfolio.totalInvestedPaise.value;
                      final current = portfolio.totalCurrentValuePaise.value;
                      final totalPnl = portfolio.totalPnlPaise.value;
                      final isPos = totalPnl >= 0;

                      return Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryMetric(
                                    label: 'TOTAL P&L',
                                    value: Money.format(
                                      totalPnl,
                                      showSign: true,
                                    ),
                                    valueColor: isPos
                                        ? const Color(0xFF86EFAC)
                                        : const Color(0xFFFCA5A5),
                                    large: true,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        (isPos
                                                ? AppColors.gain
                                                : AppColors.loss)
                                            .withValues(alpha: 0.28),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color:
                                          (isPos
                                                  ? const Color(0xFF86EFAC)
                                                  : const Color(0xFFFCA5A5))
                                              .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Text(
                                    Money.formatPercent(totalPnl, invested),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: AppTheme.tabularFigures,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                            const SizedBox(height: 11),
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryMetric(
                                    label: 'INVESTED',
                                    value: Money.format(invested),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SummaryMetric(
                                    label: 'CURRENT VALUE',
                                    value: Money.format(current),
                                    alignEnd: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Sort Controls + Holdings List
        Expanded(
          child: Responsive.centeredContainer(
            child: Obx(() {
              final symbols = portfolio.sortedHoldingSymbols.toList();
              if (symbols.isEmpty) {
                return EmptyStateView(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'No holdings yet',
                  subtitle: 'Buy any of the 10 live NSE stocks from Markets or Watchlist to track your real-time P&L here.',
                  actionLabel: 'Explore Markets',
                  onAction: () => home.selectTab(0),
                );
              }

              return Column(
                children: [
                  // Sort mode bar
                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        for (final mode in HoldingSortMode.values) ...[
                          _SortChip(
                            label: mode.label,
                            selected: portfolio.sortMode.value == mode,
                            onTap: () => portfolio.setSortMode(mode),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      itemCount: symbols.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final symbol = symbols[index];
                        return _HoldingRowCard(
                          key: ValueKey('holding_$symbol'),
                          symbol: symbol,
                          onTap: () => home.openTradeTicket(symbol),
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
    this.large = false,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool large;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.55,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: large ? 22 : 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.emeraldDeep : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.emeraldDeep : AppColors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Isolated holding card that listens ONLY to its own symbol's live quote.
class _HoldingRowCard extends StatelessWidget {
  const _HoldingRowCard({super.key, required this.symbol, required this.onTap});

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stock = StockCatalog.find(symbol);
    if (stock == null) return const SizedBox.shrink();

    final portfolio = Get.find<PortfolioController>();
    final feed = Get.find<MockMarketFeedService>();

    return RepaintBoundary(
      child: Obx(() {
        final holding = portfolio.holdingsMap[symbol];
        if (holding == null) return const SizedBox.shrink();

        final quote = feed.quoteRx(symbol).value;
        final currentVal = holding.currentValuePaise(quote.ltpPaise);
        final pnl = currentVal - holding.totalInvestedPaise;
        final isPos = pnl >= 0;
        final pnlColor = isPos ? AppColors.gain : AppColors.loss;

        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      StockAvatar(stock: stock, size: 40),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stock.symbol,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${holding.quantity} share${holding.quantity == 1 ? '' : 's'} · Avg ${Money.format(holding.avgCostPaise)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Money.format(pnl, showSign: true),
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: pnlColor,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isPos
                                    ? AppColors.gainSurface
                                    : AppColors.lossSurface,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                Money.formatPercent(
                                  pnl,
                                  holding.totalInvestedPaise,
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: pnlColor,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _RowStat(
                            label: 'LTP',
                            value: Money.format(quote.ltpPaise),
                          ),
                        ),
                        Expanded(
                          child: _RowStat(
                            label: 'Invested',
                            value: Money.format(holding.totalInvestedPaise),
                            align: CrossAxisAlignment.center,
                          ),
                        ),
                        Expanded(
                          child: _RowStat(
                            label: 'Current',
                            value: Money.format(currentVal),
                            align: CrossAxisAlignment.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _RowStat extends StatelessWidget {
  const _RowStat({
    required this.label,
    required this.value,
    this.align = CrossAxisAlignment.start,
  });

  final String label;
  final String value;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 1.5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}
