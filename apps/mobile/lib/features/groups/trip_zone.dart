/// Time zones for group trips. The server keeps a zone name with each trip,
/// so everybody sees the meeting time at the place, whatever their phone is
/// set to. Zones without summer time are enough here; any other whole hour
/// uses its fixed-offset name.
const _named = <String, Duration>{
  'Asia/Dubai': Duration(hours: 4),
  'Asia/Kolkata': Duration(hours: 5, minutes: 30),
  'Asia/Riyadh': Duration(hours: 3),
  'Asia/Kabul': Duration(hours: 4, minutes: 30),
  'Asia/Kathmandu': Duration(hours: 5, minutes: 45),
  'Asia/Yangon': Duration(hours: 6, minutes: 30),
  'Asia/Tehran': Duration(hours: 3, minutes: 30),
  'Australia/Darwin': Duration(hours: 9, minutes: 30),
};

/// The zone name for a phone at [offset] from UTC.
String tripZoneFor(Duration offset) {
  for (final MapEntry(key: name, value: o) in _named.entries) {
    if (o == offset) return name;
  }
  final h = offset.inHours;
  if (h == 0 || offset.inMinutes % 60 != 0) return 'UTC';
  // POSIX names count the other way: Etc/GMT-3 is UTC+3.
  return 'Etc/GMT${h > 0 ? '-' : '+'}${h.abs()}';
}

Duration tripZoneOffset(String zone) {
  final known = _named[zone];
  if (known != null) return known;
  final m = RegExp(r'^Etc/GMT([+-])(\d{1,2})$').firstMatch(zone);
  if (m == null) return Duration.zero;
  final h = int.parse(m.group(2)!);
  return Duration(hours: m.group(1) == '-' ? h : -h);
}

/// "UTC+5:30", shown when a trip's zone differs from the phone's.
String tripZoneLabel(String zone) {
  final m = tripZoneOffset(zone).inMinutes;
  if (m == 0) return 'UTC';
  final rest = m.abs() % 60;
  return 'UTC${m > 0 ? '+' : '−'}${m.abs() ~/ 60}'
      '${rest == 0 ? '' : ':${'$rest'.padLeft(2, '0')}'}';
}

/// The wall-clock time at the trip, as a plain date and time.
DateTime tripLocal(DateTime at, String zone) {
  final d = at.toUtc().add(tripZoneOffset(zone));
  return DateTime(d.year, d.month, d.day, d.hour, d.minute);
}

/// The moment a wall-clock time at the trip stands for.
DateTime tripInstant(DateTime local, String zone) => DateTime.utc(
  local.year,
  local.month,
  local.day,
  local.hour,
  local.minute,
).subtract(tripZoneOffset(zone));
