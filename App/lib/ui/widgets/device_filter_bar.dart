import 'package:flutter/material.dart';

import '../../bluetooth/bt_device.dart';
import '../../devices/device_query.dart';
import '../../l10n/generated/app_localizations.dart';
import '../labels.dart';

/// FR-08: search field, sort menu and filter chips above a device list.
class DeviceFilterBar extends StatefulWidget {
  const DeviceFilterBar({
    super.key,
    required this.query,
    required this.onChanged,
    required this.categories,
  });

  final DeviceQuery query;
  final ValueChanged<DeviceQuery> onChanged;

  /// Categories that occur in the list; only those get a chip.
  final Set<DeviceCategory> categories;

  @override
  State<DeviceFilterBar> createState() => _DeviceFilterBarState();
}

class _DeviceFilterBarState extends State<DeviceFilterBar> {
  late final TextEditingController _search = TextEditingController(
    text: widget.query.text,
  );

  @override
  void didUpdateWidget(DeviceFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query.text != _search.text) _search.text = widget.query.text;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = widget.query;
    final categories = widget.categories.toList()
      ..sort((a, b) => a.index.compareTo(b.index));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: SearchBar(
            controller: _search,
            hintText: l10n.searchHint,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            trailing: [
              if (query.text.isNotEmpty)
                IconButton(
                  tooltip: l10n.clearFilter,
                  onPressed: () => widget.onChanged(query.copyWith(text: '')),
                  icon: const Icon(Icons.close),
                ),
            ],
            onChanged: (text) => widget.onChanged(query.copyWith(text: text)),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              PopupMenuButton<DeviceSort>(
                initialValue: query.sort,
                onSelected: (sort) =>
                    widget.onChanged(query.copyWith(sort: sort)),
                itemBuilder: (_) => [
                  for (final sort in DeviceSort.values)
                    PopupMenuItem(
                      value: sort,
                      child: Text(_sortLabel(l10n, sort)),
                    ),
                ],
                child: Chip(
                  avatar: const Icon(Icons.sort, size: 18),
                  label: Text(l10n.sortBy(_sortLabel(l10n, query.sort))),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(l10n.filterConnected),
                selected: query.connectedOnly,
                onSelected: (value) =>
                    widget.onChanged(query.copyWith(connectedOnly: value)),
              ),
              for (final category in categories) ...[
                const SizedBox(width: 8),
                FilterChip(
                  avatar: Icon(category.icon, size: 18),
                  label: Text(category.label(l10n)),
                  selected: query.categories.contains(category),
                  onSelected: (_) =>
                      widget.onChanged(query.toggleCategory(category)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static String _sortLabel(AppLocalizations l10n, DeviceSort sort) =>
      switch (sort) {
        DeviceSort.connected => l10n.sortConnected,
        DeviceSort.name => l10n.sortName,
        DeviceSort.type => l10n.sortType,
        DeviceSort.lastSeen => l10n.sortLastSeen,
      };
}
