import '../../../core/networks/api_client.dart';
import '../../../core/networks/api_end_points.dart';
import 'model.dart';

class MarketService {
  final ApiClient apiClient;
  MarketService(this.apiClient);

  Future<MarketStats> fetchMarketStats() async {
    final response = await apiClient.get(ApiEndPoints.getMarketStats);
    return MarketStats.fromJson(response);
  }
}