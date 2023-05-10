// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_GroupFS _$$_GroupFSFromJson(Map<String, dynamic> json) => _$_GroupFS(
      id: json['id'] as String?,
      creationId: json['creationId'] as String? ?? "",
      name: json['name'] as String?,
      description: json['description'] as String?,
      members:
          (json['members'] as List<dynamic>).map((e) => e as String).toSet(),
    );

Map<String, dynamic> _$$_GroupFSToJson(_$_GroupFS instance) =>
    <String, dynamic>{
      'id': instance.id,
      'creationId': instance.creationId,
      'name': instance.name,
      'description': instance.description,
      'members': instance.members.toList(),
    };
