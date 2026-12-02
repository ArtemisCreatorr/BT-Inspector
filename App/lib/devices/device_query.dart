import '../bluetooth/bt_device.dart';

/// FR-08: sort orders of the device lists.
enum DeviceSort { connected, name, type, lastSeen }

/// What the device lists need to know about an entry to search, filter and sort it.
class DeviceListItem<T> {
  const DeviceListItem({
    required this.value,
    required this.address,
    required this.name,
    required this.category,
    required this.connected,
    required this.lastSeen,
    this.favorite = false,
    this.searchTerms = const [],
  });

  /// The underlying entry, e.g. a live device or a stored one.
  final T value;
  final String address;
  final String name;
  final DeviceCategory category;
  final bool connected;
  final DateTime lastSeen;
  final bool favorite;

  /// Additional texts the search looks at, e.g. manufacturer or original name.
  final List<String?> searchTerms;

  bool matches(String text) {
    final needle = text.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return [
      name,
      address,
      ...searchTerms,
    ].any((term) => term != null && term.toLowerCase().contains(needle));
  }
}

/// FR-08: search text, filters and sort order of a device list.
class DeviceQuery {
  const DeviceQuery({
    this.text = '',
    this.categories = const {},
    this.connectedOnly = false,
    this.sort = DeviceSort.connected,
  });

  final String text;

  /// Only these categories; empty means all.
  final Set<DeviceCategory> categories;
  final bool connectedOnly;
  final DeviceSort sort;

  bool get isFiltering =>
      text.trim().isNotEmpty || categories.isNotEmpty || connectedOnly;

  DeviceQuery copyWith({
    String? text,
    Set<DeviceCategory>? categories,
    bool? connectedOnly,
    DeviceSort? sort,
  }) => DeviceQuery(
    text: text ?? this.text,
    categories: categories ?? this.categories,
    connectedOnly: connectedOnly ?? this.connectedOnly,
    sort: sort ?? this.sort,
  );

  DeviceQuery toggleCategory(DeviceCategory category) {
    final next = {...categories};
    if (!next.remove(category)) next.add(category);
    return copyWith(categories: next);
  }

  /// The matching items, favourites first (FR-07), then in the chosen order.
  List<DeviceListItem<T>> apply<T>(Iterable<DeviceListItem<T>> items) {
    final result = items
        .where((item) => item.matches(text))
        .where((item) => !connectedOnly || item.connected)
        .where(
          (item) => categories.isEmpty || categories.contains(item.category),
        )
        .toList();
    result.sort(_compare);
    return result;
  }

  int _compare(DeviceListItem<Object?> a, DeviceListItem<Object?> b) {
    if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    final primary = switch (sort) {
      DeviceSort.connected =>
        a.connected == b.connected ? 0 : (a.connected ? -1 : 1),
      DeviceSort.name => 0,
      DeviceSort.type => a.category.index.compareTo(b.category.index),
      DeviceSort.lastSeen => b.lastSeen.compareTo(a.lastSeen),
    };
    return primary != 0 ? primary : byName;
  }
}
