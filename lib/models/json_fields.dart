typedef Json = Map<String, dynamic>;

List<T> jsonList<T>(Object? value, T Function(Json) fromJson) =>
    (value as List<dynamic>).map((item) => fromJson(item as Json)).toList();

String jsonId(Object? value) {
  if (value is int || (value is String && value.trim().isNotEmpty)) {
    return value.toString();
  }
  throw const FormatException('Invalid ID');
}

double jsonAmount(Object? value) {
  final amount = value is num
      ? value.toDouble()
      : double.tryParse(value as String);
  if (amount == null || !amount.isFinite) {
    throw const FormatException('Invalid amount');
  }
  return amount;
}
