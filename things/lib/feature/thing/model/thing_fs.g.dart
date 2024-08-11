// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'thing_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ThingFSImpl _$$ThingFSImplFromJson(Map<String, dynamic> json) =>
    _$ThingFSImpl(
      id: json['id'] as String?,
      creationId: json['creationId'] as String? ?? "",
      groupId: json['groupId'] as String,
      name: json['name'] as String?,
      description: json['description'] as String?,
      completionDates: (json['completionDates'] as List<dynamic>?)
              ?.map((e) => DateTime.parse(e as String))
              .toList() ??
          const [],
      deletionDate: json['deletionDate'] == null
          ? null
          : DateTime.parse(json['deletionDate'] as String),
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      finishDate: json['finishDate'] == null
          ? null
          : DateTime.parse(json['finishDate'] as String),
      weeklySchedule: json['weeklySchedule'] == null
          ? null
          : WeeklySchedule.fromJson(
              json['weeklySchedule'] as Map<String, dynamic>),
      importance: (json['importance'] as num?)?.toDouble() ?? 2 / 3,
      lastRejection: json['lastRejection'] == null
          ? null
          : DateTime.parse(json['lastRejection'] as String),
      durationMin: json['durationMin'] == null
          ? Duration.zero
          : Duration(microseconds: (json['durationMin'] as num).toInt()),
      durationMax: json['durationMax'] == null
          ? const Duration(minutes: 5)
          : Duration(microseconds: (json['durationMax'] as num).toInt()),
      repetitions: (json['repetitions'] as num?)?.toInt() ?? 1,
      repetitionsUnit:
          $enumDecodeNullable(_$TimePeriodEnumMap, json['repetitionsUnit']) ??
              TimePeriod.total,
      wait: (json['wait'] as num?)?.toInt() ?? 0,
      waitUnit: $enumDecodeNullable(_$TimePeriodEnumMap, json['waitUnit']) ??
          TimePeriod.day,
    );

Map<String, dynamic> _$$ThingFSImplToJson(_$ThingFSImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'creationId': instance.creationId,
      'groupId': instance.groupId,
      'name': instance.name,
      'description': instance.description,
      'completionDates':
          instance.completionDates.map((e) => e.toIso8601String()).toList(),
      'deletionDate': instance.deletionDate?.toIso8601String(),
      'startDate': instance.startDate?.toIso8601String(),
      'finishDate': instance.finishDate?.toIso8601String(),
      'weeklySchedule': instance.weeklySchedule?.toJson(),
      'importance': instance.importance,
      'lastRejection': instance.lastRejection?.toIso8601String(),
      'durationMin': instance.durationMin.inMicroseconds,
      'durationMax': instance.durationMax.inMicroseconds,
      'repetitions': instance.repetitions,
      'repetitionsUnit': _$TimePeriodEnumMap[instance.repetitionsUnit]!,
      'wait': instance.wait,
      'waitUnit': _$TimePeriodEnumMap[instance.waitUnit]!,
    };

const _$TimePeriodEnumMap = {
  TimePeriod.minute: 0,
  TimePeriod.hour: 1,
  TimePeriod.day: 2,
  TimePeriod.week: 3,
  TimePeriod.month: 4,
  TimePeriod.year: 5,
  TimePeriod.total: -1,
  TimePeriod.anyTime: -2,
};
