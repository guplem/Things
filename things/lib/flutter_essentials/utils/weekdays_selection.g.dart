// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekdays_selection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeekdaysSelection _$WeekdaysSelectionFromJson(Map<String, dynamic> json) =>
    WeekdaysSelection(
      monday: json['monday'] as bool? ?? false,
      tuesday: json['tuesday'] as bool? ?? false,
      wednesday: json['wednesday'] as bool? ?? false,
      thursday: json['thursday'] as bool? ?? false,
      friday: json['friday'] as bool? ?? false,
      saturday: json['saturday'] as bool? ?? false,
      sunday: json['sunday'] as bool? ?? false,
    );

Map<String, dynamic> _$WeekdaysSelectionToJson(WeekdaysSelection instance) =>
    <String, dynamic>{
      'monday': instance.monday,
      'tuesday': instance.tuesday,
      'wednesday': instance.wednesday,
      'thursday': instance.thursday,
      'friday': instance.friday,
      'saturday': instance.saturday,
      'sunday': instance.sunday,
    };
