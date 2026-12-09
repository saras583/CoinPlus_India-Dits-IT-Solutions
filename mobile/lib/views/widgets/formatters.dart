String compactMoney(double value) {
  final absolute = value.abs();
  if (absolute >= 1e12) return '\$${(value / 1e12).toStringAsFixed(2)}T';
  if (absolute >= 1e9) return '\$${(value / 1e9).toStringAsFixed(2)}B';
  if (absolute >= 1e6) return '\$${(value / 1e6).toStringAsFixed(2)}M';
  if (absolute >= 1e3) return '\$${(value / 1e3).toStringAsFixed(2)}K';
  return '\$${value.toStringAsFixed(absolute < 1 ? 4 : 2)}';
}

String fullMoney(double value) {
  final decimals = value < 1 ? 4 : 2;
  final parts = value.toStringAsFixed(decimals).split('.');
  final grouped = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '\$$grouped.${parts[1]}';
}

String compactNumber(double? value) {
  if (value == null) return '—';
  if (value.abs() >= 1e9) return '${(value / 1e9).toStringAsFixed(2)}B';
  if (value.abs() >= 1e6) return '${(value / 1e6).toStringAsFixed(2)}M';
  if (value.abs() >= 1e3) return '${(value / 1e3).toStringAsFixed(2)}K';
  return value.toStringAsFixed(2);
}
