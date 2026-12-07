import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../placeholder/placeholder_screen.dart';

/// Language switch and account entry, shared by every tab's app bar.
List<Widget> commonAppBarActions(BuildContext context) {
  final l = AppLocalizations.of(context);
  return [
    const LanguageMenu(),
    IconButton(
      icon: const Icon(Icons.palette_outlined),
      tooltip: l.settings,
      onPressed: () => context.push('/settings'),
    ),
    IconButton(
      icon: const Icon(Icons.account_circle_outlined),
      tooltip: l.account,
      onPressed: () => context.push('/account'),
    ),
  ];
}
