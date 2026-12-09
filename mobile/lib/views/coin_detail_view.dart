import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/market_controller.dart';
import '../data/market_repository.dart';
import '../models/coin.dart';
import '../models/price_point.dart';
import 'widgets/coin_icon.dart';
import 'widgets/formatters.dart';
import 'widgets/market_states.dart';

class CoinDetailView extends StatefulWidget {
  const CoinDetailView({super.key, required this.coin});
  final Coin coin;

  @override
  State<CoinDetailView> createState() => _CoinDetailViewState();
}

class _CoinDetailViewState extends State<CoinDetailView> {
  static const _ranges = <String, String>{
    '1D': '1',
    '1W': '7',
    '1M': '30',
    '1Y': '365',
  };

  String _selectedRange = '1D';
  late Future<MarketResult<List<PricePoint>>> _chartFuture;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  void _loadChart() {
    _chartFuture = context.read<MarketController>().loadChart(
      widget.coin.id,
      _ranges[_selectedRange]!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MarketController>();
    final coin = widget.coin;
    final positive = coin.change24h >= 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coin details'),
        actions: [
          IconButton(
            tooltip: controller.isWatched(coin.id)
                ? 'Remove from watchlist'
                : 'Add to watchlist',
            onPressed: () => controller.toggleWatchlist(coin.id),
            icon: Icon(
              controller.isWatched(coin.id)
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 5, 20, 28),
        children: [
          if (controller.isMock) const MockDataBanner(),
          Row(
            children: [
              CoinIcon(url: coin.imageUrl, symbol: coin.symbol, size: 52),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin.name,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      coin.symbol,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color:
                      (positive
                              ? const Color(0xFF25C685)
                              : const Color(0xFFFF6B75))
                          .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${positive ? '+' : ''}${coin.change24h.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: positive
                        ? const Color(0xFF25C685)
                        : const Color(0xFFFF6B75),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            fullMoney(coin.price),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            'USD · 24 hour change',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          _ChartCard(
            selectedRange: _selectedRange,
            ranges: _ranges.keys.toList(),
            future: _chartFuture,
            onRangeSelected: (range) => setState(() {
              _selectedRange = range;
              _loadChart();
            }),
          ),
          const SizedBox(height: 22),
          Text(
            'Market statistics',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _StatGrid(coin: coin),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.selectedRange,
    required this.ranges,
    required this.future,
    required this.onRangeSelected,
  });

  final String selectedRange;
  final List<String> ranges;
  final Future<MarketResult<List<PricePoint>>> future;
  final ValueChanged<String> onRangeSelected;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Price history',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              for (final range in ranges)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: ChoiceChip(
                    label: Text(range),
                    labelStyle: const TextStyle(fontSize: 11),
                    visualDensity: VisualDensity.compact,
                    selected: selectedRange == range,
                    onSelected: (_) => onRangeSelected(range),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 205,
            child: FutureBuilder<MarketResult<List<PricePoint>>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingState(label: 'Loading chart…');
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.data.isEmpty) {
                  return const MessageState(
                    icon: Icons.show_chart_rounded,
                    title: 'Chart unavailable',
                    message: 'Price history could not be loaded.',
                  );
                }
                final result = snapshot.data!;
                return Column(
                  children: [
                    if (result.isMock) const MockDataBanner(),
                    Expanded(child: _PriceLineChart(points: result.data)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _PriceLineChart extends StatelessWidget {
  const _PriceLineChart({required this.points});
  final List<PricePoint> points;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].price),
    ];
    final prices = points.map((point) => point.price).toList();
    final low = prices.reduce((a, b) => a < b ? a : b);
    final high = prices.reduce((a, b) => a > b ? a : b);
    final padding = (high - low).abs() * 0.12;
    final color = Theme.of(context).colorScheme.primary;

    return LineChart(
      LineChartData(
        minY: low - (padding == 0 ? low.abs() * 0.01 : padding),
        maxY: high + (padding == 0 ? high.abs() * 0.01 : padding),
        minX: 0,
        maxX: (spots.length - 1).toDouble().clamp(1, double.infinity),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.35),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) => touched.map((spot) {
              final index = spot.x.round().clamp(0, points.length - 1);
              return LineTooltipItem(
                '${fullMoney(points[index].price)}\n${_dateLabel(points[index].time)}',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.14),
            ),
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime date) =>
      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.coin});
  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final stats = [
      (
        'Market cap',
        compactMoney(coin.marketCap),
        Icons.pie_chart_outline_rounded,
      ),
      ('24h volume', compactMoney(coin.volume24h), Icons.swap_vert_rounded),
      (
        'Circulating supply',
        '${compactNumber(coin.circulatingSupply)} ${coin.symbol}',
        Icons.toll_outlined,
      ),
      (
        'Total supply',
        '${compactNumber(coin.totalSupply)} ${coin.symbol}',
        Icons.layers_outlined,
      ),
      (
        'Max supply',
        '${compactNumber(coin.maxSupply)} ${coin.symbol}',
        Icons.all_inclusive_rounded,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final stat in stats)
              SizedBox(
                width: width,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          stat.$3,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          stat.$1,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            stat.$2,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
