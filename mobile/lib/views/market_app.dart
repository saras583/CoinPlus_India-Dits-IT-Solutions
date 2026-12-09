import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import 'market_home_view.dart';
import 'splash_view.dart';

class MarketApp extends StatelessWidget {
  const MarketApp({super.key});

  @override
  Widget build(BuildContext context) => Consumer<ThemeController>(
    builder: (context, themeController, _) => MaterialApp(
      title: 'CoinScope',
      debugShowCheckedModeBanner: false,
      themeMode: themeController.isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF645BFF),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8A82FF),
          brightness: Brightness.dark,
          surface: const Color(0xFF11141C),
        ),
        scaffoldBackgroundColor: const Color(0xFF0C0F15),
        cardTheme: const CardThemeData(
          color: Color(0xFF151923),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const SplashView(),
    ),
  );
}
