// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_UserFS _$$_UserFSFromJson(Map<String, dynamic> json) => _$_UserFS(
      id: json['id'] as String?,
      selectedGroup: json['selectedGroup'] as String?,
      activeThing: json['activeThing'] as String?,
      useMaterial3: json['useMaterial3'] as bool? ?? true,
      useLightMode: json['useLightMode'] as bool? ?? true,
      colorSelected: json['colorSelected'] as String? ?? "0xFF009688",
    );

Map<String, dynamic> _$$_UserFSToJson(_$_UserFS instance) => <String, dynamic>{
      'id': instance.id,
      'selectedGroup': instance.selectedGroup,
      'activeThing': instance.activeThing,
      'useMaterial3': instance.useMaterial3,
      'useLightMode': instance.useLightMode,
      'colorSelected': instance.colorSelected,
    };
