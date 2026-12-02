import 'package:bt_inspector/firmware/version_comparator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compares numeric parts, not text', () {
    expect(VersionComparator.isNewer('1.10.0', '1.9.0'), isTrue);
    expect(VersionComparator.isNewer('1.9.0', '1.10.0'), isFalse);
    expect(VersionComparator.isNewer('2.0', '1.99.99'), isTrue);
  });

  test('treats missing parts as zero', () {
    expect(VersionComparator.compare('1.2', '1.2.0'), 0);
    expect(VersionComparator.compare('1.2.0.1', '1.2'), greaterThan(0));
  });

  test('ignores prefixes and separators', () {
    expect(VersionComparator.compare('v5.17.3202.0', '5.17.3202'), 0);
    expect(VersionComparator.compare('V1_2_3', '1.2.3'), 0);
    expect(VersionComparator.isNewer('1.0.1 (build 7)', '1.0.0'), isTrue);
  });

  test('returns null when there is nothing to compare', () {
    expect(VersionComparator.compare('beta', '1.0'), isNull);
    expect(VersionComparator.isNewer('', '1.0'), isFalse);
  });
}
