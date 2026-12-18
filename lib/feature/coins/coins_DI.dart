import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_crypto/core/networks/api_client.dart';
import 'package:mini_crypto/feature/coins/data/repository.dart';
import 'package:mini_crypto/feature/coins/data/service.dart';

final apiClientProvider = Provider<ApiClient>((ref){
  return ApiClient();
});

final coinServiceProvider = Provider<CoinService>((ref){
  return CoinService(ref.read(apiClientProvider));
});

final coinRepoProvider = Provider<CoinRepo>((ref){
  return CoinRepo(ref.read(coinServiceProvider));
});
