import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/watchlist.dart';
import '../../data/models/coin_model.dart';
import '../view model/coins_view_model.dart';

const _bg = Color(0xFF0F1224);
const _card = Color(0xFF1A2040);
const _line = Color(0xFF2A3157);
const _text = Color(0xFFEDEFFA);
const _muted = Color(0xFF8E95B8);
const _accent = Color(0xFF7C8CFF);
const _green = Color(0xFF2FD08A);
const _red = Color(0xFFFF5C72);
const _gold = Color(0xFFFFC857);

class CoinDetailPage extends ConsumerWidget {
  const CoinDetailPage({super.key, required this.coinId});

  final String coinId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(coinsViewModelProvider).asData?.value;
    Item? coin;
    if (coins != null) {
      for (final c in coins.items) {
        if (c.id == coinId) coin = c;
      }
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _text,
        elevation: 0,
        title: Text(coin?.name ?? 'Coin'),
        actions: coin == null
            ? null
            : [
          ValueListenableBuilder<List<String>>(
            valueListenable: WatchlistStorage.ids,
            builder: (context, savedIds, _) {
              final isSaved = savedIds.contains(coinId);
              return IconButton(
                icon: Icon(
                  isSaved ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isSaved ? _gold : _muted,
                ),
                onPressed: () {
                  WatchlistStorage.toggle(coinId);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          isSaved ? 'Removed from watchlist' : 'Added to watchlist',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                },
              );
            },
          ),
        ],
      ),
      body: coin == null
          ? const Center(
        child: Text('Coin not found', style: TextStyle(color: _muted)),
      )
          : _Content(coin: coin),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.coin});

  final Item coin;

  @override
  Widget build(BuildContext context) {
    final symbol = (coin.symbol ?? '').toUpperCase();
    final price = coin.currentPrice;
    final ath = coin.ath;

    final fromAth = (price != null && ath != null && ath > 0)
        ? (price - ath) / ath * 100
        : null;
    final volumeToCap = (coin.totalVolume != null &&
        coin.marketCap != null &&
        coin.marketCap! > 0)
        ? coin.totalVolume! / coin.marketCap! * 100
        : null;
    final circulatingPercent = (coin.circulatingSupply != null &&
        coin.maxSupply != null &&
        coin.maxSupply! > 0)
        ? coin.circulatingSupply! / coin.maxSupply! * 100
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: _card,
              backgroundImage:
              coin.image != null ? NetworkImage(coin.image!) : null,
              child: coin.image == null
                  ? Text(symbol.isEmpty ? '?' : symbol.substring(0, 1))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name ?? '—',
                    style: const TextStyle(
                      color: _text,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(symbol, style: const TextStyle(color: _muted)),
                ],
              ),
            ),
            if (coin.marketCapRank != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Rank #${coin.marketCapRank}',
                  style: const TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),

        Text(
          _money(price),
          style: const TextStyle(
            color: _text,
            fontSize: 34,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _ChangePill(label: '24h', value: coin.priceChangePct24H),
            const SizedBox(width: 8),
            _ChangePill(label: '7d', value: coin.priceChangePct7D),
          ],
        ),
        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'Price, last 7 days',
                  style: TextStyle(color: _muted, fontWeight: FontWeight.w600),
                ),
              ),
              _PriceChart(prices: coin.sparkline),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Stats
        _Section(
          title: 'Price',
          stats: {
            '24h high': _money(coin.high24H),
            '24h low': _money(coin.low24H),
            '24h change': _signed(coin.priceChangePct24H),
            '7d change': _signed(coin.priceChangePct7D),
            'All-time high': _money(ath),
            'From all-time high': _signed(fromAth),
          },
        ),
        _Section(
          title: 'Market',
          stats: {
            'Market cap': _compact(coin.marketCap),
            'Market cap rank':
            coin.marketCapRank == null ? '—' : '#${coin.marketCapRank}',
            '24h volume': _compact(coin.totalVolume),
            'Volume / market cap': _percent(volumeToCap),
          },
        ),
        _Section(
          title: 'Supply',
          stats: {
            'Circulating supply': _supply(coin.circulatingSupply, symbol),
            'Total supply': _supply(coin.totalSupply, symbol),
            'Max supply': _supply(coin.maxSupply, symbol),
            'Circulating / max supply': _percent(circulatingPercent),
          },
        ),

        if (coin.updatedAt != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              child: Text(
                'Last updated ${_time(coin.updatedAt!)}',
                style: const TextStyle(color: _muted, fontSize: 12.5),
              ),
            ),
          ),
      ],
    );
  }
}

class _PriceChart extends StatelessWidget {
  const _PriceChart({required this.prices});

  final List<double> prices;


  List<CandlestickSpot> _buildCandles() {
    const candleCount = 28;
    final step = math.max(1, (prices.length / candleCount).ceil());
    final candles = <CandlestickSpot>[];

    var x = 0;
    for (var start = 0; start < prices.length; start += step) {
      final group = prices.sublist(start, math.min(start + step, prices.length));
      candles.add(
        CandlestickSpot(
          x: x.toDouble(),
          open: group.first,
          high: group.reduce(math.max),
          low: group.reduce(math.min),
          close: group.last,
        ),
      );
      x++;
    }
    return candles;
  }

  @override
  Widget build(BuildContext context) {
    final candles = _buildCandles();

    if (candles.length < 2) {
      return const SizedBox(
        height: 240,
        child: Center(
          child: Text('No chart data', style: TextStyle(color: _muted)),
        ),
      );
    }

    final low = candles.map((c) => c.low).reduce(math.min);
    final high = candles.map((c) => c.high).reduce(math.max);
    final padding = (high - low) == 0 ? 1.0 : (high - low) * 0.08;
    final hoursPerCandle = (7 * 24 / candles.length).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Each candle is about $hoursPerCandle hours',
            style: const TextStyle(color: _muted, fontSize: 12.5),
          ),
        ),
        SizedBox(
          height: 240,
          child: CandlestickChart(
            CandlestickChartData(
              candlestickSpots: candles,
              minX: -1,
              maxX: candles.length.toDouble(),
              minY: low - padding,
              maxY: high + padding,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) =>
                const FlLine(color: _line, strokeWidth: 0.6),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 52,
                    getTitlesWidget: (value, meta) => Text(
                      _axisPrice(value),
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChangePill extends StatelessWidget {
  const _ChangePill({required this.label, required this.value});

  final String label;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final color = value == null ? _muted : (value! >= 0 ? _green : _red);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(32),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label  ${_signed(value)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.stats});

  final String title;
  final Map<String, String> stats;

  @override
  Widget build(BuildContext context) {
    final entries = stats.entries.toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _accent,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < entries.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: i == entries.length - 1
                    ? null
                    : const Border(bottom: BorderSide(color: _line, width: 0.6)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(entries[i].key, style: const TextStyle(color: _muted)),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      entries[i].value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: _text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────── Formatting helpers ─────────────

// 98000.5 -> 98,000.50
String _commas(String number) => number.replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+(\.|$))'),
      (m) => '${m[1]},',
);

// 98000.5 -> $98,000.50   |   0.000024 -> $0.000024
String _money(double? v) {
  if (v == null) return '—';
  if (v >= 1) return '\$${_commas(v.toStringAsFixed(2))}';
  return '\$${v.toStringAsFixed(6)}';
}

// 45380 -> $45.4K   |   215.3 -> $215   |   0.4 -> $0.4000
String _axisPrice(double v) {
  if (v >= 10000) return '\$${(v / 1000).toStringAsFixed(1)}K';
  if (v >= 100) return '\$${v.toStringAsFixed(0)}';
  if (v >= 1) return '\$${v.toStringAsFixed(2)}';
  return '\$${v.toStringAsFixed(4)}';
}

// 913141261155 -> $913.14B
String _compact(double? v) {
  if (v == null) return '—';
  if (v >= 1e12) return '\$${(v / 1e12).toStringAsFixed(2)}T';
  if (v >= 1e9) return '\$${(v / 1e9).toStringAsFixed(2)}B';
  if (v >= 1e6) return '\$${(v / 1e6).toStringAsFixed(2)}M';
  return _money(v);
}

// 20124390.6 -> 20,124,391 BTC
String _supply(double? v, String symbol) {
  if (v == null) return '—';
  return '${_commas(v.toStringAsFixed(0))} $symbol';
}

// -3.2398 -> -3.24%   |   2.5 -> +2.50%
String _signed(double? v) {
  if (v == null) return '—';
  return '${v >= 0 ? '+' : ''}${v.toStringAsFixed(2)}%';
}

// 3.85 -> 3.85%
String _percent(double? v) {
  if (v == null) return '—';
  return '${v.toStringAsFixed(2)}%';
}

// 14:05
String _time(DateTime t) {
  final local = t.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}