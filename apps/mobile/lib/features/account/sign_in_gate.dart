import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../app/providers.dart';
import 'account_providers.dart';

/// Shows [child] to signed-in users; guests get a prompt to sign in.
/// The database enforces this too: guests cannot write anything.
/// In prototype mode nothing is written to the backend, so guests pass.
class SignInGate extends ConsumerWidget {
  const SignInGate({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The prototype keeps drafts on the device only, so guests may try it.
    if (ref.watch(prototypeModeProvider)) return child;
    final user = ref.watch(authUserProvider).value;
    if (user != null) return child;
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.signInToLog,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(l.signInToLogBody, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push('/account'),
                child: Text(l.signInTitle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
