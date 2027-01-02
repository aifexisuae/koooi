import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/groups_api.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/money.dart';

/// Hands a spreadsheet file to the phone's share sheet (overridden in tests).
final shareCsvProvider = Provider<Future<void> Function(String csv)>(
  (ref) => (csv) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/koooi-expenses.csv');
    try {
      await file.writeAsString(csv);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'text/csv')]),
      );
    } finally {
      // Other people's money matters too: no copy stays in the cache.
      if (await file.exists()) await file.delete();
    }
  },
);

/// One row per expense with everybody's share, then the payments.
String ledgerCsv(
  AppLocalizations l,
  GroupLedger led, {
  required String Function(String id) name,
  required String Function(String category) category,
}) {
  String money(int v) =>
      '${v < 0 ? '-' : ''}${moneyInput(v.abs(), led.decimals)}';
  final people = [for (final b in led.balances) b.memberId];
  final rows = <List<String>>[
    [
      l.spendDate,
      l.spendWhat,
      l.spendCategory,
      l.spendAmount(led.currency),
      l.spendWhoPaid,
      for (final p in people) name(p),
      l.spendNote,
    ],
    for (final e in led.expenses)
      [
        _day(e.input.spentOn),
        e.input.description,
        category(e.input.category),
        money(e.input.refund ? -e.input.amount : e.input.amount),
        e.input.payers.entries
            .map((p) => '${name(p.key)} ${money(p.value)}')
            .join('; '),
        for (final p in people)
          money((e.shares[p] ?? 0) * (e.input.refund ? -1 : 1)),
        e.input.note ?? '',
      ],
    for (final p in led.recorded)
      if (p.state == PaymentState.confirmed)
        [
          _day(p.paidOn),
          l.spendPays(name(p.from), name(p.to)),
          l.spendRecorded,
          money(p.amount),
          name(p.from),
          for (final _ in people) '',
          p.note ?? '',
        ],
    [
      '',
      l.spendBalances,
      '',
      '',
      '',
      for (final b in led.balances) money(b.net),
      '',
    ],
  ];
  // The mark at the start makes Excel read Arabic, Hindi and Malayalam.
  return '\uFEFF${rows.map((r) => r.map(_cell).join(',')).join('\r\n')}\r\n';
}

String _day(DateTime d) => d.toIso8601String().substring(0, 10);

final _number = RegExp(r'^-?\d+(\.\d+)?$');

/// A name such as "=1+1" must never run as a formula in a spreadsheet.
String _cell(String s) {
  final risky = RegExp(r'^[=+\-@\t\r]').hasMatch(s) && !_number.hasMatch(s);
  final text = risky ? "'$s" : s;
  return RegExp('[",\r\n]').hasMatch(text)
      ? '"${text.replaceAll('"', '""')}"'
      : text;
}
