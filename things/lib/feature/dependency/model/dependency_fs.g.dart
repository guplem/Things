// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_DependencyFS _$$_DependencyFSFromJson(Map<String, dynamic> json) =>
    _$_DependencyFS(
      dependent: DependencyFS.thingReferenceFromJson(json['dependent']),
      required: DependencyFS.thingReferenceFromJson(json['required']),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$$_DependencyFSToJson(_$_DependencyFS instance) =>
    <String, dynamic>{
      'dependent': DependencyFS.thingReferenceToJson(instance.dependent),
      'required': DependencyFS.thingReferenceToJson(instance.required),
      'id': instance.id,
    };
