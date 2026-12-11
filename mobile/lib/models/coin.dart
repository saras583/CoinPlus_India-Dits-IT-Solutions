class Coin {
  const Coin({
    required this.id,
    required this.name,
    required this.symbol,
    required this.imageUrl,
    required this.price,
    required this.marketCap,
    required this.volume24h,
    required this.change24h,
    required this.circulatingSupply,
    required this.totalSupply,
    required this.maxSupply,
  });

  final String id;

  final String name;
  final String symbol;
  final String imageUrl;
  final double price;
  final double marketCap;
  final double volume24h;
  final double change24h;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;

  factory Coin.fromJson(Map<String, dynamic> json) => Coin(
    id: json['id'] as String,
    name: json['name'] as String,
    symbol: (json['symbol'] as String).toUpperCase(),
    imageUrl: json['image'] as String? ?? '',
    price: _number(json['current_price']),
    marketCap: _number(json['market_cap']),
    volume24h: _number(json['total_volume']),
    change24h: _number(json['price_change_percentage_24h']),
    circulatingSupply: _optionalNumber(json['circulating_supply']),
    totalSupply: _optionalNumber(json['total_supply']),
    maxSupply: _optionalNumber(json['max_supply']),
  );

  static double _number(dynamic value) => (value as num?)?.toDouble() ?? 0;
  static double? _optionalNumber(dynamic value) => (value as num?)?.toDouble();
}
