
class Coins {
  Coins({
    required this.items,
    this.total,
    this.page,
    this.perPage,
    this.hasMore,
    this.source,
    this.updatedAt,
  });

  final List<Item> items;
  final int? total;
  final int? page;
  final int? perPage;
  final bool? hasMore;
  final String? source;
  final DateTime? updatedAt;

  factory Coins.fromJson(Map<String, dynamic> json) {
    return Coins(
      items: (json['items'] as List? ?? [])
          .map((x) => Item.fromJson(x as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt(),
      perPage: (json['per_page'] as num?)?.toInt(),
      hasMore: json['has_more'] as bool?,
      source: json['source'] as String?,
      updatedAt: json['updated_at'] is int
          ? DateTime.fromMillisecondsSinceEpoch((json['updated_at'] as int) * 1000)
          : null,
    );
  }
}

class Item {
  Item({
    this.id,
    this.symbol,
    this.name,
    this.image,
    this.currentPrice,
    this.marketCap,
    this.marketCapRank,
    this.totalVolume,
    this.high24H,
    this.low24H,
    this.priceChangePct24H,
    this.priceChangePct7D,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
    this.ath,
    this.sparkline = const [],
    this.source,
    this.updatedAt,
  });

  final String? id;
  final String? symbol;
  final String? name;
  final String? image;
  final double? currentPrice;
  final double? marketCap;
  final int? marketCapRank;
  final double? totalVolume;
  final double? high24H;
  final double? low24H;
  final double? priceChangePct24H;
  final double? priceChangePct7D;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final double? ath;
  final List<double> sparkline;
  final String? source;
  final DateTime? updatedAt;

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String?,
      symbol: json['symbol'] as String?,
      name: json['name'] as String?,
      image: json['image'] as String?,
      currentPrice: (json['current_price'] as num?)?.toDouble(),
      marketCap: (json['market_cap'] as num?)?.toDouble(),
      marketCapRank: (json['market_cap_rank'] as num?)?.toInt(),
      totalVolume: (json['total_volume'] as num?)?.toDouble(),
      high24H: (json['high_24h'] as num?)?.toDouble(),
      low24H: (json['low_24h'] as num?)?.toDouble(),
      priceChangePct24H:
      (json['price_change_pct_24h'] as num?)?.toDouble(),
      priceChangePct7D:
      (json['price_change_pct_7d'] as num?)?.toDouble(),
      circulatingSupply:
      (json['circulating_supply'] as num?)?.toDouble(),
      totalSupply: (json['total_supply'] as num?)?.toDouble(),
      maxSupply: (json['max_supply'] as num?)?.toDouble(),
      ath: (json['ath'] as num?)?.toDouble(),
      sparkline: (json['sparkline'] as List? ?? [])
          .map((x) => (x as num).toDouble())
          .toList(),
      source: json['source'] as String?,
      updatedAt: json['updated_at'] is int
          ? DateTime.fromMillisecondsSinceEpoch((json['updated_at'] as int) * 1000)
          : null,
    );
  }
}
