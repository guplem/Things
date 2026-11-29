import "package:things_core/src/thing/thing_fs.dart";

/// Reads a stored Thing document the way the app always has, so every client sees the same Thing.
///
/// [stored] is the document's fields in the stored JSON form. Firestore keeps [id] and [groupId] in the
/// document path, so they come as arguments. Two legacy fields are still read:
///  - `priority`, the old name of `importance`, wins over `importance`;
///  - `completionDate`, the old single completion, joins `completionDates` when it is not there yet.
///
/// [parseDate] reads that old completion. An old app may have stored it without an offset, which `DateTime.parse` reads
/// in the zone of the machine; a client that must not use that zone (the CLI) passes its own parser, which returns a UTC
/// date.
ThingFS thingFromStored(
  Map<String, dynamic> stored, {
  required String id,
  required String groupId,
  DateTime Function(String text) parseDate = DateTime.parse,
}) {
  ThingFS thing = ThingFSMapper.fromMap(<String, dynamic>{...stored, "id": id, "groupId": groupId});

  final Object? priority = stored["priority"];
  if (priority != null) thing = thing.copyWith(importance: (priority as num).toDouble());

  final Object? completionDate = stored["completionDate"];
  if (completionDate != null) {
    final DateTime oldDate = parseDate(completionDate as String);
    if (!thing.completionDates.contains(oldDate)) thing = thing.copyWith(completionDates: <DateTime>[...thing.completionDates, oldDate]);
  }

  return thing;
}
