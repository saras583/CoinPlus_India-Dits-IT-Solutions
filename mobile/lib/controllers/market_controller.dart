import 'package:flutter/foundation.dart';

import '../data/market_repository.dart';
import '../data/watchlist_storage.dart';
import '../models/coin.dart';
import '../models/price_point.dart';

enum CoinFilter { all, gainers, losers }

enum CoinSort { marketCap, price, change }

class MarketController extends ChangeNotifier {
  MarketController(this._repository, this._watchlistStorage);

  final MarketRepository _repository;
  final WatchlistStorage _watchlistStorage;

  List<Coin> _coins = [];
  Set<String> _watchlist = {};
  String _search = '';
  CoinFilter _filter = CoinFilter.all;
  CoinSort _sort = CoinSort.marketCap;
  bool _loading = true;
  String? _error;
  bool _isMock = false;

  List<Coin> get coins => List.unmodifiable(_coins);
  Set<String> get watchlist => Set.unmodifiable(_watchlist);
  bool get loading => _loading;
  String? get error => _error;
  bool get isMock => _isMock;
  CoinFilter get currentFilter => _filter;
  CoinSort get currentSort => _sort;
  double get totalMarketCap =>
      _coins.fold(0, (sum, coin) => sum + coin.marketCap);
  double get totalVolume => _coins.fold(0, (sum, coin) => sum + coin.volume24h);

  List<Coin> get visibleCoins {
    final query = _search.trim().toLowerCase();
    final filtered = _coins.where((coin) {
      final matchesQuery =
          query.isEmpty ||
          coin.name.toLowerCase().contains(query) ||
          coin.symbol.toLowerCase().contains(query);
      final matchesFilter = switch (_filter) {
        CoinFilter.all => true,
        CoinFilter.gainers => coin.change24h >= 0,
        CoinFilter.losers => coin.change24h < 0,
      };
      return matchesQuery && matchesFilter;
    }).toList();
    filtered.sort(
      (a, b) => switch (_sort) {
        CoinSort.marketCap => b.marketCap.compareTo(a.marketCap),
        CoinSort.price => b.price.compareTo(a.price),
        CoinSort.change => b.change24h.compareTo(a.change24h),
      },
    );
    return filtered;
  }

  List<Coin> get watchlistCoins =>
      _coins.where((coin) => _watchlist.contains(coin.id)).toList();

  Future<void> loadCoins() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _watchlist = await _watchlistStorage.load();
      final result = await _repository.getCoins();
      _coins = result.data;
      _isMock = result.isMock;
    } catch (_) {
      _error = 'Market data could not be loaded. Check that the API server is running.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<MarketResult<Coin>> loadCoin(String id) => _repository.getCoin(id);
  Future<MarketResult<List<PricePoint>>> loadChart(String id, String range) =>
      _repository.getChart(id, range);

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setFilter(CoinFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setSort(CoinSort value) {
    _sort = value;
    notifyListeners();
  }

  Future<void> toggleWatchlist(String id) async {
    if (!_watchlist.add(id)) _watchlist.remove(id);
    await _watchlistStorage.save(_watchlist);
    notifyListeners();
  }

  bool isWatched(String id) => _watchlist.contains(id);
}
