import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import 'data_providers.dart';
import 'groups_api.dart';
import 'local_db.dart';

/// Keys of expenses that wait on the phone to be sent.
const expenseDraftPrefix = 'expenseDraft:';

/// An expense added without a connection.
class ExpenseDraft {
  const ExpenseDraft({
    required this.clientKey,
    required this.groupId,
    required this.input,
    this.tripId,
    this.refused,
  });

  factory ExpenseDraft.fromJson(Map<String, dynamic> j) => ExpenseDraft(
    clientKey: j['key'] as String,
    groupId: j['group'] as String,
    tripId: j['trip'] as String?,
    refused: GroupProblem.values.asNameMap()[j['refused']],
    input: ExpenseInput.fromJson(Map<String, dynamic>.from(j['input'] as Map)),
  );

  /// The server saves each key once, so sending again is always safe.
  final String clientKey;
  final String groupId;
  final String? tripId;
  final ExpenseInput input;

  /// Why the server said no; such a draft waits for the person.
  final GroupProblem? refused;

  Map<String, dynamic> toJson() => {
    'key': clientKey,
    'group': groupId,
    'trip': tripId,
    'refused': refused?.name,
    'input': input.toJson(),
  };
}

final expenseDraftsProvider = Provider<ExpenseDrafts>(
  (ref) => ExpenseDrafts(
    ref.watch(localDbProvider),
    ref.watch(signedInUidProvider) ?? '',
  ),
);

/// Expenses waiting on this phone for the signed-in person.
class ExpenseDrafts {
  ExpenseDrafts(this._db, this._uid);
  final LocalDb _db;
  final String _uid;

  // One key per group, so two open groups never overwrite each other.
  String _key(String groupId) => '$expenseDraftPrefix$_uid:$groupId';

  Future<List<ExpenseDraft>> of(String groupId) async {
    final raw = await _db.readSetting(_key(groupId));
    if (raw == null) return const [];
    return [
      for (final d in jsonDecode(raw) as List)
        ExpenseDraft.fromJson(Map<String, dynamic>.from(d as Map)),
    ];
  }

  Future<void> put(ExpenseDraft draft) => _db.transaction(() async {
    final rest = (await of(draft.groupId))
        .where((d) => d.clientKey != draft.clientKey);
    await _write(draft.groupId, [...rest, draft]);
  });

  Future<void> remove(ExpenseDraft draft) => _db.transaction(() async {
    final rest = (await of(draft.groupId))
        .where((d) => d.clientKey != draft.clientKey);
    await _write(draft.groupId, rest.toList());
  });

  Future<void> _write(String groupId, List<ExpenseDraft> drafts) =>
      _db.writeSetting(
        _key(groupId),
        jsonEncode([for (final d in drafts) d.toJson()]),
      );

  /// Sends what waits for [groupId]. Stops at the first connection problem;
  /// keeps what the server refuses, with the reason.
  Future<void> send(GroupsApi api, String groupId) async {
    for (final d in await of(groupId)) {
      if (d.refused != null) continue;
      try {
        await api.addExpense(d.groupId, d.tripId, d.clientKey, d.input);
        await remove(d);
      } on GroupException catch (e) {
        if (e.problem == GroupProblem.failed) return;
        await put(
          ExpenseDraft(
            clientKey: d.clientKey,
            groupId: d.groupId,
            tripId: d.tripId,
            input: d.input,
            refused: e.problem,
          ),
        );
      } catch (_) {
        return;
      }
    }
  }
}
