import 'package:flutter/material.dart';
import 'package:mini_crypto/feature/watchlist/watch_list.dart';
import 'coins/presentation/view/coins.dart';
import 'market/presentation/view/market_page.dart';

const _bg = Color(0xFF0F1224);
const _card = Color(0xFF151A33);
const _line = Color(0xFF2A3157);
const _text = Color(0xFFEDEFFA);
const _muted = Color(0xFF8E95B8);
const _accent = Color(0xFF7C8CFF);

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  final _pages = const [
    CoinsPage(),
    MarketPage(),
    WatchlistPage(),
    _Placeholder(title: 'Profile', icon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,

      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: _line, width: 0.6)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? _accent : _muted,
              );
            }),
          ),
          child: NavigationBar(
            backgroundColor: _card,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            indicatorColor: _accent.withAlpha(36),
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.show_chart_rounded, color: _muted),
                selectedIcon: Icon(Icons.show_chart_rounded, color: _accent),
                label: 'Coins',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded, color: _muted),
                selectedIcon: Icon(Icons.bar_chart_rounded, color: _accent),
                label: 'Market',
              ),
              NavigationDestination(
                icon: Icon(Icons.star_outline_rounded, color: _muted),
                selectedIcon: Icon(Icons.star_rounded, color: _accent),
                label: 'Watchlist',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded, color: _muted),
                selectedIcon: Icon(Icons.person_rounded, color: _accent),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: _accent, size: 48),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: _text,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Coming soon', style: TextStyle(color: _muted)),
            ],
          ),
        ),
      ),
    );
  }
}