import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../models/market_feed_config.dart';
import '../models/stock_model.dart';


typedef StockTickListener = void Function(StockQuote quote);


class MockMarketFeedService extends GetxService with WidgetsBindingObserver {
  MockMarketFeedService({Random? random, this.autoStart = true})
    : _random = random ?? Random();

  final Random _random;
  final bool autoStart;

  static const int maxHistoryLength = 24;

  final Map<String, Rx<StockQuote>> _quotes = {};
  final Map<String, List<int>> _history = {};
  final Map<String, RxInt> _historyVersion = {};
  final Set<StockTickListener> _listeners = {};

  final RxDouble ticksPerStockPerSec =
      FeedSpeedPreset.normal.ticksPerStockPerSec.obs;
  final RxBool isPaused = false.obs;
  final RxInt totalTicks = 0.obs;
  final RxInt measuredTicksPerSec = 0.obs;

  Timer? _tickTimer;
  Timer? _throughputTimer;
  int _ticksInCurrentSecond = 0;
  int _rotationCursor = 0;
  List<String> _rotationOrder = [];
  bool _appInForeground = true;
  bool _initialized = false;

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;

    final now = DateTime.now();
    for (final stock in StockCatalog.all) {
      // Seed realistic small open offset vs previous close (-0.8% to +0.8%).
      final openOffsetBps = (_random.nextDouble() * 160) - 80;
      final startPaise = max(
        100,
        (stock.basePricePaise * (1 + openOffsetBps / 10000)).round(),
      );
      final high = max(startPaise, stock.basePricePaise);
      final low = min(startPaise, stock.basePricePaise);

      _quotes[stock.symbol] = StockQuote(
        info: stock,
        ltpPaise: startPaise,
        previousClosePaise: stock.basePricePaise,
        dayHighPaise: high,
        dayLowPaise: low,
        lastDirection: startPaise > stock.basePricePaise
            ? TickDirection.up
            : (startPaise < stock.basePricePaise
                  ? TickDirection.down
                  : TickDirection.flat),
        tickSequence: 0,
        updatedAt: now,
      ).obs;

      // Seed compact smooth sparkline history ending at startPaise.
      final pts = <int>[];
      var cursor = stock.basePricePaise;
      for (var i = 0; i < maxHistoryLength - 1; i++) {
        final step =
            ((_random.nextDouble() * 2 - 1) * stock.basePricePaise * 0.0025)
                .round();
        cursor = max(100, cursor + step);
        pts.add(cursor);
      }
      pts.add(startPaise);
      _history[stock.symbol] = pts;
      _historyVersion[stock.symbol] = 0.obs;
    }

    _rotationOrder = StockCatalog.symbols..shuffle(_random);
  }

  @override
  void onInit() {
    super.onInit();
    _ensureInitialized();
    WidgetsBinding.instance.addObserver(this);
    if (autoStart) {
      start();
    }
  }


  void initForTest({double initialRate = 1.0}) {
    _ensureInitialized();
    ticksPerStockPerSec.value = initialRate;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appInForeground = state == AppLifecycleState.resumed;
    if (_appInForeground && !isPaused.value && autoStart) {
      _rescheduleTickTimer();
    } else if (!_appInForeground) {
      _tickTimer?.cancel();
      _tickTimer = null;
    }
  }


  Rx<StockQuote> quoteRx(String symbol) {
    _ensureInitialized();
    final rx = _quotes[symbol];
    if (rx == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown stock symbol');
    }
    return rx;
  }


  StockQuote quote(String symbol) => quoteRx(symbol).value;


  int ltpPaise(String symbol) => quote(symbol).ltpPaise;


  List<int> historyPoints(String symbol) {
    _ensureInitialized();
    return List<int>.unmodifiable(_history[symbol] ?? const <int>[]);
  }


  RxInt historyVersionRx(String symbol) {
    _ensureInitialized();
    return _historyVersion[symbol]!;
  }

  void addTickListener(StockTickListener listener) {
    _listeners.add(listener);
  }

  void removeTickListener(StockTickListener listener) {
    _listeners.remove(listener);
  }

  void start() {
    isPaused.value = false;
    _rescheduleTickTimer();
    _throughputTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      measuredTicksPerSec.value = _ticksInCurrentSecond;
      _ticksInCurrentSecond = 0;
    });
  }

  void pause() {
    isPaused.value = true;
    _tickTimer?.cancel();
    _tickTimer = null;
    measuredTicksPerSec.value = 0;
  }

  void togglePause() {
    if (isPaused.value) {
      start();
    } else {
      pause();
    }
  }

  void setPreset(FeedSpeedPreset preset) {
    setTickRate(preset.ticksPerStockPerSec);
  }


  void setTickRate(double perStockPerSec) {
    final clamped = perStockPerSec.clamp(0.5, 10.0);
    ticksPerStockPerSec.value = clamped;
    if (!isPaused.value && _appInForeground) {
      _rescheduleTickTimer();
    }
  }


  void applyPriceOverride(String symbol, int newLtpPaise) {
    _ensureInitialized();
    final safePaise = max(100, newLtpPaise);
    final current = _quotes[symbol]!.value;
    final direction = safePaise > current.ltpPaise
        ? TickDirection.up
        : (safePaise < current.ltpPaise
              ? TickDirection.down
              : TickDirection.flat);

    final updated = current.copyWith(
      ltpPaise: safePaise,
      dayHighPaise: max(current.dayHighPaise, safePaise),
      dayLowPaise: min(current.dayLowPaise, safePaise),
      lastDirection: direction,
      tickSequence: current.tickSequence + 1,
      updatedAt: DateTime.now(),
    );

    _quotes[symbol]!.value = updated;
    _appendHistory(symbol, safePaise);
    totalTicks.value += 1;
    _ticksInCurrentSecond += 1;
    for (final listener in List<StockTickListener>.of(_listeners)) {
      listener(updated);
    }
  }

  void _rescheduleTickTimer() {
    _tickTimer?.cancel();
    final totalRate = ticksPerStockPerSec.value * StockCatalog.all.length;
    final intervalMs = max(10, (1000 / totalRate).round());

    _tickTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (isPaused.value || !_appInForeground) return;
      _emitNextTick();
    });
  }

  void _emitNextTick() {
    if (_rotationCursor >= _rotationOrder.length) {
      _rotationCursor = 0;
      _rotationOrder.shuffle(_random);
    }
    final symbol = _rotationOrder[_rotationCursor++];
    final current = _quotes[symbol]!.value;

    // Gentle mean-reverting random walk around previous close so prices stay realistic.
    final prevClose = current.previousClosePaise;
    final deviationRatio = (current.ltpPaise - prevClose) / prevClose;
    final driftBias = -deviationRatio * 0.25;
    final randomShock = (_random.nextDouble() * 2 - 1) * 0.0042; // ±0.42%
    var deltaPaise = (current.ltpPaise * (randomShock + driftBias)).round();

    // Ensure ticks are meaningful integer-paise steps (multiples of 5 paise like NSE).
    deltaPaise = (deltaPaise ~/ 5) * 5;
    if (deltaPaise == 0) {
      deltaPaise = _random.nextBool() ? 5 : -5;
    }

    // Clamp intraday move within ±8% circuit band for realism.
    final minBound = (prevClose * 0.92).round();
    final maxBound = (prevClose * 1.08).round();
    final nextPaise = (current.ltpPaise + deltaPaise).clamp(minBound, maxBound);

    applyPriceOverride(symbol, nextPaise);
  }

  void _appendHistory(String symbol, int pricePaise) {
    final list = _history[symbol]!;
    list.add(pricePaise);
    if (list.length > maxHistoryLength) {
      list.removeAt(0);
    }
    _historyVersion[symbol]!.value += 1;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _tickTimer?.cancel();
    _throughputTimer?.cancel();
    _listeners.clear();
    super.onClose();
  }
}
