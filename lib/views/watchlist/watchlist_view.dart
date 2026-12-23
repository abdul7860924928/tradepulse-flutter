import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/utils/responsive.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../models/watchlist_model.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/stock_picker_sheet.dart';
import '../widgets/stock_quote_row.dart';

/// Feature 1: Multiple persistent watchlists with create/rename/delete,
/// stock picker, drag-and-drop reordering, and exact live symbol binding.
class WatchlistView extends StatelessWidget {
  const WatchlistView({super.key});

  Future<void> _showNameDialog({
    required BuildContext context,
    required String title,
    required String actionLabel,
    String initialValue = '',
    required String? Function(String name) onSubmit,
  }) async {
    final textCtrl = TextEditingController(text: initialValue);
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: textCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'e.g. Swing Trades, IT Leaders',
                  errorText: error,
                ),
                onSubmitted: (_) {
                  final res = onSubmit(textCtrl.text);
                  if (res == null) {
                    Navigator.of(ctx).pop();
                  } else {
                    setState(() => error = res);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                final res = onSubmit(textCtrl.text);
                if (res == null) {
                  Navigator.of(ctx).pop();
                } else {
                  setState(() => error = res);
                }
              },
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
    textCtrl.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WatchlistController controller,
    WatchlistModel wl,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Watchlist?'),
        content: Text(
          'Are you sure you want to delete "${wl.name}" and its ${wl.symbols.length} saved stock${wl.symbols.length == 1 ? '' : 's'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.loss),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      controller.deleteWatchlist(wl.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wlCtrl = Get.find<WatchlistController>();
    final home = Get.find<HomeController>();
    final topPad = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        // Header with emerald gradient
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
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Watchlists',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Long-press & drag to reorder · Tap to trade',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.2,
                            ),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.32),
                              ),
                            ),
                          ),
                          onPressed: () => _showNameDialog(
                            context: context,
                            title: 'New Watchlist',
                            actionLabel: 'Create',
                            onSubmit: wlCtrl.createWatchlist,
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text(
                            'New',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Obx(() {
                      if (wlCtrl.watchlists.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final activeId = wlCtrl.activeWatchlist?.id;
                      return SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: wlCtrl.watchlists.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final wl = wlCtrl.watchlists[index];
                            final selected = wl.id == activeId;
                            return InkWell(
                              onTap: () => wlCtrl.selectWatchlist(wl.id),
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      wl.name,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? AppColors.forestDark
                                            : Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.mintSoft
                                            : Colors.white.withValues(
                                                alpha: 0.22,
                                              ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${wl.symbols.length}',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? AppColors.forestDark
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Active watchlist toolbar + reorderable list
        Expanded(
          child: Responsive.centeredContainer(
            child: Obx(() {
              final active = wlCtrl.activeWatchlist;
              if (active == null) {
                return EmptyStateView(
                  icon: Icons.bookmarks_outlined,
                  title: 'No watchlists yet',
                  subtitle: 'Create a custom watchlist to group your favorite NSE stocks and monitor live prices.',
                  actionLabel: 'Create Watchlist',
                  onAction: () => _showNameDialog(
                    context: context,
                    title: 'New Watchlist',
                    actionLabel: 'Create',
                    onSubmit: wlCtrl.createWatchlist,
                  ),
                );
              }

              return Column(
                children: [
                  // Action toolbar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 10, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                active.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${active.symbols.length} of 10 stocks added',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.mintSoft,
                            foregroundColor: AppColors.forestDark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          onPressed: () => StockPickerSheet.show(
                            context: context,
                            watchlistId: active.id,
                            watchlistName: active.name,
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Manage watchlist',
                          onSelected: (value) {
                            if (value == 'rename') {
                              _showNameDialog(
                                context: context,
                                title: 'Rename Watchlist',
                                actionLabel: 'Save',
                                initialValue: active.name,
                                onSubmit: (name) =>
                                    wlCtrl.renameWatchlist(active.id, name),
                              );
                            } else if (value == 'delete') {
                              _confirmDelete(context, wlCtrl, active);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'rename',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18),
                                  SizedBox(width: 10),
                                  Text('Rename'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.loss,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Delete Watchlist',
                                    style: TextStyle(color: AppColors.loss),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Empty state or reorderable live list
                  Expanded(
                    child: active.symbols.isEmpty
                        ? EmptyStateView(
                            icon: Icons.playlist_add_rounded,
                            title: '"${active.name}" is empty',
                            subtitle: 'Pick from the 10 available NSE stocks to start tracking live ticks here.',
                            actionLabel: 'Add Stocks',
                            onAction: () => StockPickerSheet.show(
                              context: context,
                              watchlistId: active.id,
                              watchlistName: active.name,
                            ),
                          )
                        : ReorderableListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            buildDefaultDragHandles: false,
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            itemCount: active.symbols.length,
                            proxyDecorator: (child, index, animation) {
                              return Material(
                                color: Colors.transparent,
                                elevation: 8,
                                shadowColor: AppColors.forestDark.withValues(
                                  alpha: 0.18,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                child: child,
                              );
                            },
                            onReorderItem: (oldIdx, newIdx) =>
                                wlCtrl.reorderSymbols(
                                  active.id,
                                  oldIdx,
                                  newIdx,
                                  isAdjustedIndex: true,
                                ),
                            itemBuilder: (context, index) {
                              final symbol = active.symbols[index];
                              return Padding(
                                // Stable key bound to watchlist + symbol prevents
                                // any stale live-price binding after reordering.
                                key: ValueKey('${active.id}_$symbol'),
                                padding: const EdgeInsets.only(bottom: 9),
                                child: StockQuoteRow(
                                  symbol: symbol,
                                  compact: true,
                                  onTap: () => home.openTradeTicket(symbol),
                                  leading: ReorderableDragStartListener(
                                    index: index,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 2,
                                      ),
                                      child: Icon(
                                        Icons.drag_indicator_rounded,
                                        size: 20,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Remove from watchlist',
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () =>
                                        wlCtrl.removeSymbol(active.id, symbol),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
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
