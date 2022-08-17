// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_GroupFS _$$_GroupFSFromJson(Map<String, dynamic> json) => _$_GroupFS(
      name: json['name'] as String,
      members:
          (json['members'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$$_GroupFSToJson(_$_GroupFS instance) =>
    <String, dynamic>{
      'name': instance.name,
      'members': instance.members,
    };
