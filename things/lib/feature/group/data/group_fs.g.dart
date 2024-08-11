// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GroupFSImpl _$$GroupFSImplFromJson(Map<String, dynamic> json) =>
    _$GroupFSImpl(
      id: json['id'] as String?,
      creationId: json['creationId'] as String? ?? "",
      name: json['name'] as String?,
      description: json['description'] as String?,
      members:
          (json['members'] as List<dynamic>).map((e) => e as String).toSet(),
    );

Map<String, dynamic> _$$GroupFSImplToJson(_$GroupFSImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'creationId': instance.creationId,
      'name': instance.name,
      'description': instance.description,
      'members': instance.members.toList(),
    };
