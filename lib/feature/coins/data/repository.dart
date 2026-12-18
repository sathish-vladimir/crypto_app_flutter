import 'package:mini_crypto/feature/coins/data/service.dart';

import 'models/coin_model.dart';

class CoinRepo {
  final CoinService coinService;
  CoinRepo(this.coinService);

  Future<Coins> getCoins() async {
    final result = await coinService.fetchCoins();
    return result as Coins;
  }
}