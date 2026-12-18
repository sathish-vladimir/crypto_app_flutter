import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model.dart';
import '../view model/market_view_model.dart';

const _bg = Color(0xFF0F1224);
const _card = Color(0xFF1A2040);
const _text = Color(0xFFEDEFFA);
const _muted = Color(0xFF8E95B8);
const _accent = Color(0xFF7C8CFF);
const _cyan = Color(0xFF5CC8FF);
const _green = Color(0xFF2FD08A);
const _red = Color(0xFFFF5C72);


class MarketPage extends ConsumerWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncStats = ref.watch(marketViewModelProvider);
    final body = asyncStats.when(
      loading: () => const Center(child: CircularProgressIndicator(color: _accent)),
      error: (error, _) => Text("Market data Load error"),
      data: (stats) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _TotalCard(stats: stats),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.swap_vert_rounded,
                  label: '24h volume',
                  value: _compact(stats.totalVolume),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.toll_rounded,
                  label: 'Active coins',
                  value: stats.activeCoins == null
                      ? '—'
                      : _commas(stats.activeCoins.toString()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DominanceCard(btc: stats.btcDominance, eth: stats.ethDominance),
          const SizedBox(height: 20),
          _MoversCard(title: 'Top gainers', movers: stats.topGainers, isUp: true),
          const SizedBox(height: 16),
          _MoversCard(title: 'Top losers', movers: stats.topLosers, isUp: false),
          if (stats.updatedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Center(
                child: Text(
                  'Last updated ${_time(stats.updatedAt!)}',
                  style: const TextStyle(color: _muted, fontSize: 12.5),
                ),
              ),
            ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Market',
                style: TextStyle(
                  color: _text,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'Global crypto statistics',
                style: TextStyle(color: _muted),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.stats});

  final MarketStats stats;

  @override
  Widget build(BuildContext context) {
    final change = stats.marketCapChange24h;
    final color = change == null ? _muted : (change >= 0 ? _green : _red);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B3470), _card],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total market cap', style: TextStyle(color: _muted)),
          const SizedBox(height: 8),
          Text(
            _compact(stats.totalMarketCap),
            style: const TextStyle(
              color: _text,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withAlpha(32),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '24h  ${_signed(change)}',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// Small card with an icon, a label and a value
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _accent, size: 22),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: _text,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DominanceCard extends StatelessWidget {
  const _DominanceCard({required this.btc, required this.eth});

  final double? btc;
  final double? eth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Market dominance',
            style: TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _Bar(label: 'Bitcoin', value: btc, color: _accent),
          const SizedBox(height: 14),
          _Bar(label: 'Ethereum', value: eth, color: _cyan),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value, required this.color});

  final String label;
  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fill = ((value ?? 0) / 100).clamp(0.0, 1.0).toDouble();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: _muted)),
            Text(
              _percent(value),
              style: const TextStyle(color: _text, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fill,
            minHeight: 8,
            color: color,
            backgroundColor: _bg,
          ),
        ),
      ],
    );
  }
}

class _MoversCard extends StatelessWidget {
  const _MoversCard({
    required this.title,
    required this.movers,
    required this.isUp,
  });

  final String title;
  final List<Mover> movers;
  final bool isUp;

  @override
  Widget build(BuildContext context) {
    final color = isUp ? _green : _red;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: color,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: _text,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (movers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No data', style: TextStyle(color: _muted)),
            )
          else
            for (final m in movers) _MoverRow(mover: m, color: color),
        ],
      ),
    );
  }
}

class _MoverRow extends StatelessWidget {
  const _MoverRow({required this.mover, required this.color});

  final Mover mover;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final symbol = (mover.symbol ?? '').toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: _bg,
            backgroundImage:
            mover.image != null ? NetworkImage(mover.image!) : null,
            child: mover.image == null
                ? Text(symbol.isEmpty ? '?' : symbol.substring(0, 1))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mover.name ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(symbol, style: const TextStyle(color: _muted, fontSize: 12.5)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(mover.price),
                style: const TextStyle(
                  color: _text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _signed(mover.change),
                style: TextStyle(
                  color: color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


// ───────────── Formatting helpers ─────────────

// 1234567 -> 1,234,567   |   98000.50 -> 98,000.50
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

// 3120000000000 -> $3.12T
String _compact(double? v) {
  if (v == null) return '—';
  if (v >= 1e12) return '\$${(v / 1e12).toStringAsFixed(2)}T';
  if (v >= 1e9) return '\$${(v / 1e9).toStringAsFixed(2)}B';
  if (v >= 1e6) return '\$${(v / 1e6).toStringAsFixed(2)}M';
  return _money(v);
}

// -3.2398 -> -3.24%   |   2.5 -> +2.50%
String _signed(double? v) {
  if (v == null) return '—';
  return '${v >= 0 ? '+' : ''}${v.toStringAsFixed(2)}%';
}

// 54.2 -> 54.2%
String _percent(double? v) {
  if (v == null) return '—';
  return '${v.toStringAsFixed(1)}%';
}

// 14:05
String _time(DateTime t) {
  final local = t.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}