import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controllers/market_controller.dart';
import '../../models/coin.dart';
import '../coin_detail_view.dart';
import 'coin_icon.dart';
import 'formatters.dart';

class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin});
  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MarketController>();
    final isPositive = coin.change24h >= 0;
    final changeColor = isPositive
        ? const Color(0xFF25C685)
        : const Color(0xFFFF6B75);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CoinDetailView(coin: coin)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            CoinIcon(url: coin.imageUrl, symbol: coin.symbol),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    coin.symbol,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fullMoney(coin.price),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${isPositive ? '+' : ''}${coin.change24h.toStringAsFixed(2)}%',
                    style: TextStyle(color: changeColor, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            IconButton(
              tooltip: controller.isWatched(coin.id)
                  ? 'Remove from watchlist'
                  : 'Add to watchlist',
              onPressed: () => controller.toggleWatchlist(coin.id),
              icon: Icon(
                controller.isWatched(coin.id)
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: controller.isWatched(coin.id)
                    ? const Color(0xFFFFC457)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
