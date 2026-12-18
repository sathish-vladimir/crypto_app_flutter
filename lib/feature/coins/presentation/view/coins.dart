import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/coin_model.dart';
import '../view model/coins_view_model.dart';
import 'coin_detail_page.dart';

const _bg = Color(0xFF0F1224);
const _card = Color(0xFF1A2040);
const _text = Color(0xFFEDEFFA);
const _muted = Color(0xFF8E95B8);
const _accent = Color(0xFF7C8CFF);
const _green = Color(0xFF2FD08A);
const _red = Color(0xFFFF5C72);

class CoinsPage extends ConsumerStatefulWidget {
  const CoinsPage({super.key, this.onCoinTap});


  final void Function(String coinId)? onCoinTap;

  @override
  ConsumerState<CoinsPage> createState() => _CoinsPageState();
}

class _CoinsPageState extends ConsumerState<CoinsPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncCoins = ref.watch(coinsViewModelProvider);
    final vm = ref.read(coinsViewModelProvider.notifier);

    final body = asyncCoins.when(
      loading: () => const Center(child: CircularProgressIndicator(color: _accent)),
      error: (error, stack) {
        debugPrint('Coins error: $error');
        return _Message(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load markets',
          text: 'Check your connection and try again.',
          buttonText: 'Try again',
          onPressed: vm.refresh,
        );
      },
      data: (coins) {
        final list = coins.items;

        if (list.isEmpty) {
          return _Message(
            icon: Icons.search_off_rounded,
            title: 'No coins found',
            text: 'Try another name, symbol or filter.',
            buttonText: 'Clear filters',
            onPressed: () {
              _searchController.clear();
              vm.search('');
              vm.setFilter('all');
            },
          );
        }

        return RefreshIndicator(
          color: _accent,
          onRefresh: vm.refresh,
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final coin = list[index];
              return _CoinRow(
                coin: coin,
                onTap: (widget.onCoinTap == null || coin.id == null)
                    ? null
                    : () => widget.onCoinTap!(coin.id!),
              );
            },
          ),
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
              padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                'Markets',
                style: TextStyle(
                  color: _text,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (text) => vm.search(text.trim()),
                style: const TextStyle(color: _text),
                cursorColor: _accent,
                decoration: InputDecoration(
                  hintText: 'Search name or symbol',
                  hintStyle: const TextStyle(color: _muted),
                  prefixIcon: const Icon(Icons.search, color: _muted),
                  filled: true,
                  fillColor: _card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  _chip('All', 'all', vm),
                  _chip('Gainers', 'gainers', vm),
                  _chip('Losers', 'losers', vm),
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort, color: _muted),
                    color: Colors.white,
                    onSelected: (key) {
                      final ascending = key == vm.sort ? !vm.ascending : key == 'name';
                      vm.setSort(key, ascending);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'market_cap', child: Text('Market cap')),
                      PopupMenuItem(value: 'price', child: Text('Price')),
                      PopupMenuItem(value: 'volume', child: Text('24h volume')),
                      PopupMenuItem(value: 'change_24h', child: Text('24h change')),
                      PopupMenuItem(value: 'change_7d', child: Text('7d change')),
                      PopupMenuItem(value: 'name', child: Text('Name')),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String value, CoinsViewModel vm) {
    final selected = vm.filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => vm.setFilter(value),
        selectedColor: _accent,
        backgroundColor: _card,
        showCheckmark: false,
        side: BorderSide.none,
        labelStyle: TextStyle(
          color: selected ? _bg : _muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CoinRow extends StatelessWidget {
  const _CoinRow({required this.coin, this.onTap});

  final Item coin;
  final VoidCallback? onTap;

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
                  Text(
                    symbol,
                    style: const TextStyle(color: _muted, fontSize: 13),
                  ),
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

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.text,
    required this.buttonText,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String text;
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _accent, size: 48),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: _bg,
              ),
              child: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}

// 98000.5 -> $98,000.50   |   0.000024 -> $0.000024
String _formatPrice(double? price) {
  if (price == null) return '—';
  if (price >= 1) {
    final text = price.toStringAsFixed(2);
    // add commas: 98000.50 -> 98,000.50
    final withCommas = text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+\.)'),
          (m) => '${m[1]},',
    );
    return '\$$withCommas';
  }
  return '\$${price.toStringAsFixed(6)}';
}