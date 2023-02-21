// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: non_constant_identifier_names

part of 'user_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_UserFS _$$_UserFSFromJson(Map<String, dynamic> json) => _$_UserFS(
      id: json['id'] as String?,
      selectedGroup: json['selectedGroup'] as String?,
      activeThing: json['activeThing'] as String?,
      activeThingGroup: json['activeThingGroup'] as String?,
      displayName: json['displayName'] as String?,
      email: json['email'] as String?,
      photoURL: json['photoURL'] as String?,
      materialVersion: json['materialVersion'] as int? ?? 3,
      useLightMode: json['useLightMode'] as bool? ?? true,
      colorSelected: json['colorSelected'] as int? ?? 0xFF009688,
      sessionStart: json['sessionStart'] == null
          ? null
          : DateTime.parse(json['sessionStart'] as String),
      sessionDuration: json['sessionDuration'] == null
          ? null
          : Duration(microseconds: json['sessionDuration'] as int),
    );

Map<String, dynamic> _$$_UserFSToJson(_$_UserFS instance) => <String, dynamic>{
      'id': instance.id,
      'selectedGroup': instance.selectedGroup,
      'activeThing': instance.activeThing,
      'activeThingGroup': instance.activeThingGroup,
      'displayName': instance.displayName,
      'email': instance.email,
      'photoURL': instance.photoURL,
      'materialVersion': instance.materialVersion,
      'useLightMode': instance.useLightMode,
      'colorSelected': instance.colorSelected,
      'sessionStart': instance.sessionStart?.toIso8601String(),
      'sessionDuration': instance.sessionDuration?.inMicroseconds,
    };
