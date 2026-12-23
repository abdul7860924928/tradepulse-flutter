import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme/app_colors.dart';
import '../app/utils/money.dart';
import '../models/auto_trade_rule_model.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';
import '../models/stock_model.dart';
import '../services/mock_market_feed_service.dart';
import '../services/storage_service.dart';

enum HoldingSortMode {
  pnlDesc('P&L High → Low'),
  pnlAsc('P&L Low → High'),
  symbolAsc('Symbol A → Z'),
  currentValueDesc('Value High → Low');

  const HoldingSortMode(this.label);
  final String label;
}


class PortfolioController extends GetxController {
  PortfolioController({
    MockMarketFeedService? marketFeed,
    StorageService? storage,
  }) : marketFeed = marketFeed ?? Get.find<MockMarketFeedService>(),
       _storage = storage ?? Get.find<StorageService>();

  final MockMarketFeedService marketFeed;
  final StorageService _storage;

  final RxInt walletBalancePaise = StorageService.defaultWalletPaise.obs;
  final RxMap<String, HoldingModel> holdingsMap = <String, HoldingModel>{}.obs;
  final RxList<String> sortedHoldingSymbols = <String>[].obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<AutoTradeRuleModel> autoRules = <AutoTradeRuleModel>[].obs;
  final Rx<HoldingSortMode> sortMode = HoldingSortMode.pnlDesc.obs;

  // Exact integer paise aggregates (always equal sum of individual holding rows).
  final RxInt totalInvestedPaise = 0.obs;
  final RxInt totalCurrentValuePaise = 0.obs;
  final RxInt totalPnlPaise = 0.obs;

  String _userEmail = 'guest';
  bool _evaluatingRules = false;
  late final StockTickListener _tickListener;

  @override
  void onInit() {
    super.onInit();
    _tickListener = _onPriceTick;
    marketFeed.addTickListener(_tickListener);
  }

  @override
  void onClose() {
    marketFeed.removeTickListener(_tickListener);
    super.onClose();
  }

  void loadForUser(String userEmail) {
    _userEmail = userEmail.trim().toLowerCase();
    walletBalancePaise.value = _storage.readWalletPaise(_userEmail);

    final loadedHoldings = _storage.readHoldings(_userEmail);
    holdingsMap.clear();
    for (final h in loadedHoldings) {
      holdingsMap[h.symbol] = h;
    }

    orders.assignAll(_storage.readOrders(_userEmail));
    autoRules.assignAll(_storage.readAutoRules(_userEmail));
    _recomputeTotals();
    _recomputeSortOrder(forceNotify: true);
  }

  int get activeAutoRuleCount => autoRules.where((r) => r.isActive).length;

  List<AutoTradeRuleModel> rulesForSymbol(String symbol) =>
      autoRules.where((r) => r.symbol == symbol).toList();

  int heldQuantity(String symbol) => holdingsMap[symbol]?.quantity ?? 0;

  HoldingModel? holdingFor(String symbol) => holdingsMap[symbol];

  void setSortMode(HoldingSortMode mode) {
    if (sortMode.value == mode) return;
    sortMode.value = mode;
    _recomputeSortOrder(forceNotify: true);
  }


  Future<({OrderModel? order, String? error})> executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      return (order: null, error: 'Quantity must be a positive whole number.');
    }

    final execPricePaise = marketFeed.ltpPaise(symbol);
    final totalValuePaise = Money.multiply(quantity, execPricePaise);

    if (side == OrderSide.buy) {
      if (totalValuePaise > walletBalancePaise.value) {
        return (
          order: null,
          error:
              'Insufficient balance. Required ${Money.format(totalValuePaise)}, available ${Money.format(walletBalancePaise.value)}.',
        );
      }

      walletBalancePaise.value -= totalValuePaise;
      final existing = holdingsMap[symbol];
      if (existing == null) {
        holdingsMap[symbol] = HoldingModel(
          symbol: symbol,
          quantity: quantity,
          totalInvestedPaise: totalValuePaise,
        );
      } else {
        holdingsMap[symbol] = existing.addBuy(
          buyQty: quantity,
          execPricePaise: execPricePaise,
        );
      }
    } else {
      final existing = holdingsMap[symbol];
      final availableQty = existing?.quantity ?? 0;
      if (existing == null || quantity > availableQty) {
        return (
          order: null,
          error:
              'Cannot sell $quantity share${quantity == 1 ? '' : 's'}. You currently hold $availableQty.',
        );
      }

      walletBalancePaise.value += totalValuePaise;
      final remaining = existing.applySell(sellQty: quantity);
      if (remaining == null) {
        holdingsMap.remove(symbol);
      } else {
        holdingsMap[symbol] = remaining;
      }
    }

    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      executedPricePaise: execPricePaise,
      totalValuePaise: totalValuePaise,
      status: OrderStatus.executed,
      executedAt: DateTime.now(),
    );

    orders.insert(0, order);
    _recomputeTotals();
    _recomputeSortOrder(forceNotify: true);
    await _persistAll();

    return (order: order, error: null);
  }


  Future<void> topUpDemoWallet({int amountPaise = 10000000}) async {
    walletBalancePaise.value += amountPaise;
    await _storage.saveWalletPaise(_userEmail, walletBalancePaise.value);
  }


  Future<({AutoTradeRuleModel? rule, String? error})> createAutoRule({
    required String symbol,
    required OrderSide side,
    required int targetPricePaise,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      return (rule: null, error: 'Quantity must be a positive whole number.');
    }
    if (targetPricePaise <= 0) {
      return (rule: null, error: 'Trigger price must be greater than ₹0.00.');
    }

    final condition = side == OrderSide.buy
        ? AutoRuleCondition.atOrBelow
        : AutoRuleCondition.atOrAbove;

    final rule = AutoTradeRuleModel(
      id: 'AUTO-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      symbol: symbol,
      side: side,
      condition: condition,
      targetPricePaise: targetPricePaise,
      quantity: quantity,
      status: AutoRuleStatus.active,
      createdAt: DateTime.now(),
    );

    autoRules.insert(0, rule);
    await _storage.saveAutoRules(_userEmail, autoRules.toList());

    // Immediately evaluate against current LTP so "already met" rules trigger cleanly.
    _evaluateAutoRules(marketFeed.quote(symbol));

    return (
      rule: autoRules.firstWhereOrNull((r) => r.id == rule.id) ?? rule,
      error: null,
    );
  }

  Future<void> cancelAutoRule(String ruleId) async {
    final idx = autoRules.indexWhere((r) => r.id == ruleId);
    if (idx == -1) return;
    if (!autoRules[idx].isActive) return;

    autoRules[idx] = autoRules[idx].copyWith(status: AutoRuleStatus.cancelled);
    await _storage.saveAutoRules(_userEmail, autoRules.toList());
  }

  Future<void> removeAutoRule(String ruleId) async {
    autoRules.removeWhere((r) => r.id == ruleId);
    await _storage.saveAutoRules(_userEmail, autoRules.toList());
  }

  void _onPriceTick(StockQuote quote) {
    // 1. Evaluate any active Auto Buy / Auto Sell triggers for this symbol.
    if (!_evaluatingRules &&
        autoRules.any((r) => r.isActive && r.symbol == quote.symbol)) {
      _evaluateAutoRules(quote);
    }

    // 2. Ignore ticks for symbols not held — zero overhead for Holdings list!
    if (!holdingsMap.containsKey(quote.symbol)) return;

    _recomputeTotals();
    if (sortMode.value != HoldingSortMode.symbolAsc) {
      _recomputeSortOrder(forceNotify: false);
    }
  }


  void _evaluateAutoRules(StockQuote quote) {
    _evaluatingRules = true;
    try {
      final matches = <int>[];
      for (var i = 0; i < autoRules.length; i++) {
        final rule = autoRules[i];
        if (rule.symbol == quote.symbol && rule.matchesPrice(quote.ltpPaise)) {
          matches.add(i);
        }
      }
      if (matches.isEmpty) return;

      var dirty = false;
      for (final idx in matches) {
        final rule = autoRules[idx];
        final execPricePaise = quote.ltpPaise;
        final totalValuePaise = Money.multiply(rule.quantity, execPricePaise);
        final now = DateTime.now();

        if (rule.side == OrderSide.buy) {
          if (totalValuePaise > walletBalancePaise.value) {
            autoRules[idx] = rule.copyWith(
              status: AutoRuleStatus.failed,
              triggeredAt: now,
              failureReason:
                  'Insufficient balance (needed ${Money.format(totalValuePaise)})',
            );
            dirty = true;
            _notifyAutoRule(
              title: 'Auto Buy Skipped · ${rule.symbol}',
              message:
                  'Price hit ${Money.format(execPricePaise)}, but cash balance was insufficient.',
              isSuccess: false,
            );
            continue;
          }

          walletBalancePaise.value -= totalValuePaise;
          final existing = holdingsMap[rule.symbol];
          holdingsMap[rule.symbol] = existing == null
              ? HoldingModel(
                  symbol: rule.symbol,
                  quantity: rule.quantity,
                  totalInvestedPaise: totalValuePaise,
                )
              : existing.addBuy(
                  buyQty: rule.quantity,
                  execPricePaise: execPricePaise,
                );
        } else {
          final existing = holdingsMap[rule.symbol];
          final held = existing?.quantity ?? 0;
          if (existing == null || rule.quantity > held) {
            autoRules[idx] = rule.copyWith(
              status: AutoRuleStatus.failed,
              triggeredAt: now,
              failureReason:
                  'Insufficient holding (tried ${rule.quantity}, held $held)',
            );
            dirty = true;
            _notifyAutoRule(
              title: 'Auto Sell Skipped · ${rule.symbol}',
              message:
                  'Price hit ${Money.format(execPricePaise)}, but only $held shares held.',
              isSuccess: false,
            );
            continue;
          }

          walletBalancePaise.value += totalValuePaise;
          final remaining = existing.applySell(sellQty: rule.quantity);
          if (remaining == null) {
            holdingsMap.remove(rule.symbol);
          } else {
            holdingsMap[rule.symbol] = remaining;
          }
        }

        // Log executed order from the auto-trigger.
        final order = OrderModel(
          id: 'AUTO-${now.millisecondsSinceEpoch.toString().substring(6)}',
          symbol: rule.symbol,
          side: rule.side,
          quantity: rule.quantity,
          executedPricePaise: execPricePaise,
          totalValuePaise: totalValuePaise,
          status: OrderStatus.executed,
          executedAt: now,
        );
        orders.insert(0, order);
        autoRules[idx] = rule.copyWith(
          status: AutoRuleStatus.triggered,
          triggeredAt: now,
          executedPricePaise: execPricePaise,
        );
        dirty = true;

        _notifyAutoRule(
          title:
              'Auto ${rule.isBuy ? 'Buy' : 'Sell'} Executed · ${rule.symbol}',
          message:
              '${rule.quantity} share${rule.quantity == 1 ? '' : 's'} @ ${Money.format(execPricePaise)}',
          isSuccess: true,
        );
      }

      if (dirty) {
        _recomputeTotals();
        _recomputeSortOrder(forceNotify: true);
        _persistAll();
      }
    } finally {
      _evaluatingRules = false;
    }
  }

  void _notifyAutoRule({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    if (Get.overlayContext == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(14),
      backgroundColor: isSuccess ? AppColors.forestDark : AppColors.lossDark,
      colorText: Colors.white,
      icon: Icon(
        isSuccess ? Icons.bolt_rounded : Icons.warning_amber_rounded,
        color: Colors.white,
      ),
    );
  }


  void _recomputeTotals() {
    var invested = 0;
    var current = 0;
    var pnl = 0;

    for (final holding in holdingsMap.values) {
      final ltp = marketFeed.ltpPaise(holding.symbol);
      final rowCurrent = holding.currentValuePaise(ltp);
      final rowPnl = rowCurrent - holding.totalInvestedPaise;
      invested += holding.totalInvestedPaise;
      current += rowCurrent;
      pnl += rowPnl;
    }

    if (totalInvestedPaise.value != invested) {
      totalInvestedPaise.value = invested;
    }
    if (totalCurrentValuePaise.value != current) {
      totalCurrentValuePaise.value = current;
    }
    if (totalPnlPaise.value != pnl) totalPnlPaise.value = pnl;
  }

  /// Only mutates [sortedHoldingSymbols] when the visual order actually changes.
  void _recomputeSortOrder({required bool forceNotify}) {
    final next = holdingsMap.keys.toList();
    final mode = sortMode.value;

    next.sort((a, b) {
      final ha = holdingsMap[a]!;
      final hb = holdingsMap[b]!;
      final ltpA = marketFeed.ltpPaise(a);
      final ltpB = marketFeed.ltpPaise(b);

      final cmp = switch (mode) {
        HoldingSortMode.pnlDesc =>
          hb.pnlPaise(ltpB).compareTo(ha.pnlPaise(ltpA)),
        HoldingSortMode.pnlAsc =>
          ha.pnlPaise(ltpA).compareTo(hb.pnlPaise(ltpB)),
        HoldingSortMode.symbolAsc => a.compareTo(b),
        HoldingSortMode.currentValueDesc =>
          hb.currentValuePaise(ltpB).compareTo(ha.currentValuePaise(ltpA)),
      };
      return cmp != 0 ? cmp : a.compareTo(b);
    });

    if (forceNotify || !listEquals(sortedHoldingSymbols, next)) {
      sortedHoldingSymbols.assignAll(next);
    }
  }

  Future<void> _persistAll() async {
    await Future.wait([
      _storage.saveWalletPaise(_userEmail, walletBalancePaise.value),
      _storage.saveHoldings(_userEmail, holdingsMap.values.toList()),
      _storage.saveOrders(_userEmail, orders.toList()),
      _storage.saveAutoRules(_userEmail, autoRules.toList()),
    ]);
  }
}
