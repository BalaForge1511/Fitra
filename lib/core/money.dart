/// Money is always an int in paise. No floating point.
int? parsePaise(String input) {
  final m = RegExp(r'^(\d{1,11})(?:\.(\d{1,2}))?$')
      .firstMatch(input.replaceAll(',', '').trim());
  if (m == null) return null;
  return int.parse(m[1]!) * 100 + int.parse((m[2] ?? '').padRight(2, '0'));
}

/// Indian digit grouping: 12345678 -> ₹1,23,456.78
String formatInr(int paise) {
  final abs = paise.abs();
  var rupees = (abs ~/ 100).toString();
  if (rupees.length > 3) {
    final head = rupees.substring(0, rupees.length - 3).replaceAllMapped(
        RegExp(r'\B(?=(\d{2})+(?!\d))'), (_) => ',');
    rupees = '$head,${rupees.substring(rupees.length - 3)}';
  }
  final fraction = (abs % 100).toString().padLeft(2, '0');
  return '${paise < 0 ? '−' : ''}₹$rupees.$fraction';
}
