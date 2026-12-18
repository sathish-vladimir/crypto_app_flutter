import 'package:mini_crypto/feature/market/data/service.dart';

import 'model.dart';

class MarketRepo {
  final MarketService marketService;
  MarketRepo(this.marketService);

  Future<MarketStats> getMarketStats() {
    return marketService.fetchMarketStats();
  }
}