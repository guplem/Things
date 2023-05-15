// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_DependencyFS _$$_DependencyFSFromJson(Map<String, dynamic> json) =>
    _$_DependencyFS(
      dependent: DependencyFS._thingReferenceFromJson(json['dependent']),
      required: DependencyFS._thingReferenceFromJson(json['required']),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$$_DependencyFSToJson(_$_DependencyFS instance) =>
    <String, dynamic>{
      'dependent': DependencyFS._thingReferenceToJson(instance.dependent),
      'required': DependencyFS._thingReferenceToJson(instance.required),
      'id': instance.id,
    };
