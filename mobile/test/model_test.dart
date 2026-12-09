import 'package:crypto_market_research/models/coin.dart';
import 'package:crypto_market_research/models/price_point.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('coin model reads market values and uppercases its symbol', () {
    final coin = Coin.fromJson({
      'id': 'bitcoin',
      'name': 'Bitcoin',
      'symbol': 'btc',
      'image': '',
      'current_price': 65000,
      'market_cap': 1_000_000,
      'total_volume': 25000,
      'price_change_percentage_24h': -1.25,
      'circulating_supply': 19,
      'total_supply': 20,
      'max_supply': 21,
    });

    expect(coin.symbol, 'BTC');
    expect(coin.price, 65000);
    expect(coin.change24h, -1.25);
    expect(coin.maxSupply, 21);
  });

  test('coin model accepts unavailable supply values', () {
    final coin = Coin.fromJson({
      'id': 'ethereum',
      'name': 'Ethereum',
      'symbol': 'eth',
    });

    expect(coin.circulatingSupply, isNull);
    expect(coin.totalSupply, isNull);
    expect(coin.maxSupply, isNull);
  });

  test('chart point converts milliseconds to a date and numeric price', () {
    final point = PricePoint.fromJson([1700000000000, 3456.5]);

    expect(point.time.millisecondsSinceEpoch, 1700000000000);
    expect(point.price, 3456.5);
  });
}
