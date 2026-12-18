import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/networks/api_client.dart';
import 'data/repo.dart';
import 'data/service.dart';

final marketServiceProvider = Provider<MarketService>(
      (ref) => MarketService(ApiClient()),
);

final marketRepoProvider = Provider<MarketRepo>(
      (ref) => MarketRepo(ref.watch(marketServiceProvider)),
);