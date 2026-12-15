import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Gear categories the backend accepts, in display order (S12-01).
const gearCategories = [
  'reel',
  'rod',
  'lure',
  'line',
  'hook',
  'net',
  'boat',
  'other',
];

/// Line types the backend accepts.
const lineTypes = ['braid', 'mono', 'fluoro'];

/// Upkeep status worked out on the server: overdue, soon or ok.
enum GearStatus {
  overdue,
  soon,
  ok;

  static GearStatus parse(Object? v) => switch (v) {
    'overdue' => overdue,
    'soon' => soon,
    _ => ok,
  };
}

/// The line currently on a reel, with its health.
class LineInfo {
  const LineInfo({
    required this.id,
    required this.type,
    required this.spooledAt,
    required this.sessionsSince,
    required this.daysSince,
    required this.intervalSessions,
    required this.intervalDays,
    required this.healthPct,
    required this.status,
    this.brand,
    this.strengthLb,
  });

  factory LineInfo.fromJson(Map<String, dynamic> j) => LineInfo(
    id: j['id'] as String,
    brand: j['brand'] as String?,
    type: j['type'] as String? ?? 'mono',
    strengthLb: (j['strength_lb'] as num?)?.toDouble(),
    spooledAt: DateTime.parse(j['spooled_at'] as String),
    sessionsSince: (j['sessions_since'] as num?)?.toInt() ?? 0,
    daysSince: (j['days_since'] as num?)?.toInt() ?? 0,
    intervalSessions: (j['interval_sessions'] as num?)?.toInt() ?? 15,
    intervalDays: (j['interval_days'] as num?)?.toInt() ?? 180,
    healthPct: (j['health_pct'] as num?)?.toInt() ?? 0,
    status: GearStatus.parse(j['status']),
  );

  final String id;
  final String? brand;
  final String type;
  final double? strengthLb;
  final DateTime spooledAt;
  final int sessionsSince;
  final int daysSince;
  final int intervalSessions;
  final int intervalDays;

  /// Share of the line's life used (can pass 100).
  final int healthPct;
  final GearStatus status;
}

/// One of my gear items with its line and upkeep summary.
class GearItem {
  const GearItem({
    required this.id,
    required this.name,
    required this.category,
    this.brand,
    this.model,
    this.series,
    this.specs = const {},
    this.purchasedAt,
    this.pricePaid,
    this.notes,
    this.line,
    this.maintenanceCount = 0,
    this.overdueCount = 0,
    this.dueSoonCount = 0,
    this.nextDueAt,
    this.status = GearStatus.ok,
  });

  factory GearItem.fromJson(Map<String, dynamic> j) => GearItem(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    category: j['category'] as String? ?? 'other',
    brand: j['brand'] as String?,
    model: j['model'] as String?,
    series: j['series'] as String?,
    specs: {
      for (final e in ((j['specs'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value}',
    },
    purchasedAt: j['purchased_at'] == null
        ? null
        : DateTime.parse(j['purchased_at'] as String),
    pricePaid: (j['price_paid'] as num?)?.toDouble(),
    notes: j['notes'] as String?,
    line: j['line'] is Map
        ? LineInfo.fromJson(Map<String, dynamic>.from(j['line'] as Map))
        : null,
    maintenanceCount: (j['maintenance_count'] as num?)?.toInt() ?? 0,
    overdueCount: (j['overdue_count'] as num?)?.toInt() ?? 0,
    dueSoonCount: (j['due_soon_count'] as num?)?.toInt() ?? 0,
    nextDueAt: j['next_due_at'] == null
        ? null
        : DateTime.parse(j['next_due_at'] as String),
    status: GearStatus.parse(j['status']),
  );

  final String id;
  final String name;
  final String category;
  final String? brand;
  final String? model;
  final String? series;
  final Map<String, String> specs;
  final DateTime? purchasedAt;
  final double? pricePaid;
  final String? notes;
  final LineInfo? line;
  final int maintenanceCount;
  final int overdueCount;
  final int dueSoonCount;
  final DateTime? nextDueAt;
  final GearStatus status;
}

/// One upkeep row: a task, or the current line on a reel ([isLine]).
class UpkeepItem {
  const UpkeepItem({
    required this.id,
    required this.isLine,
    required this.gearItemId,
    required this.gearName,
    required this.category,
    required this.status,
    this.task,
    this.intervalDays,
    this.intervalSessions,
    this.lastDoneAt,
    this.sessionsSince = 0,
    this.daysLeft,
    this.sessionsLeft,
    this.dueAt,
  });

  factory UpkeepItem.fromJson(Map<String, dynamic> j) => UpkeepItem(
    id: j['id'] as String,
    isLine: j['kind'] == 'line',
    gearItemId: j['gear_item_id'] as String,
    gearName: j['gear_name'] as String? ?? '',
    category: j['category'] as String? ?? 'other',
    task: j['task'] as String?,
    intervalDays: (j['interval_days'] as num?)?.toInt(),
    intervalSessions: (j['interval_sessions'] as num?)?.toInt(),
    lastDoneAt: j['last_done_at'] == null
        ? null
        : DateTime.parse(j['last_done_at'] as String),
    sessionsSince: (j['sessions_since'] as num?)?.toInt() ?? 0,
    daysLeft: (j['days_left'] as num?)?.toInt(),
    sessionsLeft: (j['sessions_left'] as num?)?.toInt(),
    dueAt: j['due_at'] == null ? null : DateTime.parse(j['due_at'] as String),
    status: GearStatus.parse(j['status']),
  );

  final String id;
  final bool isLine;
  final String gearItemId;
  final String gearName;
  final String category;
  final String? task;
  final int? intervalDays;
  final int? intervalSessions;
  final DateTime? lastDoneAt;
  final int sessionsSince;
  final int? daysLeft;
  final int? sessionsLeft;
  final DateTime? dueAt;
  final GearStatus status;
}

/// What a gear scan read from the photo. Only the fields it found are set.
class GearSuggestion {
  const GearSuggestion({
    this.name,
    this.brand,
    this.model,
    this.series,
    this.category,
    this.confidence,
    this.specs = const {},
  });

  factory GearSuggestion.fromJson(Map<String, dynamic> j) => GearSuggestion(
    name: j['name'] as String?,
    brand: j['brand'] as String?,
    model: j['model'] as String?,
    series: j['series'] as String?,
    category: j['category'] as String?,
    confidence: (j['confidence'] as num?)?.toDouble(),
    specs: {
      for (final e in ((j['specs'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value}',
    },
  );

  final String? name;
  final String? brand;
  final String? model;
  final String? series;
  final String? category;
  final double? confidence;
  final Map<String, String> specs;

  bool get isEmpty =>
      name == null &&
      brand == null &&
      model == null &&
      series == null &&
      specs.isEmpty;
}

/// What a gear item form saves.
class GearDraft {
  const GearDraft({
    required this.name,
    required this.category,
    this.brand,
    this.model,
    this.series,
    this.specs = const {},
    this.purchasedAt,
    this.pricePaid,
    this.notes,
  });

  final String name;
  final String category;
  final String? brand;
  final String? model;
  final String? series;
  final Map<String, String> specs;
  final DateTime? purchasedAt;
  final double? pricePaid;
  final String? notes;
}

/// Why a scan did not return a suggestion.
enum ScanProblem { off, quota, failed }

class ScanException implements Exception {
  const ScanException(this.problem);
  final ScanProblem problem;
}

abstract class GearApi {
  Future<List<GearItem>> myGear();
  Future<List<UpkeepItem>> upkeep();
  Future<String> saveItem(GearDraft draft, {String? id});
  Future<void> deleteItem(String id);
  Future<void> logLineChange(
    String gearItemId, {
    required String type,
    String? brand,
    double? strengthLb,
    DateTime? spooledAt,
  });
  Future<void> addTask(
    String gearItemId,
    String task, {
    int? intervalDays,
    int? intervalSessions,
  });
  Future<void> markDone(String taskId);
  Future<GearSuggestion> scan(Uint8List image, String mimeType);
}

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SupabaseGearApi implements GearApi {
  SupabaseGearApi(this._client);
  final SupabaseClient _client;

  List<Map<String, dynamic>> _rows(Object? data) => [
    for (final r in (data as List? ?? const []))
      Map<String, dynamic>.from(r as Map),
  ];

  @override
  Future<List<GearItem>> myGear() async => [
    for (final r in _rows(await _client.rpc('my_gear_summary')))
      GearItem.fromJson(r),
  ];

  @override
  Future<List<UpkeepItem>> upkeep() async => [
    for (final r in _rows(await _client.rpc('my_gear_upkeep')))
      UpkeepItem.fromJson(r),
  ];

  @override
  Future<String> saveItem(GearDraft d, {String? id}) async => await _client.rpc(
    'save_gear_item',
    params: {
      'p_id': id,
      'p_name': d.name,
      'p_category': d.category,
      'p_brand': d.brand,
      'p_model': d.model,
      'p_series': d.series,
      'p_specs': d.specs,
      'p_purchased_at': d.purchasedAt == null ? null : _date(d.purchasedAt!),
      'p_price_paid': d.pricePaid,
      'p_notes': d.notes,
    },
  ) as String;

  @override
  Future<void> deleteItem(String id) =>
      _client.rpc('delete_gear_item', params: {'p_id': id});

  @override
  Future<void> logLineChange(
    String gearItemId, {
    required String type,
    String? brand,
    double? strengthLb,
    DateTime? spooledAt,
  }) => _client.rpc(
    'log_line_change',
    params: {
      'p_gear_item_id': gearItemId,
      'p_line_type': type,
      'p_line_brand': brand,
      'p_line_strength_lb': strengthLb,
      'p_spooled_at': _date(spooledAt ?? DateTime.now()),
    },
  );

  @override
  Future<void> addTask(
    String gearItemId,
    String task, {
    int? intervalDays,
    int? intervalSessions,
  }) => _client.rpc(
    'save_gear_maintenance',
    params: {
      'p_gear_item_id': gearItemId,
      'p_task': task,
      'p_interval_days': intervalDays,
      'p_interval_sessions': intervalSessions,
    },
  );

  @override
  Future<void> markDone(String taskId) =>
      _client.rpc('mark_gear_maintenance_done', params: {'p_id': taskId});

  @override
  Future<GearSuggestion> scan(Uint8List image, String mimeType) async {
    try {
      final res = await _client.functions.invoke(
        'identify-gear',
        body: {'image_base64': base64Encode(image), 'mime_type': mimeType},
      );
      final data = res.data;
      if (data is Map && data['suggestion'] is Map) {
        return GearSuggestion.fromJson(
          Map<String, dynamic>.from(data['suggestion'] as Map),
        );
      }
      throw const ScanException(ScanProblem.failed);
    } on FunctionException catch (e) {
      final reason = e.details is Map ? (e.details as Map)['error'] : null;
      throw ScanException(switch (reason) {
        'ai_disabled' || 'budget' => ScanProblem.off,
        'quota' => ScanProblem.quota,
        _ => ScanProblem.failed,
      });
    }
  }
}

/// Gear RPCs; overridden in main() when Supabase is configured.
final gearApiProvider = Provider<GearApi?>((ref) => null);

/// A photo for a gear scan: bytes and type, or null if cancelled.
typedef GearPhoto = ({Uint8List bytes, String mimeType});
typedef GearPhotoPicker = Future<GearPhoto?> Function({required bool camera});

/// Takes or picks the photo for a gear scan. Kept in memory only: the scan
/// does not store it. Overridden in tests.
final gearPhotoPickerProvider = Provider<GearPhotoPicker>(
  (ref) => pickGearPhoto,
);

Future<GearPhoto?> pickGearPhoto({required bool camera}) async {
  final picked = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    // Labels stay readable at this size; well under the 5 MB limit.
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 85,
    requestFullMetadata: false,
  );
  if (picked == null) return null;
  final name = picked.name.toLowerCase();
  final mime = name.endsWith('.png')
      ? 'image/png'
      : name.endsWith('.webp')
      ? 'image/webp'
      : 'image/jpeg';
  return (bytes: await picked.readAsBytes(), mimeType: mime);
}
