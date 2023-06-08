// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_DependencyFS _$$_DependencyFSFromJson(Map<String, dynamic> json) =>
    _$_DependencyFS(
      dependent: ThingRef.fromJson(json['dependent'] as Map<String, dynamic>),
      required: ThingRef.fromJson(json['required'] as Map<String, dynamic>),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$$_DependencyFSToJson(_$_DependencyFS instance) =>
    <String, dynamic>{
      'dependent': instance.dependent.toJson(),
      'required': instance.required.toJson(),
      'id': instance.id,
    };
