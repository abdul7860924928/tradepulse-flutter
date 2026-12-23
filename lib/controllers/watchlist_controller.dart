import 'package:get/get.dart';

import '../models/watchlist_model.dart';
import '../services/storage_service.dart';


class WatchlistController extends GetxController {
  WatchlistController({StorageService? storage})
    : _storage = storage ?? Get.find<StorageService>();

  final StorageService _storage;

  final RxList<WatchlistModel> watchlists = <WatchlistModel>[].obs;
  final RxnString activeWatchlistId = RxnString();

  String _userEmail = 'guest';

  WatchlistModel? get activeWatchlist {
    final id = activeWatchlistId.value;
    if (id == null || watchlists.isEmpty) return null;
    for (final wl in watchlists) {
      if (wl.id == id) return wl;
    }
    return watchlists.first;
  }

  void loadForUser(String userEmail) {
    _userEmail = userEmail.trim().toLowerCase();
    final saved = _storage.readWatchlists(_userEmail);

    if (saved == null) {
      final now = DateTime.now();
      final seeded = [
        WatchlistModel(
          id: 'wl_favorites',
          name: 'Favorites',
          symbols: const ['RELIANCE', 'TCS', 'HDFCBANK', 'INFY', 'ITC'],
          createdAt: now,
        ),
        WatchlistModel(
          id: 'wl_banking_infra',
          name: 'Banking & Infra',
          symbols: const ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK', 'LT'],
          createdAt: now.add(const Duration(milliseconds: 1)),
        ),
      ];
      watchlists.assignAll(seeded);
      activeWatchlistId.value = seeded.first.id;
      _persist();
      return;
    }

    watchlists.assignAll(saved);
    final savedActive = _storage.readActiveWatchlistId(_userEmail);
    if (saved.isEmpty) {
      activeWatchlistId.value = null;
    } else if (savedActive != null && saved.any((w) => w.id == savedActive)) {
      activeWatchlistId.value = savedActive;
    } else {
      activeWatchlistId.value = saved.first.id;
    }
  }

  void selectWatchlist(String id) {
    if (activeWatchlistId.value == id) return;
    activeWatchlistId.value = id;
    _storage.saveActiveWatchlistId(_userEmail, id);
  }

  String? createWatchlist(String rawName) {
    final name = rawName.trim();
    if (name.isEmpty) return 'Watchlist name cannot be empty.';
    if (name.length > 24) return 'Keep the name within 24 characters.';
    if (watchlists.any((w) => w.name.toLowerCase() == name.toLowerCase())) {
      return 'A watchlist with this name already exists.';
    }

    final created = WatchlistModel(
      id: 'wl_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      symbols: const [],
      createdAt: DateTime.now(),
    );
    watchlists.add(created);
    activeWatchlistId.value = created.id;
    _persist();
    return null;
  }

  String? renameWatchlist(String id, String rawName) {
    final name = rawName.trim();
    if (name.isEmpty) return 'Watchlist name cannot be empty.';
    if (name.length > 24) return 'Keep the name within 24 characters.';
    final idx = watchlists.indexWhere((w) => w.id == id);
    if (idx == -1) return 'Watchlist not found.';
    if (watchlists.any(
      (w) => w.id != id && w.name.toLowerCase() == name.toLowerCase(),
    )) {
      return 'Another watchlist already uses this name.';
    }

    watchlists[idx] = watchlists[idx].copyWith(name: name);
    _persist();
    return null;
  }

  void deleteWatchlist(String id) {
    final idx = watchlists.indexWhere((w) => w.id == id);
    if (idx == -1) return;
    watchlists.removeAt(idx);

    if (activeWatchlistId.value == id) {
      activeWatchlistId.value = watchlists.isEmpty ? null : watchlists.first.id;
    }
    _persist();
  }

  void addSymbol(String watchlistId, String symbol) {
    final idx = watchlists.indexWhere((w) => w.id == watchlistId);
    if (idx == -1) return;
    final wl = watchlists[idx];
    if (wl.symbols.contains(symbol)) return;

    watchlists[idx] = wl.copyWith(symbols: [...wl.symbols, symbol]);
    _persist();
  }

  void toggleSymbol(String watchlistId, String symbol) {
    final idx = watchlists.indexWhere((w) => w.id == watchlistId);
    if (idx == -1) return;
    final wl = watchlists[idx];
    if (wl.symbols.contains(symbol)) {
      removeSymbol(watchlistId, symbol);
    } else {
      addSymbol(watchlistId, symbol);
    }
  }

  void removeSymbol(String watchlistId, String symbol) {
    final idx = watchlists.indexWhere((w) => w.id == watchlistId);
    if (idx == -1) return;
    final wl = watchlists[idx];
    final nextSymbols = wl.symbols.where((s) => s != symbol).toList();
    watchlists[idx] = wl.copyWith(symbols: nextSymbols);
    _persist();
  }

  void reorderSymbols(
    String watchlistId,
    int oldIndex,
    int newIndex, {
    bool isAdjustedIndex = false,
  }) {
    final idx = watchlists.indexWhere((w) => w.id == watchlistId);
    if (idx == -1) return;
    final wl = watchlists[idx];
    if (oldIndex < 0 || oldIndex >= wl.symbols.length) return;

    final adjustedNewIndex = isAdjustedIndex
        ? newIndex
        : (newIndex > oldIndex ? newIndex - 1 : newIndex);
    if (adjustedNewIndex < 0 || adjustedNewIndex >= wl.symbols.length) return;
    if (adjustedNewIndex == oldIndex) return;

    final updated = List<String>.from(wl.symbols);
    final moved = updated.removeAt(oldIndex);
    updated.insert(adjustedNewIndex, moved);
    watchlists[idx] = wl.copyWith(symbols: updated);
    _persist();
  }

  Future<void> _persist() async {
    await _storage.saveWatchlists(_userEmail, watchlists.toList());
    await _storage.saveActiveWatchlistId(_userEmail, activeWatchlistId.value);
  }
}
