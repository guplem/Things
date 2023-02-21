// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: non_constant_identifier_names

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_DependencyFS _$$_DependencyFSFromJson(Map<String, dynamic> json) =>
    _$_DependencyFS(
      id: json['id'] as String?,
      dependentId: json['dependentId'] as String,
      dependentGroupId: json['dependentGroupId'] as String,
      requiredId: json['requiredId'] as String,
      requiredGroupId: json['requiredGroupId'] as String,
    );

Map<String, dynamic> _$$_DependencyFSToJson(_$_DependencyFS instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dependentId': instance.dependentId,
      'dependentGroupId': instance.dependentGroupId,
      'requiredId': instance.requiredId,
      'requiredGroupId': instance.requiredGroupId,
    };
