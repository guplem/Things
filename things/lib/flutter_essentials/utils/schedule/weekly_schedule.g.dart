// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklySchedule _$WeeklyScheduleFromJson(Map<String, dynamic> json) =>
    WeeklySchedule(
      (json['map'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, WeekSchedule.fromJson(e as Map<String, dynamic>)),
      ),
    );

Map<String, dynamic> _$WeeklyScheduleToJson(WeeklySchedule instance) =>
    <String, dynamic>{
      'map': instance.map,
    };
