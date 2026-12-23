import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../models/auto_trade_rule_model.dart';
import '../../services/mock_market_feed_service.dart';


class LivePriceChart extends StatelessWidget {
  const LivePriceChart({
    super.key,
    required this.symbol,
    this.activeRules = const [],
    this.previewTargetPaise,
    this.previewIsBuy = true,
  });

  final String symbol;
  final List<AutoTradeRuleModel> activeRules;
  final int? previewTargetPaise;
  final bool previewIsBuy;

  @override
  Widget build(BuildContext context) {
    final feed = Get.find<MockMarketFeedService>();

    return RepaintBoundary(
      child: Obx(() {
        final quote = feed.quoteRx(symbol).value;
        feed.historyVersionRx(symbol).value;
        final points = feed.historyPoints(symbol);
        final isPos = quote.isPositive;
        final lineColor = isPos ? AppColors.gain : AppColors.loss;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.show_chart_rounded, size: 16, color: lineColor),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Live Price Chart',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${points.length} ticks',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emeraldDeep,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 138,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _DetailedPriceChartPainter(
                      points: points,
                      previousClosePaise: quote.previousClosePaise,
                      lineColor: lineColor,
                      activeRules: activeRules,
                      previewTargetPaise: previewTargetPaise,
                      previewIsBuy: previewIsBuy,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ChartStat(
                            label: 'Day Low',
                            value: Money.format(quote.dayLowPaise),
                          ),
                        ),
                        Expanded(
                          child: _ChartStat(
                            label: 'Prev Close',
                            value: Money.format(quote.previousClosePaise),
                            align: CrossAxisAlignment.center,
                          ),
                        ),
                        Expanded(
                          child: _ChartStat(
                            label: 'Day High',
                            value: Money.format(quote.dayHighPaise),
                            align: CrossAxisAlignment.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (previewTargetPaise != null || activeRules.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      const _LegendDot(
                        color: AppColors.textMuted,
                        label: 'Prev Close',
                      ),
                      if (previewTargetPaise != null)
                        _LegendDot(
                          color: previewIsBuy
                              ? AppColors.emeraldDeep
                              : AppColors.loss,
                          label: 'Target ${Money.format(previewTargetPaise!)}',
                        ),
                      if (activeRules.isNotEmpty)
                        _LegendDot(
                          color: AppColors.warning,
                          label:
                              '${activeRules.length} Active Trigger${activeRules.length == 1 ? '' : 's'}',
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _ChartStat extends StatelessWidget {
  const _ChartStat({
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
            fontSize: 10,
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
              fontSize: 12,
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 2.5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _DetailedPriceChartPainter extends CustomPainter {
  _DetailedPriceChartPainter({
    required this.points,
    required this.previousClosePaise,
    required this.lineColor,
    required this.activeRules,
    required this.previewTargetPaise,
    required this.previewIsBuy,
  });

  final List<int> points;
  final int previousClosePaise;
  final Color lineColor;
  final List<AutoTradeRuleModel> activeRules;
  final int? previewTargetPaise;
  final bool previewIsBuy;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    var minVal = previousClosePaise;
    var maxVal = previousClosePaise;
    for (final p in points) {
      if (p < minVal) minVal = p;
      if (p > maxVal) maxVal = p;
    }
    if (previewTargetPaise != null) {
      if (previewTargetPaise! < minVal) minVal = previewTargetPaise!;
      if (previewTargetPaise! > maxVal) maxVal = previewTargetPaise!;
    }
    for (final rule in activeRules) {
      if (rule.targetPricePaise < minVal) minVal = rule.targetPricePaise;
      if (rule.targetPricePaise > maxVal) maxVal = rule.targetPricePaise;
    }

    final rawSpan = (maxVal - minVal).clamp(50, 1 << 50);
    final pad = (rawSpan * 0.14).round();
    final plotMin = minVal - pad;
    final plotMax = maxVal + pad;
    final plotSpan = (plotMax - plotMin).clamp(1, 1 << 50);

    const topPad = 8.0;
    const bottomPad = 8.0;
    const rightGutter = 6.0;
    final plotWidth = size.width - rightGutter;
    final plotHeight = size.height - topPad - bottomPad;

    double yFor(int paise) {
      final norm = (paise - plotMin) / plotSpan;
      return size.height - bottomPad - (norm * plotHeight);
    }

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.65)
      ..strokeWidth = 0.8;
    for (var i = 0; i <= 2; i++) {
      final y = topPad + (plotHeight * i / 2);
      canvas.drawLine(Offset(0, y), Offset(plotWidth, y), gridPaint);
    }

    // Previous-close dashed baseline
    _drawDashedLine(
      canvas,
      y: yFor(previousClosePaise),
      width: plotWidth,
      color: AppColors.textMuted.withValues(alpha: 0.7),
      strokeWidth: 1.1,
    );

    // Active trigger dashed lines
    for (final rule in activeRules) {
      _drawDashedLine(
        canvas,
        y: yFor(rule.targetPricePaise),
        width: plotWidth,
        color: AppColors.warning.withValues(alpha: 0.85),
        strokeWidth: 1.2,
      );
    }

    // Current draft target line preview
    if (previewTargetPaise != null) {
      _drawDashedLine(
        canvas,
        y: yFor(previewTargetPaise!),
        width: plotWidth,
        color: previewIsBuy ? AppColors.emeraldDeep : AppColors.loss,
        strokeWidth: 1.5,
      );
    }

    // Smooth price line path
    final stepX = plotWidth / (points.length - 1);
    final linePath = Path();
    Offset lastPt = Offset.zero;
    for (var i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = yFor(points[i]);
      lastPt = Offset(x, y);
      if (i == 0) {
        linePath.moveTo(x, y);
      } else {
        linePath.lineTo(x, y);
      }
    }

    final fillPath = Path.from(linePath)
      ..lineTo(plotWidth, size.height - bottomPad)
      ..lineTo(0, size.height - bottomPad)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, topPad, plotWidth, plotHeight));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    // Endpoint glow + dot
    canvas.drawCircle(
      lastPt,
      6.5,
      Paint()..color = lineColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(lastPt, 3.5, Paint()..color = lineColor);
    canvas.drawCircle(lastPt, 1.6, Paint()..color = Colors.white);
  }

  void _drawDashedLine(
    Canvas canvas, {
    required double y,
    required double width,
    required Color color,
    required double strokeWidth,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    var x = 0.0;
    while (x < width) {
      final end = (x + dashWidth).clamp(0.0, width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DetailedPriceChartPainter old) {
    if (old.lineColor != lineColor ||
        old.previousClosePaise != previousClosePaise ||
        old.previewTargetPaise != previewTargetPaise ||
        old.previewIsBuy != previewIsBuy ||
        old.activeRules.length != activeRules.length ||
        old.points.length != points.length) {
      return true;
    }
    for (var i = 0; i < points.length; i++) {
      if (old.points[i] != points[i]) return true;
    }
    return false;
  }
}
