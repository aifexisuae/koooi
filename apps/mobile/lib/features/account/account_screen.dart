import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_providers.dart';
import 'auth_repository.dart';

String _failureText(AppLocalizations l, Object error) =>
    switch (error is SignInException ? error.failure : AuthFailure.generic) {
      AuthFailure.unavailable => l.signInUnavailable,
      AuthFailure.invalidCode => l.errorInvalidCode,
      AuthFailure.tooMany => l.errorTooMany,
      AuthFailure.generic => l.errorGeneric,
    };

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.watch(authRepositoryProvider);
    final user = ref.watch(authUserProvider);

    // After sign-in, adopt the language saved on the account (any device).
    ref.listen(profileProvider, (_, next) {
      final profile = next.value;
      if (profile == null || !profile.onboarded) return;
      final current = ref.read(localeProvider).value?.languageCode;
      if (current != profile.locale) {
        ref
            .read(localeProvider.notifier)
            .setLocale(
              supportedLocales.firstWhere(
                (x) => x.languageCode == profile.locale,
                orElse: () => supportedLocales.first,
              ),
            );
      }
    });

    Widget body;
    if (!repo.available) {
      body = _Message(text: l.signInUnavailable);
    } else {
      body = user.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _Message(text: l.errorGeneric),
        data: (u) => u == null ? const SignInView() : _SignedIn(user: u),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.accountTitle)),
      body: SafeArea(child: body),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

class SignInView extends ConsumerStatefulWidget {
  const SignInView({super.key});
  @override
  ConsumerState<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends ConsumerState<SignInView> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        setState(() => _error = _failureText(AppLocalizations.of(context), e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final email = _email.text.trim().toLowerCase();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _error = l.errorInvalidEmail);
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    await _run(() async {
      await ref.read(authRepositoryProvider).sendCode(email, locale: locale);
      setState(() => _sentTo = email);
    });
  }

  Future<void> _verify() async {
    final l = AppLocalizations.of(context);
    final code = _code.text.replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^\d{6,10}$').hasMatch(code)) {
      setState(() => _error = l.errorInvalidCode);
      return;
    }
    await _run(
      () => ref.read(authRepositoryProvider).verifyCode(_sentTo!, code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sentTo = _sentTo;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l.signInTitle, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        if (sentTo == null) ...[
          Text(l.signInIntro),
          const SizedBox(height: 16),
          TextField(
            key: const Key('email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l.emailLabel),
          ),
        ] else ...[
          Text(l.codeSentTo(sentTo)),
          const SizedBox(height: 16),
          TextField(
            key: const Key('code'),
            controller: _code,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l.codeLabel),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : (sentTo == null ? _send : _verify),
          child: Text(sentTo == null ? l.sendCode : l.verifyCode),
        ),
        if (sentTo != null)
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _sentTo = null;
                    _code.clear();
                    _error = null;
                  }),
            child: Text(l.useDifferentEmail),
          ),
      ],
    );
  }
}

class _SignedIn extends ConsumerWidget {
  const _SignedIn({required this.user});
  final AuthUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _Message(text: l.errorGeneric),
      data: (p) => p == null
          ? const Center(child: CircularProgressIndicator())
          : ProfileForm(user: user, profile: p),
    );
  }
}

class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, required this.user, required this.profile});
  final AuthUser user;
  final Profile profile;
  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late final _name = TextEditingController(
    text: widget.profile.displayName ?? '',
  );
  late String? _regionId = widget.profile.regionId;
  late String _locale = widget.profile.locale;
  bool _terms = false;
  bool _adult = false;
  bool _askAdult = false;
  List<District>? _districts;
  String? _error;
  bool _busy = false;

  bool get _firstRun => !widget.profile.onboarded;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(authRepositoryProvider);
    final locale = ref.read(localeProvider).value?.languageCode ?? 'ml';
    try {
      final districts = await repo.districts(locale);
      final askAdult = _firstRun && await repo.requiresAdultConfirmation();
      if (mounted) {
        setState(() {
          _districts = districts;
          _askAdult = askAdult;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = _failureText(AppLocalizations.of(context), e));
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    final error = name.isEmpty || name.length > 60
        ? l.errorNameRequired
        : _regionId == null
        ? l.errorDistrictRequired
        : _firstRun && !_terms
        ? l.errorTermsRequired
        : _firstRun && _askAdult && !_adult
        ? l.errorAdultRequired
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .saveProfile(
            displayName: name,
            regionId: _regionId!,
            locale: _locale,
            firstRun: _firstRun,
          );
      await ref
          .read(localeProvider.notifier)
          .setLocale(
            supportedLocales.firstWhere((x) => x.languageCode == _locale),
          );
      ref.invalidate(profileProvider);
      if (!mounted) return;
      // Confirm, then go back to where the person came from (or Today), so
      // saving the profile moves them on into the app.
      final saved = AppLocalizations.of(context).saved;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(saved)));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/today');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = _failureText(AppLocalizations.of(context), e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final languages = {
      'ml': l.languageMalayalam,
      'en': l.languageEnglish,
      'hi': l.languageHindi,
      'ar': l.languageArabic,
    };
    final districts = _districts;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          _firstRun ? l.setupTitle : l.accountTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(_firstRun ? l.setupIntro : l.profilePrivate),
        const SizedBox(height: 16),
        TextField(
          key: const Key('displayName'),
          controller: _name,
          maxLength: 60,
          decoration: InputDecoration(labelText: l.displayName),
        ),
        const SizedBox(height: 8),
        if (districts == null)
          const LinearProgressIndicator()
        else
          DropdownButtonFormField<String>(
            key: const Key('district'),
            initialValue: districts.any((d) => d.id == _regionId)
                ? _regionId
                : null,
            decoration: InputDecoration(labelText: l.homeDistrict),
            items: [
              for (final d in districts)
                DropdownMenuItem(value: d.id, child: Text(d.name)),
            ],
            onChanged: (v) => setState(() => _regionId = v),
          ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const Key('language'),
          initialValue: _locale,
          decoration: InputDecoration(labelText: l.appLanguage),
          items: [
            for (final e in languages.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => setState(() => _locale = v ?? _locale),
        ),
        if (_firstRun) ...[
          const SizedBox(height: 8),
          CheckboxListTile(
            key: const Key('terms'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _terms,
            onChanged: (v) => setState(() => _terms = v ?? false),
            title: Text(l.acceptTerms),
          ),
          if (_askAdult)
            CheckboxListTile(
              key: const Key('adult'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _adult,
              onChanged: (v) => setState(() => _adult = v ?? false),
              title: Text(l.confirmAdult),
            ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('save'),
          onPressed: _busy ? null : _save,
          child: Text(l.save),
        ),
        const SizedBox(height: 24),
        if (widget.user.email != null) Text(l.signedInAs(widget.user.email!)),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('signOut'),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
          child: Text(l.signOut),
        ),
      ],
    );
  }
}
