class MarketStats {
  MarketStats({
    this.totalMarketCap,
    this.totalVolume,
    this.btcDominance,
    this.ethDominance,
    this.marketCapChange24h,
    this.activeCoins,
    this.topGainers = const [],
    this.topLosers = const [],
    this.updatedAt,
  });

  final double? totalMarketCap;
  final double? totalVolume;
  final double? btcDominance;
  final double? ethDominance;
  final double? marketCapChange24h;
  final int? activeCoins;
  final List<Mover> topGainers;
  final List<Mover> topLosers;
  final DateTime? updatedAt;

  factory MarketStats.fromJson(Map<String, dynamic> json) {
    List<Mover> movers(String key) => (json[key] as List? ?? [])
        .map((x) => Mover.fromJson(x as Map<String, dynamic>))
        .toList();

    return MarketStats(
      totalMarketCap: (json['total_market_cap'] as num?)?.toDouble(),
      totalVolume: (json['total_volume'] as num?)?.toDouble(),
      btcDominance: (json['btc_dominance'] as num?)?.toDouble(),
      ethDominance: (json['eth_dominance'] as num?)?.toDouble(),
      marketCapChange24h: (json['market_cap_change_24h'] as num?)?.toDouble(),
      activeCoins: (json['active_cryptocurrencies'] as num?)?.toInt(),
      topGainers: movers('top_gainers'),
      topLosers: movers('top_losers'),
      updatedAt: json['updated_at'] is String
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }
}

class Mover {
  Mover({this.symbol, this.name, this.image, this.price, this.change});

  final String? symbol;
  final String? name;
  final String? image;
  final double? price;
  final double? change;

  factory Mover.fromJson(Map<String, dynamic> json) {
    return Mover(
      symbol: json['symbol'] as String?,
      name: json['name'] as String?,
      image: json['image'] as String?,
      price: (json['current_price'] as num?)?.toDouble(),
      change: (json['price_change_pct_24h'] as num?)?.toDouble(),
    );
  }
}