import 'package:material_ui/material_ui.dart';

class CoinIcon extends StatelessWidget {
  const CoinIcon({
    super.key,
    required this.url,
    required this.symbol,
    this.size = 42,
  });

  final String url;
  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size / 2),
    child: SizedBox(
      width: size,
      height: size,
      child: url.isEmpty
          ? _fallback(context)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(context),
            ),
    ),
  );

  Widget _fallback(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Center(
      child: Text(
        symbol.isEmpty ? '?' : symbol.characters.first,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
