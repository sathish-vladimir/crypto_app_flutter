import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model.dart';
import '../../market_DI.dart';

class MarketViewModel extends AsyncNotifier<MarketStats> {
  @override
  Future<MarketStats> build() async {
    final repository = ref.watch(marketRepoProvider);
    return repository.getMarketStats();
  }
}

final marketViewModelProvider =
AsyncNotifierProvider<MarketViewModel, MarketStats>(
  MarketViewModel.new,
);