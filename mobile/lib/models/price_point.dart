class PricePoint {
  const PricePoint({required this.time, required this.price});

  final DateTime time;
  final double price;

  factory PricePoint.fromJson(List<dynamic> row) => PricePoint(
    time: DateTime.fromMillisecondsSinceEpoch((row[0] as num).toInt()),
    price: (row[1] as num).toDouble(),
  );
}
