import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/market_controller.dart';
import '../controllers/theme_controller.dart';
import 'widgets/coin_tile.dart';
import 'widgets/formatters.dart';
import 'widgets/market_states.dart';

class MarketHomeView extends StatefulWidget {
  const MarketHomeView({super.key});

  @override
  State<MarketHomeView> createState() => _MarketHomeViewState();
}

class _MarketHomeViewState extends State<MarketHomeView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MarketController>();
    final isWatchlist = _tab == 1;
    final coins = isWatchlist
        ? controller.watchlistCoins
        : controller.visibleCoins;

    return Scaffold(
      body: SafeArea(
        child: controller.loading
            ? const LoadingState()
            : controller.error != null && controller.coins.isEmpty
            ? MessageState(
                icon: Icons.cloud_off_outlined,
                title: 'Couldn’t load the market',
                message: controller.error!,
                onRetry: controller.loadCoins,
              )
            : RefreshIndicator(
                onRefresh: controller.loadCoins,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                      sliver: SliverToBoxAdapter(
                        child: _DashboardHeader(isWatchlist: isWatchlist),
                      ),
                    ),
                    if (!isWatchlist)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(
                          child: _MarketOverview(controller: controller),
                        ),
                      ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 12),
                      sliver: SliverToBoxAdapter(
                        child: _ListHeading(
                          isWatchlist: isWatchlist,
                          count: coins.length,
                        ),
                      ),
                    ),
                    if (controller.isMock && !isWatchlist)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: const SliverToBoxAdapter(
                          child: MockDataBanner(),
                        ),
                      ),
                    if (!isWatchlist)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: const SliverToBoxAdapter(
                          child: _SearchAndFilters(),
                        ),
                      ),
                    if (coins.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: MessageState(
                          icon: isWatchlist
                              ? Icons.star_border_rounded
                              : Icons.search_off_rounded,
                          title: isWatchlist
                              ? 'Your watchlist is empty'
                              : 'No coins found',
                          message: isWatchlist
                              ? 'Tap the star beside a coin to keep it close.'
                              : 'Try another search or adjust the filters.',
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverList.separated(
                          itemCount: coins.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            indent: 68,
                            color: Theme.of(context).dividerColor
                                .withValues(alpha: 0.35),
                          ),
                          itemBuilder: (context, index) =>
                              CoinTile(coin: coins[index]),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline_rounded),
            label: 'Watchlist',
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.isWatchlist});
  final bool isWatchlist;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary
                .withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.insights_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'COINSCOPE',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                isWatchlist ? 'Your watchlist' : 'Market overview',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: theme.isDark
              ? 'Switch to light theme'
              : 'Switch to dark theme',
          onPressed: theme.toggle,
          icon: Icon(
            theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    );
  }
}

class _MarketOverview extends StatelessWidget {
  const _MarketOverview({required this.controller});
  final MarketController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5147D9), Color(0xFF826BFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GLOBAL MARKET SNAPSHOT',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _OverviewValue(
                  label: 'Tracked market cap',
                  value: compactMoney(controller.totalMarketCap),
                ),
              ),
              Container(width: 1, height: 42, color: Colors.white24),
              Expanded(
                child: _OverviewValue(
                  label: '24h volume',
                  value: compactMoney(controller.totalVolume),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 15,
                color: Color(0xFFFFD17C),
              ),
              const SizedBox(width: 5),
              Text(
                '${controller.coins.length} assets tracked',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewValue extends StatelessWidget {
  const _OverviewValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ListHeading extends StatelessWidget {
  const _ListHeading({required this.isWatchlist, required this.count});
  final bool isWatchlist;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          isWatchlist ? 'Saved coins' : 'Top cryptocurrencies',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      Text('$count assets', style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MarketController>();
    return Column(
      children: [
        TextField(
          onChanged: controller.setSearch,
          decoration: InputDecoration(
            hintText: 'Search coins or symbols',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.45),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      (CoinFilter.all, 'All'),
                      (CoinFilter.gainers, 'Gainers'),
                      (CoinFilter.losers, 'Losers'),
                    ]) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(entry.$2),
                          selected: controllerFilter(controller) == entry.$1,
                          onSelected: (_) => context
                              .read<MarketController>()
                              .setFilter(entry.$1),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            DropdownButton<CoinSort>(
              value: _sortValue(controller),
              underline: const SizedBox.shrink(),
              icon: const Icon(Icons.sort_rounded),
              items: const [
                DropdownMenuItem(value: CoinSort.marketCap, child: Text('Cap')),
                DropdownMenuItem(value: CoinSort.price, child: Text('Price')),
                DropdownMenuItem(value: CoinSort.change, child: Text('Change')),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<MarketController>().setSort(value);
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  CoinFilter controllerFilter(MarketController controller) =>
      controller.currentFilter;
  CoinSort _sortValue(MarketController controller) => controller.currentSort;
}
