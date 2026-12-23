import 'package:get/get.dart';

import '../models/market_feed_config.dart';
import '../models/stock_model.dart';
import '../services/mock_market_feed_service.dart';
import '../services/storage_service.dart';

enum MarketFilterMode { all, gainers, losers }

/// Controller for Live Prices Mimic screen and feed throughput controls.
class MarketController extends GetxController {
  MarketController({MockMarketFeedService? marketFeed, StorageService? storage})
    : marketFeed = marketFeed ?? Get.find<MockMarketFeedService>(),
      _storage = storage ?? Get.find<StorageService>();

  final MockMarketFeedService marketFeed;
  final StorageService _storage;

  final RxString searchQuery = ''.obs;
  final Rx<MarketFilterMode> filterMode = MarketFilterMode.all.obs;
  final RxInt advancingCount = 0.obs;
  final RxInt decliningCount = 0.obs;

  late final StockTickListener _breadthListener;

  @override
  void onInit() {
    super.onInit();
    final savedRate = _storage.readFeedRate();
    marketFeed.setTickRate(savedRate);
    _recomputeBreadth();

    _breadthListener = (_) => _recomputeBreadth();
    marketFeed.addTickListener(_breadthListener);
  }

  @override
  void onClose() {
    marketFeed.removeTickListener(_breadthListener);
    super.onClose();
  }

  void _recomputeBreadth() {
    var up = 0;
    var down = 0;
    for (final stock in StockCatalog.all) {
      if (marketFeed.quote(stock.symbol).changePaise >= 0) {
        up++;
      } else {
        down++;
      }
    }
    if (advancingCount.value != up) advancingCount.value = up;
    if (decliningCount.value != down) decliningCount.value = down;
  }

  List<String> get filteredSymbols {
    final query = searchQuery.value.trim().toUpperCase();
    final mode = filterMode.value;
    return StockCatalog.all
        .where((stock) {
          if (query.isNotEmpty) {
            final matchSymbol = stock.symbol.contains(query);
            final matchName = stock.companyName.toUpperCase().contains(query);
            final matchSector = stock.sector.toUpperCase().contains(query);
            if (!matchSymbol && !matchName && !matchSector) return false;
          }
          if (mode == MarketFilterMode.gainers) {
            return marketFeed.quote(stock.symbol).changePaise >= 0;
          }
          if (mode == MarketFilterMode.losers) {
            return marketFeed.quote(stock.symbol).changePaise < 0;
          }
          return true;
        })
        .map((s) => s.symbol)
        .toList();
  }

  void setSearchQuery(String value) {
    searchQuery.value = value;
  }

  void setFilter(MarketFilterMode mode) {
    filterMode.value = mode;
  }

  Future<void> setPreset(FeedSpeedPreset preset) async {
    marketFeed.setPreset(preset);
    await _storage.saveFeedRate(preset.ticksPerStockPerSec);
  }

  Future<void> setTickRate(double ticksPerStockPerSec) async {
    marketFeed.setTickRate(ticksPerStockPerSec);
    await _storage.saveFeedRate(marketFeed.ticksPerStockPerSec.value);
  }

  void togglePause() {
    marketFeed.togglePause();
  }
}
