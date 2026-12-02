import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'status_view.dart';

/// Shown when the search or filter hides all devices.
class NoMatchesView extends StatelessWidget {
  const NoMatchesView({super.key, required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatusView(
      icon: Icons.filter_alt_off_outlined,
      title: l10n.noMatches,
      actions: [
        OutlinedButton(onPressed: onClear, child: Text(l10n.clearFilter)),
      ],
    );
  }
}
