import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../coins_DI.dart';
import '../../data/models/coin_model.dart';

class CoinsViewModel extends AsyncNotifier<Coins> {
  String _query = '';
  String _filter = 'all';
  String _sort = 'market_cap';
  bool _ascending = false;


  Coins? _allCoins;

  String get query => _query;
  String get filter => _filter;
  String get sort => _sort;
  bool get ascending => _ascending;

  @override
  Future<Coins> build() async {
    final repository = ref.watch(coinRepoProvider);
    _allCoins = await repository.getCoins();
    return _applyFilters(_allCoins!);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(coinRepoProvider);
      _allCoins = await repository.getCoins();
      return _applyFilters(_allCoins!);
    });
  }

  void search(String query) {
    _query = query;
    _updateState();
  }

  void setFilter(String filter) {
    _filter = filter;
    _updateState();
  }

  void setSort(String key, bool ascending) {
    _sort = key;
    _ascending = ascending;
    _updateState();
  }

  void _updateState() {
    final all = _allCoins;
    if (all == null) return;

    state = AsyncData(_applyFilters(all));
  }

  Coins _applyFilters(Coins source) {
    final query = _query.toLowerCase();

    var result = source.items.where((coin) {
      return (coin.name ?? '').toLowerCase().contains(query) ||
          (coin.symbol ?? '').toLowerCase().contains(query);
    }).toList();

    if (_filter == 'gainers') {
      result = result.where((coin) => (coin.priceChangePct24H ?? 0) > 0).toList();
    } else if (_filter == 'losers') {
      result = result.where((coin) => (coin.priceChangePct24H ?? 0) < 0).toList();
    }

    result.sort((a, b) {
      int comparison;

      switch (_sort) {
        case 'price':
          comparison = (a.currentPrice ?? 0).compareTo(b.currentPrice ?? 0);
          break;

        case 'volume':
          comparison = (a.totalVolume ?? 0).compareTo(b.totalVolume ?? 0);
          break;

        case 'change_24h':
          comparison =
              (a.priceChangePct24H ?? 0).compareTo(b.priceChangePct24H ?? 0);
          break;

        case 'change_7d':
          comparison =
              (a.priceChangePct7D ?? 0).compareTo(b.priceChangePct7D ?? 0);
          break;

        case 'name':
          comparison = (a.name ?? '')
              .toLowerCase()
              .compareTo((b.name ?? '').toLowerCase());
          break;

        case 'market_cap':
        default:
          comparison = (a.marketCap ?? 0).compareTo(b.marketCap ?? 0);
      }

      return _ascending ? comparison : -comparison;
    });

    return Coins(
      items: result,
      total: source.total,
      page: source.page,
      perPage: source.perPage,
      hasMore: source.hasMore,
      source: source.source,
      updatedAt: source.updatedAt,
    );
  }

  List<Item> get allItems => _allCoins?.items ?? [];
}

final coinsViewModelProvider = AsyncNotifierProvider<CoinsViewModel, Coins>(
  CoinsViewModel.new,
);