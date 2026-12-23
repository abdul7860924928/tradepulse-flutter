import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../models/stock_model.dart';
import '../../services/mock_market_feed_service.dart';
import 'mini_sparkline.dart';
import 'stock_avatar.dart';


class StockQuoteRow extends StatefulWidget {
  const StockQuoteRow({
    super.key,
    required this.symbol,
    required this.onTap,
    this.showSparkline = false,
    this.trailing,
    this.leading,
    this.compact = false,
    this.showDivider = false,
  });

  final String symbol;
  final VoidCallback onTap;
  final bool showSparkline;
  final Widget? trailing;
  final Widget? leading;
  final bool compact;
  final bool showDivider;

  @override
  State<StockQuoteRow> createState() => _StockQuoteRowState();
}

class _StockQuoteRowState extends State<StockQuoteRow>
    with SingleTickerProviderStateMixin {
  late final MockMarketFeedService _feed;
  late final AnimationController _flashController;
  late final Animation<double> _flashOpacity;

  int _lastSeenSequence = -1;
  TickDirection _flashDirection = TickDirection.flat;

  @override
  void initState() {
    super.initState();
    _feed = Get.find<MockMarketFeedService>();
    _lastSeenSequence = _feed.quote(widget.symbol).tickSequence;

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _flashOpacity = CurvedAnimation(
      parent: _flashController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant StockQuoteRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.symbol != widget.symbol) {
      _lastSeenSequence = _feed.quote(widget.symbol).tickSequence;
      _flashDirection = TickDirection.flat;
      _flashController.value = 0;
    }
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  void _triggerFlashIfNewTick(StockQuote quote) {
    if (quote.tickSequence == _lastSeenSequence) return;
    _lastSeenSequence = quote.tickSequence;
    if (quote.lastDirection == TickDirection.flat) return;

    _flashDirection = quote.lastDirection;
    _flashController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final stock = StockCatalog.find(widget.symbol);
    if (stock == null) return const SizedBox.shrink();

    return RepaintBoundary(
      child: Obx(() {
        final quote = _feed.quoteRx(widget.symbol).value;
        _triggerFlashIfNewTick(quote);

        final isPos = quote.isPositive;
        final changeColor = isPos ? AppColors.gain : AppColors.loss;
        final flashColor = _flashDirection == TickDirection.up
            ? AppColors.gainFlash
            : (_flashDirection == TickDirection.down
                  ? AppColors.lossFlash
                  : Colors.transparent);

        final rowContent = AnimatedBuilder(
          animation: _flashOpacity,
          builder: (context, child) {
            final intensity = 1.0 - _flashOpacity.value;
            final tint =
                intensity > 0.01 && _flashDirection != TickDirection.flat
                ? flashColor.withValues(alpha: intensity * 0.65)
                : AppColors.surface;
            return Container(
              decoration: BoxDecoration(
                color: tint,
                borderRadius: widget.showDivider
                    ? BorderRadius.zero
                    : BorderRadius.circular(16),
                border: widget.showDivider
                    ? const Border(bottom: BorderSide(color: AppColors.border))
                    : Border.all(
                        color:
                            intensity > 0.15 &&
                                _flashDirection != TickDirection.flat
                            ? (_flashDirection == TickDirection.up
                                  ? AppColors.gain.withValues(
                                      alpha: 0.35 * intensity,
                                    )
                                  : AppColors.loss.withValues(
                                      alpha: 0.35 * intensity,
                                    ))
                            : AppColors.border,
                      ),
              ),
              child: child,
            );
          },
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: widget.showDivider
                  ? BorderRadius.zero
                  : BorderRadius.circular(16),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 12 : 14,
                  vertical: widget.compact ? 10 : 12,
                ),
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: 4),
                    ],
                    StockAvatar(stock: stock, size: widget.compact ? 38 : 42),
                    const SizedBox(width: 11),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  stock.symbol,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  stock.exchange,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2.5),
                          Text(
                            stock.companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.showSparkline) ...[
                      const SizedBox(width: 8),
                      Obx(() {
                        // Track history buffer changes only for this symbol.
                        _feed.historyVersionRx(widget.symbol).value;
                        return MiniSparkline(
                          points: _feed.historyPoints(widget.symbol),
                          isPositive: isPos,
                          width: 48,
                          height: 26,
                        );
                      }),
                    ],
                    const SizedBox(width: 10),
                    Flexible(
                      flex: 4,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (quote.lastDirection != TickDirection.flat)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 2),
                                    child: Icon(
                                      quote.lastDirection == TickDirection.up
                                          ? Icons.arrow_drop_up_rounded
                                          : Icons.arrow_drop_down_rounded,
                                      size: 16,
                                      color:
                                          quote.lastDirection ==
                                              TickDirection.up
                                          ? AppColors.gain
                                          : AppColors.loss,
                                    ),
                                  ),
                                Text(
                                  Money.format(quote.ltpPaise),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: isPos
                                    ? AppColors.gainSurface
                                    : AppColors.lossSurface,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                '${Money.format(quote.changePaise, showSymbol: false, showSign: true)} (${Money.formatPercent(quote.changePaise, quote.previousClosePaise)})',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: changeColor,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 4),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        );

        return rowContent;
      }),
    );
  }
}
