import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/money.dart';
import '../../controllers/watchlist_controller.dart';
import '../../models/stock_model.dart';
import '../../services/mock_market_feed_service.dart';
import 'stock_avatar.dart';


class StockPickerSheet extends StatefulWidget {
  const StockPickerSheet({
    super.key,
    required this.watchlistId,
    required this.watchlistName,
  });

  final String watchlistId;
  final String watchlistName;

  static Future<void> show({
    required BuildContext context,
    required String watchlistId,
    required String watchlistName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StockPickerSheet(
        watchlistId: watchlistId,
        watchlistName: watchlistName,
      ),
    );
  }

  @override
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final WatchlistController _watchlistCtrl = Get.find<WatchlistController>();
  final MockMarketFeedService _feed = Get.find<MockMarketFeedService>();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;
    final filtered = StockCatalog.all.where((stock) {
      if (_query.isEmpty) return true;
      final q = _query.toUpperCase();
      return stock.symbol.contains(q) ||
          stock.companyName.toUpperCase().contains(q) ||
          stock.sector.toUpperCase().contains(q);
    }).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderStrong,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Stocks',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to add or remove from "${widget.watchlistName}"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.emeraldDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search RELIANCE, TCS, banking...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                MediaQuery.paddingOf(context).bottom + 20,
              ),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final stock = filtered[index];
                return Obx(() {
                  final wl = _watchlistCtrl.watchlists.firstWhereOrNull(
                    (w) => w.id == widget.watchlistId,
                  );
                  final isAdded = wl?.symbols.contains(stock.symbol) ?? false;
                  final quote = _feed.quoteRx(stock.symbol).value;
                  final isPos = quote.isPositive;

                  return InkWell(
                    onTap: () => _watchlistCtrl.toggleSymbol(
                      widget.watchlistId,
                      stock.symbol,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isAdded ? AppColors.mintTint : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isAdded
                              ? AppColors.emeraldPrimary.withValues(alpha: 0.5)
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          StockAvatar(stock: stock, size: 38),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stock.symbol,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${stock.companyName} · ${stock.sector}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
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
                                Money.format(quote.ltpPaise),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                              Text(
                                Money.formatPercent(
                                  quote.changePaise,
                                  quote.previousClosePaise,
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isPos
                                      ? AppColors.gain
                                      : AppColors.loss,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 160),
                            child: isAdded
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    key: ValueKey('added'),
                                    color: AppColors.emeraldPrimary,
                                    size: 25,
                                  )
                                : const Icon(
                                    Icons.add_circle_outline_rounded,
                                    key: ValueKey('add'),
                                    color: AppColors.textMuted,
                                    size: 25,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
