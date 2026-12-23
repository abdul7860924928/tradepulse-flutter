import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/auto_trade_rule_model.dart';
import '../../models/order_model.dart';
import '../widgets/empty_state_view.dart';

/// Order history log, Auto Buy/Sell rules overview, virtual wallet CTA
/// (routing to Add Funds UPI/Card flow), profile summary, and sign out.
class OrdersProfileView extends StatefulWidget {
  const OrdersProfileView({super.key});

  @override
  State<OrdersProfileView> createState() => _OrdersProfileViewState();
}

class _OrdersProfileViewState extends State<OrdersProfileView> {
  int _selectedSection = 0; // 0 = Orders, 1 = Auto Rules

  Future<void> _confirmLogout(BuildContext context, AuthController auth) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'Your watchlists, holdings, balance, orders, and auto rules are saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.loss),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await auth.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final portfolio = Get.find<PortfolioController>();
    final home = Get.find<HomeController>();
    final topPad = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        // Gradient profile & wallet header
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
                    Obx(() {
                      final user = auth.currentUser.value;
                      return Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user?.initials ?? 'TP',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Trader',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  user?.email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Sign out',
                            onPressed: () => _confirmLogout(context, auth),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.16,
                              ),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 20),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 14),
                    Obx(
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'AVAILABLE WALLET BALANCE',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        Money.format(
                                          portfolio.walletBalancePaise.value,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: AppTheme.tabularFigures,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.forestDark,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                onPressed: () =>
                                    Get.toNamed(AppRoutes.addFunds),
                                icon: const Icon(Icons.add_rounded, size: 17),
                                label: const Text(
                                  'Add Funds',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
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

        // Section Switcher: Orders | Auto Rules
        Responsive.centeredContainer(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Obx(
              () => DecoratedBox(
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
                        child: _SectionTab(
                          label: 'Orders (${portfolio.orders.length})',
                          selected: _selectedSection == 0,
                          onTap: () => setState(() => _selectedSection = 0),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _SectionTab(
                          label:
                              'Auto Rules (${portfolio.activeAutoRuleCount} active)',
                          selected: _selectedSection == 1,
                          onTap: () => setState(() => _selectedSection = 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Body
        Expanded(
          child: Responsive.centeredContainer(
            child: _selectedSection == 0
                ? Obx(() {
                    final list = portfolio.orders;
                    if (list.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'No orders executed yet',
                        subtitle: 'Place a Buy or Sell order from Markets, Watchlist, or Holdings to view your full trade history here.',
                        actionLabel: 'Go to Markets',
                        onAction: () => home.selectTab(0),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                      itemBuilder: (context, index) {
                        return _OrderTile(order: list[index]);
                      },
                    );
                  })
                : Obx(() {
                    final rules = portfolio.autoRules;
                    if (rules.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.auto_mode_rounded,
                        title: 'No Auto Buy / Sell rules',
                        subtitle: 'Open any stock ticket and switch to "Auto Buy / Sell" to automate trades at your target price.',
                        actionLabel: 'Go to Markets',
                        onAction: () => home.selectTab(0),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      itemCount: rules.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 9),
                      itemBuilder: (context, index) {
                        final rule = rules[index];
                        return _AutoRuleTile(
                          rule: rule,
                          onCancel: () => portfolio.cancelAutoRule(rule.id),
                          onRemove: () => portfolio.removeAutoRule(rule.id),
                          onOpenStock: () => home.openTradeTicket(rule.symbol),
                        );
                      },
                    );
                  }),
          ),
        ),
      ],
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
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
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.mintSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.forestDark : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.isBuy;
    final accent = isBuy ? AppColors.gain : AppColors.loss;
    final timeStr = DateFormat('dd MMM, hh:mm:ss a').format(order.executedAt);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: isBuy ? AppColors.gainSurface : AppColors.lossSurface,
                borderRadius: BorderRadius.circular(13),
              ),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Text(
                    isBuy ? 'BUY' : 'SELL',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: accent,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.symbol,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${order.quantity} × ${Money.format(order.executedPricePaise)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$timeStr · ${order.id}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Money.format(order.totalValuePaise),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
                const SizedBox(height: 4),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.mintTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    child: Text(
                      'EXECUTED',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emeraldDeep,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoRuleTile extends StatelessWidget {
  const _AutoRuleTile({
    required this.rule,
    required this.onCancel,
    required this.onRemove,
    required this.onOpenStock,
  });

  final AutoTradeRuleModel rule;
  final VoidCallback onCancel;
  final VoidCallback onRemove;
  final VoidCallback onOpenStock;

  @override
  Widget build(BuildContext context) {
    final isBuy = rule.isBuy;
    final accent = isBuy ? AppColors.gain : AppColors.loss;
    final op = rule.condition == AutoRuleCondition.atOrBelow ? '≤' : '≥';

    return InkWell(
      onTap: onOpenStock,
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: rule.isActive
                ? AppColors.emeraldBright.withValues(alpha: 0.45)
                : AppColors.border,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isBuy ? AppColors.gainSurface : AppColors.lossSurface,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: SizedBox(
                  width: 48,
                  height: 44,
                  child: Center(
                    child: Text(
                      isBuy ? 'AUTO\nBUY' : 'AUTO\nSELL',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.symbol,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${rule.quantity} share${rule.quantity == 1 ? '' : 's'} when LTP $op ${Money.format(rule.targetPricePaise)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      switch (rule.status) {
                        AutoRuleStatus.active => 'ACTIVE · Watching live feed',
                        AutoRuleStatus.triggered =>
                          'TRIGGERED @ ${Money.format(rule.executedPricePaise ?? rule.targetPricePaise)}',
                        AutoRuleStatus.failed => rule.failureReason ?? 'FAILED',
                        AutoRuleStatus.cancelled => 'CANCELLED',
                      },
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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
                  onPressed: onCancel,
                  style: TextButton.styleFrom(foregroundColor: AppColors.loss),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                )
              else
                IconButton(
                  tooltip: 'Remove rule',
                  onPressed: onRemove,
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
    );
  }
}
