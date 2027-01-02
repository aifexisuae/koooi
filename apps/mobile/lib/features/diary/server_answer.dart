import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/data_providers.dart';
import '../../data/diary_api.dart';

/// Something the server works out from the angler's catches: its answer, or
/// the last one kept on the phone ([saved]) when it cannot be reached. Never
/// an error, so a missing connection is not retried behind the angler's back.
typedef ServerAnswer<T> = ({T? value, bool saved});

/// Asks the server and keeps the answer under [name] for this angler and
/// language. Asks again after every finished sync, which may have added,
/// changed or removed catches.
Future<ServerAnswer<T>> askOrKept<T>(
  Ref ref,
  String name, {
  required Future<Map<String, dynamic>> Function(DiaryApi api, String locale)
  ask,
  required T Function(Map<String, dynamic> json) parse,
}) async {
  final uid = ref.watch(signedInUidProvider);
  final api = ref.watch(diaryApiProvider);
  if (uid == null || api == null) return (value: null, saved: false);
  ref.listen(syncControllerProvider, (_, next) {
    if (next == SyncStatus.synced) ref.invalidateSelf();
  });
  final db = ref.watch(localDbProvider);
  final locale = (await ref.watch(localeProvider.future)).languageCode;
  final key = '$name:$uid:$locale';
  try {
    final json = await ask(api, locale);
    final value = parse(json);
    await db.writeSetting(key, jsonEncode(json));
    return (value: value, saved: false);
  } on Exception {
    final kept = await db.readSetting(key);
    if (kept == null) return (value: null, saved: false);
    return (
      value: parse(jsonDecode(kept) as Map<String, dynamic>),
      saved: true,
    );
  }
}
