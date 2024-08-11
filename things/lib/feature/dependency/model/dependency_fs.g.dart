// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DependencyFSImpl _$$DependencyFSImplFromJson(Map<String, dynamic> json) =>
    _$DependencyFSImpl(
      dependent: ThingRef.fromJson(json['dependent'] as Map<String, dynamic>),
      required: ThingRef.fromJson(json['required'] as Map<String, dynamic>),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$$DependencyFSImplToJson(_$DependencyFSImpl instance) =>
    <String, dynamic>{
      'dependent': instance.dependent.toJson(),
      'required': instance.required.toJson(),
      'id': instance.id,
    };
