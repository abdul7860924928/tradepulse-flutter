import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/market_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/market_feed_config.dart';
import '../../services/mock_market_feed_service.dart';
import '../widgets/stock_quote_row.dart';


class LiveMarketView extends StatefulWidget {
  const LiveMarketView({super.key});

  @override
  State<LiveMarketView> createState() => _LiveMarketViewState();
}

class _LiveMarketViewState extends State<LiveMarketView> {
  final MarketController _market = Get.find<MarketController>();
  final HomeController _home = Get.find<HomeController>();
  final AuthController _auth = Get.find<AuthController>();
  final PortfolioController _portfolio = Get.find<PortfolioController>();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _showSpeedPanel = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        children: [
          // Emerald gradient market hero header
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, topPad + 12, 16, 16),
                child: Responsive.centeredContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(() {
                                  final firstName =
                                      (_auth.currentUser.value?.name ??
                                              'Trader')
                                          .split(' ')
                                          .first;
                                  return Text(
                                    'Hello, $firstName',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.82,
                                      ),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                }),
                                const SizedBox(height: 2),
                                const Row(
                                  children: [
                                    Text(
                                      'Live Markets',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    _LivePulseBadge(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Quick wallet chip
                          Obx(
                            () => InkWell(
                              onTap: () => _home.selectTab(2),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'BALANCE',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      Money.formatCompact(
                                        _portfolio.walletBalancePaise.value,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: AppTheme.tabularFigures,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Compact market breadth + live throughput strip
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _BreadthItem(
                                      icon: Icons.trending_up_rounded,
                                      label:
                                          '${_market.advancingCount.value} Up',
                                      color: AppColors.mintAccent,
                                    ),
                                    _BreadthItem(
                                      icon: Icons.trending_down_rounded,
                                      label:
                                          '${_market.decliningCount.value} Down',
                                      color: const Color(0xFFFCA5A5),
                                    ),
                                    _BreadthItem(
                                      icon: Icons.speed_rounded,
                                      label:
                                          '${_market.marketFeed.measuredTicksPerSec.value} ticks/s',
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(
                            () => IconButton(
                              tooltip: _market.marketFeed.isPaused.value
                                  ? 'Resume feed'
                                  : 'Pause feed',
                              onPressed: _market.togglePause,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(40, 40),
                              ),
                              icon: Icon(
                                _market.marketFeed.isPaused.value
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Toggle feed speed controls',
                            onPressed: () => setState(
                              () => _showSpeedPanel = !_showSpeedPanel,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: _showSpeedPanel
                                  ? Colors.white.withValues(alpha: 0.28)
                                  : Colors.white.withValues(alpha: 0.16),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(40, 40),
                            ),
                            icon: const Icon(Icons.tune_rounded, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Scrollable body
          Expanded(
            child: Responsive.centeredContainer(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  if (_showSpeedPanel)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: _FeedControlCard(market: _market),
                      ),
                    ),

                  // Search + filter bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchCtrl,
                            onChanged: _market.setSearchQuery,
                            decoration: InputDecoration(
                              hintText:
                                  'Search 10 NSE stocks (RELIANCE, TCS...)',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 20,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              suffixIcon: Obx(
                                () => _market.searchQuery.value.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          _market.setSearchQuery('');
                                        },
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Obx(
                            () => Row(
                              children: [
                                _FilterChipButton(
                                  label: 'All (10)',
                                  selected:
                                      _market.filterMode.value ==
                                      MarketFilterMode.all,
                                  onTap: () =>
                                      _market.setFilter(MarketFilterMode.all),
                                ),
                                const SizedBox(width: 8),
                                _FilterChipButton(
                                  label:
                                      'Gainers (${_market.advancingCount.value})',
                                  selected:
                                      _market.filterMode.value ==
                                      MarketFilterMode.gainers,
                                  onTap: () => _market.setFilter(
                                    MarketFilterMode.gainers,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _FilterChipButton(
                                  label:
                                      'Losers (${_market.decliningCount.value})',
                                  selected:
                                      _market.filterMode.value ==
                                      MarketFilterMode.losers,
                                  onTap: () => _market.setFilter(
                                    MarketFilterMode.losers,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Live rows list — each row updates independently via its own Obx
                  Obx(() {
                    // Re-evaluate filtered list when search/filter/breadth changes.
                    _market.searchQuery.value;
                    _market.filterMode.value;
                    if (_market.filterMode.value != MarketFilterMode.all) {
                      _market.advancingCount.value;
                      _market.decliningCount.value;
                    }
                    final symbols = _market.filteredSymbols;

                    if (symbols.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'No stocks match your current filter.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                      sliver: SliverList.separated(
                        itemCount: symbols.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 9),
                        itemBuilder: (context, index) {
                          final symbol = symbols[index];
                          return StockQuoteRow(
                            key: ValueKey('market_$symbol'),
                            symbol: symbol,
                            showSparkline:
                                MediaQuery.sizeOf(context).width >= 355,
                            onTap: () => _home.openTradeTicket(symbol),
                          );
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LivePulseBadge extends StatefulWidget {
  const _LivePulseBadge();

  @override
  State<_LivePulseBadge> createState() => _LivePulseBadgeState();
}

class _LivePulseBadgeState extends State<_LivePulseBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MockMarketFeedService>();
    return Obx(() {
      final paused = feed.isPaused.value;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: paused
                  ? const AlwaysStoppedAnimation<double>(1)
                  : Tween<double>(begin: 0.35, end: 1.0).animate(_ctrl),
              child: Container(
                width: 6.5,
                height: 6.5,
                decoration: BoxDecoration(
                  color: paused
                      ? const Color(0xFFFCD34D)
                      : const Color(0xFF4ADE80),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 4.5),
            Text(
              paused ? 'PAUSED' : 'LIVE',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _BreadthItem extends StatelessWidget {
  const _BreadthItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _FeedControlCard extends StatelessWidget {
  const _FeedControlCard({required this.market});

  final MarketController market;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        gradient: AppColors.softMintGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.emeraldBright.withValues(alpha: 0.28),
        ),
      ),
      child: Obx(() {
        final rate = market.marketFeed.ticksPerStockPerSec.value;
        final totalTarget = (rate * 10).round();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 17,
                  color: AppColors.emeraldDeep,
                ),
                const SizedBox(width: 5),
                const Expanded(
                  child: Text(
                    'Mock Feed Speed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: rate >= 5.0
                        ? AppColors.warningSurface
                        : AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${rate.toStringAsFixed(rate % 1 == 0 ? 0 : 1)}/s/stock · $totalTarget/s',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: rate >= 5.0
                          ? const Color(0xFFB45309)
                          : AppColors.forestDark,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: FeedSpeedPreset.values.map((preset) {
                final active = (rate - preset.ticksPerStockPerSec).abs() < 0.05;
                final isStress = preset == FeedSpeedPreset.stress;
                return InkWell(
                  onTap: () => market.setPreset(preset),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? (isStress
                                ? AppColors.warning
                                : AppColors.emeraldPrimary)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? Colors.transparent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      isStress ? 'Stress 60/s' : preset.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: rate >= 5.0
                    ? AppColors.warning
                    : AppColors.emeraldPrimary,
                inactiveTrackColor: AppColors.border,
                thumbColor: rate >= 5.0
                    ? AppColors.warning
                    : AppColors.emeraldDeep,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                min: 0.5,
                max: 10.0,
                divisions: 19,
                value: rate.clamp(0.5, 10.0),
                onChanged: market.setTickRate,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.emeraldDeep : AppColors.surface,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected ? AppColors.emeraldDeep : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
