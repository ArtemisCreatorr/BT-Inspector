import 'package:bt_inspector/bluetooth/bt_device.dart';
import 'package:bt_inspector/devices/device_query.dart';
import 'package:flutter_test/flutter_test.dart';

DeviceListItem<String> item(
  String name, {
  DeviceCategory category = DeviceCategory.unknown,
  bool connected = false,
  int seenDay = 1,
  bool favorite = false,
  String? manufacturer,
}) => DeviceListItem(
  value: name,
  address: 'AA:$name',
  name: name,
  category: category,
  connected: connected,
  lastSeen: DateTime(2026, 1, seenDay),
  favorite: favorite,
  searchTerms: [manufacturer],
);

void main() {
  final items = [
    item('Watch', category: DeviceCategory.wearable, seenDay: 3),
    item('buds', category: DeviceCategory.audio, connected: true, seenDay: 1),
    item(
      'Controller',
      category: DeviceCategory.gamepad,
      seenDay: 2,
      manufacturer: 'Microsoft',
    ),
    item('Speaker', category: DeviceCategory.audio, favorite: true),
  ];

  List<String> names(DeviceQuery query) =>
      query.apply(items).map((i) => i.value).toList();

  test('sorts favourites first, then by the chosen order', () {
    expect(names(const DeviceQuery()), [
      'Speaker',
      'buds',
      'Controller',
      'Watch',
    ]);
    expect(names(const DeviceQuery(sort: DeviceSort.name)), [
      'Speaker',
      'buds',
      'Controller',
      'Watch',
    ]);
    expect(names(const DeviceQuery(sort: DeviceSort.lastSeen)), [
      'Speaker',
      'Watch',
      'Controller',
      'buds',
    ]);
    expect(names(const DeviceQuery(sort: DeviceSort.type)), [
      'Speaker',
      'buds',
      'Watch',
      'Controller',
    ]);
  });

  test('searches name, address and extra terms case-insensitively', () {
    expect(names(const DeviceQuery(text: 'micro')), ['Controller']);
    expect(names(const DeviceQuery(text: 'aa:wat')), ['Watch']);
    expect(names(const DeviceQuery(text: '  BUDS ')), ['buds']);
  });

  test('filters by connection and category', () {
    expect(names(const DeviceQuery(connectedOnly: true)), ['buds']);
    final audio = const DeviceQuery().toggleCategory(DeviceCategory.audio);
    expect(names(audio), ['Speaker', 'buds']);
    expect(audio.isFiltering, isTrue);
    expect(audio.toggleCategory(DeviceCategory.audio).isFiltering, isFalse);
  });
}
