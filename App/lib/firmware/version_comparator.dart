/// NFR-05: compares version strings by their numeric parts, so "1.10.0" is newer than
/// "1.9.0". Prefixes and separators such as "v", "V1.2", "1_2_3" or "1.2.3 (build)" are ignored.
abstract final class VersionComparator {
  static final _numbers = RegExp(r'\d+');

  /// The numeric parts of [version], e.g. "v2.10.3-beta" -> [2, 10, 3].
  static List<int> parts(String version) => _numbers
      .allMatches(version)
      .map((m) => int.parse(m.group(0)!))
      .toList(growable: false);

  /// Negative if [a] is older than [b], zero if equal, positive if newer.
  /// Returns null if one of them contains no number at all.
  /// Missing trailing parts count as zero ("1.2" == "1.2.0").
  static int? compare(String a, String b) {
    final left = parts(a);
    final right = parts(b);
    if (left.isEmpty || right.isEmpty) return null;
    final length = left.length > right.length ? left.length : right.length;
    for (var i = 0; i < length; i++) {
      final l = i < left.length ? left[i] : 0;
      final r = i < right.length ? right[i] : 0;
      if (l != r) return l.compareTo(r);
    }
    return 0;
  }

  /// Whether [candidate] is strictly newer than [installed].
  static bool isNewer(String candidate, String installed) =>
      (compare(candidate, installed) ?? 0) > 0;
}
