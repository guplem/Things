// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_UserFS _$$_UserFSFromJson(Map<String, dynamic> json) => _$_UserFS(
      id: json['id'] as String?,
      activeThing: json['activeThing'] as String?,
      activeThingGroup: json['activeThingGroup'] as String?,
      displayName: json['displayName'] as String?,
      email: json['email'] as String?,
      photoURL: json['photoURL'] as String?,
      materialVersion: json['materialVersion'] as int? ?? 3,
      useLightMode: json['useLightMode'] as bool?,
      colorSelected: json['colorSelected'] as int? ?? 0xFF009688,
      sessionStart: json['sessionStart'] == null
          ? null
          : DateTime.parse(json['sessionStart'] as String),
      activeThingSetDate: json['activeThingSetDate'] == null
          ? null
          : DateTime.parse(json['activeThingSetDate'] as String),
      sessionDuration: json['sessionDuration'] == null
          ? null
          : Duration(microseconds: json['sessionDuration'] as int),
      avoidedGroups: (json['avoidedGroups'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
      calendarWeeklySchedule: json['calendarWeeklySchedule'] == null
          ? null
          : WeeklySchedule.fromJson(
              json['calendarWeeklySchedule'] as Map<String, dynamic>),
      calendarStartDate: json['calendarStartDate'] == null
          ? null
          : DateTime.parse(json['calendarStartDate'] as String),
      daysUntilAutomaticDeletionOfFinalizedThings:
          json['daysUntilAutomaticDeletionOfFinalizedThings'] as int? ?? 7,
      daysUntilPermanentDeletionOfDeletedThings:
          json['daysUntilPermanentDeletionOfDeletedThings'] as int? ?? 30,
    );

Map<String, dynamic> _$$_UserFSToJson(_$_UserFS instance) => <String, dynamic>{
      'id': instance.id,
      'activeThing': instance.activeThing,
      'activeThingGroup': instance.activeThingGroup,
      'displayName': instance.displayName,
      'email': instance.email,
      'photoURL': instance.photoURL,
      'materialVersion': instance.materialVersion,
      'useLightMode': instance.useLightMode,
      'colorSelected': instance.colorSelected,
      'sessionStart': instance.sessionStart?.toIso8601String(),
      'activeThingSetDate': instance.activeThingSetDate?.toIso8601String(),
      'sessionDuration': instance.sessionDuration?.inMicroseconds,
      'avoidedGroups': instance.avoidedGroups.toList(),
      'calendarWeeklySchedule': instance.calendarWeeklySchedule?.toJson(),
      'calendarStartDate': instance.calendarStartDate?.toIso8601String(),
      'daysUntilAutomaticDeletionOfFinalizedThings':
          instance.daysUntilAutomaticDeletionOfFinalizedThings,
      'daysUntilPermanentDeletionOfDeletedThings':
          instance.daysUntilPermanentDeletionOfDeletedThings,
    };
