import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'controllers/market_controller.dart';
import 'controllers/theme_controller.dart';
import 'data/market_repository.dart';
import 'data/market_service.dart';
import 'data/watchlist_storage.dart';
import 'views/market_app.dart';

void main() {
  final repository = MarketRepository(
    MarketService(
      // Android emulator: 10.0.2.2. iOS simulator: localhost.
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8000/api',
      ),
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              MarketController(repository, WatchlistStorage())..loadCoins(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeController()..load()),
      ],
      child: const MarketApp(),
    ),
  );
}
