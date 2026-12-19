/// Pesos colombianos con punto de miles: 1234567 -> $1.234.567
String cop(num value) {
  final v = value.round();
  final digits = v.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return '${v < 0 ? '-' : ''}\$$out';
}

String kgText(double v) =>
    '${v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1).replaceAll('.', ',')} kg';

String kmText(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')} km';

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}
