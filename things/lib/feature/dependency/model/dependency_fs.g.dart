// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_DependencyFS _$$_DependencyFSFromJson(Map<String, dynamic> json) =>
    _$_DependencyFS(
      dependent: ThingRef.fromJsonItem(json['dependent']),
      required: ThingRef.fromJsonItem(json['required']),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$$_DependencyFSToJson(_$_DependencyFS instance) =>
    <String, dynamic>{
      'dependent': ThingRef.itemToJson(instance.dependent),
      'required': ThingRef.itemToJson(instance.required),
      'id': instance.id,
    };
