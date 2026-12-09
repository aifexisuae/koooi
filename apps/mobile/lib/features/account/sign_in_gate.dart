import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/brand.dart';
import '../../app/providers.dart';
import 'account_providers.dart';

/// Shows [child] to signed-in users; guests get a prompt to sign in.
/// The database enforces this too: guests cannot write anything.
/// In prototype mode nothing is written to the backend, so guests pass.
class SignInGate extends ConsumerWidget {
  const SignInGate({
    super.key,
    required this.title,
    required this.child,
    this.promptTitle,
    this.promptBody,
  });
  final String title;
  final Widget child;

  /// Prompt texts; default to the catch-diary wording.
  final String Function(AppLocalizations l)? promptTitle;
  final String Function(AppLocalizations l)? promptBody;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The prototype keeps drafts on the device only, so guests may try it.
    if (ref.watch(prototypeModeProvider)) return child;
    final user = ref.watch(authUserProvider).value;
    if (user != null) return child;
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(KoooiTokens.space4),
        children: [
          EmptyState(
            title: promptTitle?.call(l) ?? l.signInToLog,
            body: promptBody?.call(l) ?? l.signInToLogBody,
            action: FilledButton(
              onPressed: () => context.push('/account'),
              child: Text(l.signInTitle),
            ),
          ),
        ],
      ),
    );
  }
}
