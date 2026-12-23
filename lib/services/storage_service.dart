import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auto_trade_rule_model.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';
import '../models/watchlist_model.dart';


class StorageService extends GetxService {
  late final SharedPreferences _prefs;

  static const String _keyFeedRate = 'tp_feed_rate_per_stock_v1';
  static const String _keyActiveWatchlistPrefix = 'tp_active_wl_';
  static const String _keyWatchlistsPrefix = 'tp_watchlists_';
  static const String _keyWalletPrefix = 'tp_wallet_paise_';
  static const String _keyHoldingsPrefix = 'tp_holdings_';
  static const String _keyOrdersPrefix = 'tp_orders_';
  static const String _keyAutoRulesPrefix = 'tp_auto_rules_';


  static const int defaultWalletPaise = 50000000;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  StorageService initWith(SharedPreferences prefs) {
    _prefs = prefs;
    return this;
  }

  String _scopeKey(String prefix, String userEmail) {
    final normalized = userEmail.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '_',
    );
    return '$prefix${normalized.isEmpty ? 'guest' : normalized}';
  }

  // ---- Feed rate ----

  double readFeedRate() => _prefs.getDouble(_keyFeedRate) ?? 1.0;

  Future<void> saveFeedRate(double ticksPerStockPerSec) async {
    await _prefs.setDouble(_keyFeedRate, ticksPerStockPerSec);
  }

  // ---- Watchlists ----

  List<WatchlistModel>? readWatchlists(String userEmail) {
    final raw = _prefs.getString(_scopeKey(_keyWatchlistsPrefix, userEmail));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(WatchlistModel.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveWatchlists(
    String userEmail,
    List<WatchlistModel> watchlists,
  ) async {
    final encoded = jsonEncode(watchlists.map((w) => w.toJson()).toList());
    await _prefs.setString(_scopeKey(_keyWatchlistsPrefix, userEmail), encoded);
  }

  String? readActiveWatchlistId(String userEmail) {
    return _prefs.getString(_scopeKey(_keyActiveWatchlistPrefix, userEmail));
  }

  Future<void> saveActiveWatchlistId(String userEmail, String? id) async {
    final key = _scopeKey(_keyActiveWatchlistPrefix, userEmail);
    if (id == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, id);
    }
  }

  // ---- Wallet ----

  int readWalletPaise(String userEmail) {
    return _prefs.getInt(_scopeKey(_keyWalletPrefix, userEmail)) ??
        defaultWalletPaise;
  }

  Future<void> saveWalletPaise(String userEmail, int balancePaise) async {
    await _prefs.setInt(_scopeKey(_keyWalletPrefix, userEmail), balancePaise);
  }

  // ---- Holdings ----

  List<HoldingModel> readHoldings(String userEmail) {
    final raw = _prefs.getString(_scopeKey(_keyHoldingsPrefix, userEmail));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(HoldingModel.fromJson)
          .where((h) => h.symbol.isNotEmpty && h.quantity > 0)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHoldings(
    String userEmail,
    List<HoldingModel> holdings,
  ) async {
    final encoded = jsonEncode(holdings.map((h) => h.toJson()).toList());
    await _prefs.setString(_scopeKey(_keyHoldingsPrefix, userEmail), encoded);
  }

  // ---- Orders ----

  List<OrderModel> readOrders(String userEmail) {
    final raw = _prefs.getString(_scopeKey(_keyOrdersPrefix, userEmail));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(OrderModel.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveOrders(String userEmail, List<OrderModel> orders) async {
    final encoded = jsonEncode(orders.map((o) => o.toJson()).toList());
    await _prefs.setString(_scopeKey(_keyOrdersPrefix, userEmail), encoded);
  }

  // ---- Auto-trade rules ----

  List<AutoTradeRuleModel> readAutoRules(String userEmail) {
    final raw = _prefs.getString(_scopeKey(_keyAutoRulesPrefix, userEmail));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AutoTradeRuleModel.fromJson)
          .where((r) => r.symbol.isNotEmpty && r.quantity > 0)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAutoRules(
    String userEmail,
    List<AutoTradeRuleModel> rules,
  ) async {
    final encoded = jsonEncode(rules.map((r) => r.toJson()).toList());
    await _prefs.setString(_scopeKey(_keyAutoRulesPrefix, userEmail), encoded);
  }
}
