// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependency_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_DependencyFS _$$_DependencyFSFromJson(Map<String, dynamic> json) =>
    _$_DependencyFS(
      dependentId: json['dependentId'] as String,
      dependentGroupId: json['dependentGroupId'] as String,
      requiredId: json['requiredId'] as String,
      requiredGroupId: json['requiredGroupId'] as String,
      id: json['id'] as String?,
    );

Map<String, dynamic> _$$_DependencyFSToJson(_$_DependencyFS instance) =>
    <String, dynamic>{
      'dependentId': instance.dependentId,
      'dependentGroupId': instance.dependentGroupId,
      'requiredId': instance.requiredId,
      'requiredGroupId': instance.requiredGroupId,
      'id': instance.id,
    };
