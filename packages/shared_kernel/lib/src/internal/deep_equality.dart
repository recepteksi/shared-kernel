/// Equality by content for lists, sets and maps, and `==` for everything else.
bool deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Set && b is Set) return a.length == b.length && a.every((x) => b.any((y) => deepEquals(x, y)));
  if (a is Map && b is Map) {
    return a.length == b.length && a.keys.every((key) => b.containsKey(key) && deepEquals(a[key], b[key]));
  }
  return a == b;
}

/// A hash that agrees with [deepEquals].
int deepHash(Object? value) => switch (value) {
  final List<Object?> list => Object.hashAll(list.map(deepHash)),
  final Set<Object?> set => Object.hashAllUnordered(set.map(deepHash)),
  final Map<Object?, Object?> map => Object.hashAllUnordered(
    map.entries.map((entry) => Object.hash(entry.key, deepHash(entry.value))),
  ),
  _ => value.hashCode,
};
