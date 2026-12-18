import 'package:mini_crypto/core/networks/api_client.dart';
import 'package:mini_crypto/core/networks/api_end_points.dart';

import 'models/coin_model.dart';

class CoinService{
  final ApiClient apiClient;
  CoinService(this.apiClient);

  Future<dynamic> fetchCoins() async{
    final response = await apiClient.get(ApiEndPoints.getCoins);
    return Coins.fromJson(response);
  }
}