/// Uniform response unwrapping helper supporting `{data: ...}`, bare objects, and paginated lists.
Map<String, dynamic> unwrapApiMap(dynamic body) {
  if (body is Map<String, dynamic>) {
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    return body;
  }
  return const <String, dynamic>{};
}

List<Map<String, dynamic>> unwrapApiList(dynamic body, {String? fallbackKey}) {
  if (body is List) {
    return body.whereType<Map<String, dynamic>>().toList();
  }
  if (body is Map<String, dynamic>) {
    final primary = body['data'];
    if (primary is List) {
      return primary.whereType<Map<String, dynamic>>().toList();
    }
    if (fallbackKey != null && body[fallbackKey] is List) {
      return (body[fallbackKey] as List).whereType<Map<String, dynamic>>().toList();
    }
  }
  return const <Map<String, dynamic>>[];
}
