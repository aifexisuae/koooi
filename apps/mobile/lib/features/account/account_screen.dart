import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/palette.dart';
import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/expense_drafts.dart';
import '../../data/gear_api.dart';
import '../../data/groups_api.dart';
import '../../data/home_place.dart';
import '../../design/tokens.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../notifications/push_controller.dart';
import '../../ui/brand.dart';
import '../groups/group_ui.dart';
import 'account_providers.dart';
import '../trip/checklist_screens.dart';
import 'auth_repository.dart';
import 'home_place_field.dart';

/// Hands the exported data to the phone's share sheet, to save or send
/// (overridden in tests).
final shareExportProvider = Provider<Future<void> Function(String json)>(
  (ref) => (json) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/koooi-my-data.json');
    try {
      await file.writeAsString(json);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'application/json')]),
      );
    } finally {
      // Personal data: no copy stays behind in the app's cache.
      if (await file.exists()) await file.delete();
    }
  },
);

String _failureText(AppLocalizations l, Object error) =>
    switch (error is SignInException ? error.failure : AuthFailure.generic) {
      AuthFailure.unavailable => l.signInUnavailable,
      AuthFailure.invalidCode => l.errorInvalidCode,
      AuthFailure.tooMany => l.errorTooMany,
      AuthFailure.google => l.errorGoogle,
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

    if (!repo.available) {
      return _WelcomeLayout(child: _Message(text: l.signInUnavailable));
    }
    return user.when(
      loading: () => const _Loading(),
      error: (e, _) => _WelcomeLayout(child: _Message(text: l.errorGeneric)),
      data: (u) => u == null ? const SignInView() : _SignedIn(user: u),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Signed-out welcome: gradient page with the logo, an illustration, the
/// app's promise, language chips and the sign-in card (polish pass).
class _WelcomeLayout extends ConsumerWidget {
  const _WelcomeLayout({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final current = Localizations.localeOf(context).languageCode;
    final p = context.palette;
    void leave() => context.canPop() ? context.pop() : context.go('/today');
    return Scaffold(
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: BoxDecoration(gradient: heroGradient(p)),
        child: SafeArea(
          // Not lazy: the whole page is short and stays built for tests
          // and screen readers.
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              KoooiTokens.space5,
              KoooiTokens.space2,
              KoooiTokens.space5,
              KoooiTokens.space6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const KoooiLogo(size: 34),
                    const Spacer(),
                    HeroIconButton(
                      icon: Icons.close_rounded,
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      onPressed: leave,
                    ),
                  ],
                ),
                const SizedBox(height: KoooiTokens.space2),
                const Center(
                  child: SizedBox(height: 150, child: WelcomeScene()),
                ),
                const SizedBox(height: KoooiTokens.space4),
                Text(
                  l.welcomeHeadline,
                  style: theme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: KoooiTokens.space2),
                Text(
                  l.welcomeTagline,
                  style: theme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: KoooiTokens.space5),
                Wrap(
                  spacing: KoooiTokens.space2,
                  runSpacing: KoooiTokens.space2,
                  children: [
                    for (final (code, name) in [
                      ('ml', l.languageMalayalam),
                      ('en', l.languageEnglish),
                      ('hi', l.languageHindi),
                      ('ar', l.languageArabic),
                    ])
                      _LanguageChip(
                        label: name,
                        selected: code == current,
                        onTap: () => ref
                            .read(localeProvider.notifier)
                            .setLocale(Locale(code)),
                      ),
                  ],
                ),
                const SizedBox(height: KoooiTokens.space5),
                Card(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      KoooiTokens.space5,
                    ),
                    child: child,
                  ),
                ),
                const SizedBox(height: KoooiTokens.space2),
                TextButton(
                  onPressed: leave,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text(l.exploreAsGuest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: KoooiTokens.touchTargetMin,
        ),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: KoooiTokens.space4,
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(KoooiTokens.radiusPill),
          border: Border.all(
            color: Colors.white.withValues(alpha: selected ? 1 : 0.3),
            width: 1.5,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? context.palette.primary : Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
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
  late final StreamSubscription<void> _googleFailures;

  @override
  void initState() {
    super.initState();
    _googleFailures = ref
        .read(authRepositoryProvider)
        .googleFailures
        .listen(
          (_) =>
              setState(() => _error = AppLocalizations.of(context).errorGoogle),
        );
  }

  @override
  void dispose() {
    unawaited(_googleFailures.cancel());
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
    final theme = Theme.of(context).textTheme;
    return _WelcomeLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.signInTitle, style: theme.titleLarge),
          const SizedBox(height: KoooiTokens.space1),
          Text(
            sentTo == null ? l.signInIntro : l.codeSentTo(sentTo),
            style: theme.bodyMedium?.copyWith(color: KoooiTokens.textMuted),
          ),
          const SizedBox(height: KoooiTokens.space4),
          if (sentTo == null)
            TextField(
              key: const Key('email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l.emailLabel,
                prefixIcon: const Icon(Icons.mail_outline_rounded),
              ),
            )
          else
            TextField(
              key: const Key('code'),
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 6,
              ),
              decoration: InputDecoration(
                labelText: l.codeLabel,
                prefixIcon: const Icon(Icons.password_rounded),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: KoooiTokens.space3),
            _ErrorText(_error!),
          ],
          const SizedBox(height: KoooiTokens.space4),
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
          if (sentTo == null && flagOn(ref, 'auth.google_mobile')) ...[
            const SizedBox(height: KoooiTokens.space3),
            Text(
              l.signInOr,
              textAlign: TextAlign.center,
              style: theme.bodyMedium?.copyWith(color: KoooiTokens.textMuted),
            ),
            const SizedBox(height: KoooiTokens.space3),
            OutlinedButton.icon(
              key: const Key('google'),
              onPressed: _busy
                  ? null
                  : () =>
                        _run(ref.read(authRepositoryProvider).signInWithGoogle),
              icon: Image.asset(
                'assets/images/google_g.png',
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
              label: Text(l.continueWithGoogle),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(
        Icons.error_outline_rounded,
        color: KoooiTokens.danger,
        size: 20,
      ),
      const SizedBox(width: KoooiTokens.space2),
      Expanded(
        child: Text(text, style: const TextStyle(color: KoooiTokens.danger)),
      ),
    ],
  );
}

class _SignedIn extends ConsumerWidget {
  const _SignedIn({required this.user});
  final AuthUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    return profile.when(
      loading: () => const _Loading(),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l.accountTitle)),
        body: _Message(text: l.errorGeneric),
      ),
      data: (p) =>
          p == null ? const _Loading() : ProfileForm(user: user, profile: p),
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

  /// A newly chosen home; null keeps the saved one.
  HomePlace? _home;
  bool _homeFromHere = false;

  /// Until setup is done the account only holds a default language (Google
  /// sign-up sends none), so start from the one the app is showing.
  late String _locale = widget.profile.homeName == null
      ? ref.read(localeProvider).value?.languageCode ?? widget.profile.locale
      : widget.profile.locale;
  bool _terms = false;
  bool _adult = false;
  bool _askAdult = false;
  String? _error;
  bool _busy = false;

  bool get _firstRun => !widget.profile.onboarded;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.profile.homeName == null) _suggestHome();
  }

  /// Fills in the town the phone is in for a new angler, who can change it.
  Future<void> _suggestHome() async {
    // Listened to, so the lookup isn't dropped midway.
    final lookup = ref.listenManual(townHereProvider.future, (_, _) {});
    final home = (await lookup.read()).home;
    lookup.close();
    if (!mounted || home == null || _home != null) return;
    setState(() {
      _home = home;
      _homeFromHere = true;
    });
  }

  Future<void> _load() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final askAdult = _firstRun && await repo.requiresAdultConfirmation();
      if (mounted) setState(() => _askAdult = askAdult);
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

  /// Asks the angler to type DELETE, then deletes the account on the server.
  Future<void> _exportData() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final json = await ref.read(authRepositoryProvider).exportData();
      await ref.read(shareExportProvider)(json);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.errorGeneric)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteDialog(),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      await ref.read(localDbProvider).deleteSettings(groupKeptPrefix);
      await ref.read(localDbProvider).deleteSettings(expenseDraftPrefix);
      messenger.showSnackBar(SnackBar(content: Text(l.deleteAccountDone)));
      if (mounted) context.go('/today');
    } on DeleteRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.reason == 'staff_account'
                ? l.deleteAccountStaff
                : l.deleteAccountFailed,
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.deleteAccountFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    final error = name.isEmpty || name.length > 60
        ? l.errorNameRequired
        : _home == null && widget.profile.homeName == null
        ? l.errorHomeRequired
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
            home: _home,
            locale: _locale,
            firstRun: _firstRun,
            adultConfirmed: _firstRun && _askAdult && _adult,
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
    final theme = Theme.of(context).textTheme;
    final name = widget.profile.displayName?.trim() ?? '';
    final savedHome = widget.profile.homeName;
    final email = widget.user.email;
    final web = ref.watch(webUrlProvider);
    final lang = Localizations.localeOf(context).languageCode;
    return KoooiHeroScaffold(
      hero: KoooiHero(
        leading: context.canPop() ? const HeroBackButton() : null,
        title: Text(_firstRun ? l.setupTitle : l.accountTitle),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: KoooiTokens.space2),
          child: Row(
            children: [
              _Avatar(name: name),
              const SizedBox(width: KoooiTokens.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    const SizedBox(height: KoooiTokens.space1),
                    Wrap(
                      spacing: KoooiTokens.space3,
                      runSpacing: KoooiTokens.space1,
                      children: [
                        if (savedHome != null)
                          _HeroFact(Icons.location_on_outlined, savedHome),
                        _HeroFact(Icons.lock_outline, l.privateProfileShort),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(KoooiTokens.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.groupProfile, style: theme.titleLarge),
                const SizedBox(height: KoooiTokens.space1),
                Text(
                  _firstRun ? l.setupIntro : l.profilePrivate,
                  style: theme.bodyMedium?.copyWith(
                    color: KoooiTokens.textMuted,
                  ),
                ),
                const SizedBox(height: KoooiTokens.space5),
                TextField(
                  key: const Key('displayName'),
                  controller: _name,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l.displayName,
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: KoooiTokens.space2),
                HomePlaceField(
                  name: _home?.name ?? savedHome,
                  fromHere: _homeFromHere,
                  onChanged: (home, {required fromHere}) => setState(() {
                    _home = home;
                    _homeFromHere = fromHere;
                  }),
                ),
                const SizedBox(height: KoooiTokens.space4),
                DropdownButtonFormField<String>(
                  key: const Key('language'),
                  initialValue: _locale,
                  decoration: InputDecoration(
                    labelText: l.appLanguage,
                    prefixIcon: const Icon(Icons.translate),
                  ),
                  borderRadius: BorderRadius.circular(KoooiTokens.radiusLg),
                  items: [
                    for (final e in languages.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() => _locale = v ?? _locale),
                ),
                if (_firstRun) ...[
                  const SizedBox(height: KoooiTokens.space2),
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
                  const SizedBox(height: KoooiTokens.space3),
                  _ErrorText(_error!),
                ],
                const SizedBox(height: KoooiTokens.space5),
                FilledButton(
                  key: const Key('save'),
                  onPressed: _busy ? null : _save,
                  child: Text(l.save),
                ),
              ],
            ),
          ),
        ),
        GroupLabel(l.groupMore),
        GroupedList(
          children: [
            if (!_firstRun)
              GroupedTile(
                key: const Key('openInbox'),
                icon: Icons.notifications_outlined,
                tone: TileTone.sun,
                title: l.inboxTitle,
                onTap: () => context.push('/notifications'),
              ),
            if (!_firstRun && ref.watch(supportApiProvider) != null)
              GroupedTile(
                key: const Key('openSupport'),
                icon: Icons.support_agent_outlined,
                tone: TileTone.aqua,
                title: l.supportTitle,
                onTap: () => context.push('/support'),
              ),
            if (!_firstRun && ref.watch(checklistApiProvider) != null)
              GroupedTile(
                key: const Key('openChecklists'),
                icon: Icons.checklist_rounded,
                tone: TileTone.leaf,
                title: l.checklistRecent,
                onTap: () => context.push('/checklists'),
              ),
            if (!_firstRun)
              GroupedTile(
                icon: Icons.menu_book_outlined,
                tone: TileTone.leaf,
                title: l.diary,
                onTap: () => context.push('/diary'),
              ),
            if (!_firstRun && groupsOn(ref))
              GroupedTile(
                key: const Key('openGroups'),
                icon: Icons.groups_outlined,
                tone: TileTone.aqua,
                title: l.groupsTitle,
                subtitle: l.groupsTileSubtitle,
                onTap: () => context.push('/groups'),
              ),
            if (!_firstRun && ref.watch(gearApiProvider) != null)
              GroupedTile(
                key: const Key('openGear'),
                icon: Icons.phishing_rounded,
                tone: TileTone.aqua,
                title: l.gearTitle,
                subtitle: l.gearTileSubtitle,
                onTap: () => context.push('/gear'),
              ),
            GroupedTile(
              icon: Icons.palette_outlined,
              tone: TileTone.slate,
              title: l.settingsColourTheme,
              onTap: () => context.push('/settings'),
            ),
            if (!_firstRun)
              GroupedTile(
                key: const Key('exportData'),
                icon: Icons.download_outlined,
                tone: TileTone.slate,
                title: l.exportData,
                subtitle: l.exportDataSubtitle,
                onTap: _busy ? null : _exportData,
              ),
            GroupedTile(
              key: const Key('signOut'),
              icon: Icons.logout_rounded,
              tone: TileTone.coral,
              title: l.signOut,
              subtitle: email == null ? null : l.signedInAs(email),
              destructive: true,
              onTap: () async {
                // This device stops getting the member's pushes first.
                await ref.read(pushControllerProvider.notifier).forget();
                // Group pages kept for offline use go; unsent expenses stay
                // for the next sign-in of the same person.
                await ref.read(localDbProvider).deleteSettings(groupKeptPrefix);
                await ref.read(authRepositoryProvider).signOut();
              },
            ),
            if (!_firstRun)
              GroupedTile(
                key: const Key('deleteAccount'),
                icon: Icons.delete_forever_outlined,
                tone: TileTone.coral,
                title: l.deleteAccount,
                subtitle: l.deleteAccountSubtitle,
                destructive: true,
                onTap: _busy ? null : _deleteAccount,
              ),
          ],
        ),
        if (web.isNotEmpty) ...[
          GroupLabel(l.groupLegal),
          GroupedList(
            children: [
              for (final (key, path, title, icon) in [
                ('legalPrivacy', 'privacy', l.legalPrivacy, Icons.lock_outline),
                (
                  'legalTerms',
                  'terms',
                  l.legalTerms,
                  Icons.description_outlined,
                ),
                (
                  'legalCommunity',
                  'community-rules',
                  l.legalCommunity,
                  Icons.groups_outlined,
                ),
              ])
                GroupedTile(
                  key: Key(key),
                  icon: icon,
                  tone: TileTone.slate,
                  title: title,
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => ref.read(linkOpenerProvider)(
                    Uri.parse('$web/$lang/legal/$path'),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _HeroFact extends StatelessWidget {
  const _HeroFact(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.88)),
      const SizedBox(width: KoooiTokens.space1),
      Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.88))),
    ],
  );
}

/// Initial on an accent tile; a person icon until a name is saved.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Container(
    width: 68,
    height: 68,
    decoration: BoxDecoration(
      color: context.palette.accent,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 3),
    ),
    alignment: Alignment.center,
    child: name.isEmpty
        ? const Icon(
            Icons.person_rounded,
            size: 34,
            color: KoooiTokens.colorNeutral900,
          )
        : Text(
            name.characters.first.toUpperCase(),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: KoooiTokens.colorNeutral900,
            ),
          ),
  );
}

/// Confirmation that needs the word DELETE typed, so a stray tap cannot
/// erase an angler's diary.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();
  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ok = _text.text.trim() == 'DELETE';
    return AlertDialog(
      title: Text(l.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteAccountBody),
          const SizedBox(height: KoooiTokens.space3),
          TextField(
            key: const Key('deleteConfirm'),
            controller: _text,
            autocorrect: false,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l.deleteAccountTypeHint),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const Key('deleteConfirmButton'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: ok ? () => Navigator.of(context).pop(true) : null,
          child: Text(l.deleteAccountConfirm),
        ),
      ],
    );
  }
}
