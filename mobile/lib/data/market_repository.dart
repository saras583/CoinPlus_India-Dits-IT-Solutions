import '../models/coin.dart';
import '../models/price_point.dart';
import 'market_service.dart';

class MarketRepository {
  MarketRepository(this._service);
  final MarketService _service;

  Future<MarketResult<List<Coin>>> getCoins() async {
    final response = await _service.getCoins();
    final rows = response['data'] as List<dynamic>;
    return MarketResult(
      data: rows
          .map((row) => Coin.fromJson(row as Map<String, dynamic>))
          .toList(),
      isMock: response['source'] == 'mock',
      message: response['message'] as String?,
    );
  }

  Future<MarketResult<Coin>> getCoin(String id) async {
    final response = await _service.getCoin(id);
    return MarketResult(
      data: Coin.fromJson(response['data'] as Map<String, dynamic>),
      isMock: response['source'] == 'mock',
      message: response['message'] as String?,
    );
  }

  Future<MarketResult<List<PricePoint>>> getChart(
    String id,
    String range,
  ) async {
    final response = await _service.getChart(id, range);
    final rows = response['data'] as List<dynamic>;
    return MarketResult(
      data: rows
          .map((row) => PricePoint.fromJson(row as List<dynamic>))
          .toList(),
      isMock: response['source'] == 'mock',
      message: response['message'] as String?,
    );
  }
}

class MarketResult<T> {
  const MarketResult({required this.data, required this.isMock, this.message});
  final T data;
  final bool isMock;
  final String? message;
}
