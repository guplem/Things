// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'thing_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_ThingFS _$$_ThingFSFromJson(Map<String, dynamic> json) => _$_ThingFS(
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
      endDate: json['endDate'] == null
          ? null
          : DateTime.parse(json['endDate'] as String),
      weeklySchedule: json['weeklySchedule'] == null
          ? const WeeklySchedule()
          : WeeklySchedule.fromJson(
              json['weeklySchedule'] as Map<String, dynamic>),
      priority: (json['priority'] as num?)?.toDouble() ?? 0.5,
      lastRejection: json['lastRejection'] == null
          ? null
          : DateTime.parse(json['lastRejection'] as String),
      durationMin: json['durationMin'] == null
          ? null
          : Duration(microseconds: json['durationMin'] as int),
      durationMax: json['durationMax'] == null
          ? null
          : Duration(microseconds: json['durationMax'] as int),
      repetitions: json['repetitions'] as int? ?? 1,
      repetitionsUnit:
          $enumDecodeNullable(_$TimePeriodEnumMap, json['repetitionsUnit']) ??
              TimePeriod.total,
      wait: json['wait'] as int? ?? 0,
      waitUnit: $enumDecodeNullable(_$TimePeriodEnumMap, json['waitUnit']) ??
          TimePeriod.minute,
    );

Map<String, dynamic> _$$_ThingFSToJson(_$_ThingFS instance) =>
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
      'endDate': instance.endDate?.toIso8601String(),
      'weeklySchedule': instance.weeklySchedule,
      'priority': instance.priority,
      'lastRejection': instance.lastRejection?.toIso8601String(),
      'durationMin': instance.durationMin?.inMicroseconds,
      'durationMax': instance.durationMax?.inMicroseconds,
      'repetitions': instance.repetitions,
      'repetitionsUnit': _$TimePeriodEnumMap[instance.repetitionsUnit]!,
      'wait': instance.wait,
      'waitUnit': _$TimePeriodEnumMap[instance.waitUnit]!,
    };

const _$TimePeriodEnumMap = {
  TimePeriod.minute: 'minute',
  TimePeriod.hour: 'hour',
  TimePeriod.day: 'day',
  TimePeriod.week: 'week',
  TimePeriod.month: 'month',
  TimePeriod.year: 'year',
  TimePeriod.total: 'total',
};
