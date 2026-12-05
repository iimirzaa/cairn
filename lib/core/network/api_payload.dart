/// Backends often wrap payloads as { "data": { ... } }, sometimes nested.
/// Returns the first level of [body] that contains [key] (or the innermost one).
/// One shared helper, so the session manager and the data layer parse identically.
Map<String, dynamic> unwrapApiData(
  Map<String, dynamic> body, {
  String key = 'accessToken',
}) {
  var current = body;
  while (current[key] == null && current['data'] is Map) {
    current = Map<String, dynamic>.from(current['data'] as Map);
  }
  return current;
}
