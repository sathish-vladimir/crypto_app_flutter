import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_crypto/feature/coins/data/models/coin_model.dart';
import 'package:mini_crypto/feature/coins/presentation/view/coin_detail_page.dart';
import '../../core/watchlist.dart';
import '../coins/presentation/view model/coins_view_model.dart';

const _bg = Color(0xFF0F1224);
const _card = Color(0xFF1A2040);
const _text = Color(0xFFEDEFFA);
const _muted = Color(0xFF8E95B8);
const _accent = Color(0xFF7C8CFF);
const _gold = Color(0xFFFFC857);
const _green = Color(0xFF2FD08A);
const _red = Color(0xFFFF5C72);

class WatchlistPage extends ConsumerWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCoins = ref.watch(coinsViewModelProvider);
    final vm = ref.read(coinsViewModelProvider.notifier);

    final body = asyncCoins.when(
      loading: () => const Center(child: CircularProgressIndicator(color: _accent)),
      error: (error, stack) => const Center(
        child: Text('Could not load coins', style: TextStyle(color: _muted)),
      ),
      data: (_) {
        return ValueListenableBuilder<List<String>>(
          valueListenable: WatchlistStorage.ids,
          builder: (context, savedIds, _) {
            final allCoins = vm.allItems;
            final coins = <Item>[];
            for (final id in savedIds) {
              for (final coin in allCoins) {
                if (coin.id == id) coins.add(coin);
              }
            }

            if (coins.isEmpty) return const _EmptyState();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '${coins.length} ${coins.length == 1 ? 'coin' : 'coins'}',
                    style: const TextStyle(color: _muted),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: coins.length,
                    itemBuilder: (context, index) => _WatchRow(coin: coins[index]),
                  ),
                ),
              ],
            );
          },
        );
      },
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
                'Watchlist',
                style: TextStyle(
                  color: _text,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _WatchRow extends StatelessWidget {
  const _WatchRow({required this.coin});

  final Item coin;

  @override
  Widget build(BuildContext context) {
    final change = coin.priceChangePct24H ?? 0;
    final isUp = change >= 0;
    final symbol = (coin.symbol ?? '').toUpperCase();

    return InkWell(
      onTap: coin.id == null
          ? null
          : () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CoinDetailPage(coinId: coin.id!),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _text,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(symbol, style: const TextStyle(color: _muted, fontSize: 13)),
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatPrice(coin.currentPrice),
                  style: const TextStyle(
                    color: _text,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isUp ? '+' : ''}${change.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: isUp ? _green : _red,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_outline_rounded, color: _gold, size: 56),
            SizedBox(height: 16),
            Text(
              'No coins in your watchlist',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Open a coin and tap the star to add it here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted),
            ),
          ],
        ),
      ),
    );
  }
}


String _formatPrice(double? price) {
  if (price == null) return '—';
  if (price >= 1) {
    final withCommas = price.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+\.)'),
          (m) => '${m[1]},',
    );
    return '\$$withCommas';
  }
  return '\$${price.toStringAsFixed(6)}';
}