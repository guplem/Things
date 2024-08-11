// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SectionFSImpl _$$SectionFSImplFromJson(Map<String, dynamic> json) =>
    _$SectionFSImpl(
      id: json['id'] as String?,
      name: json['name'] as String? ?? "Section",
      sortIndex: (json['sortIndex'] as num?)?.toInt() ?? 0,
      group: (json['group'] as num?)?.toInt() ?? -1,
      enabled: json['enabled'] as bool? ?? true,
      type: $enumDecodeNullable(_$SectionTypeEnumMap, json['type']) ??
          SectionType.filter,
      sectionOf: $enumDecodeNullable(_$SectionOfEnumMap, json['sectionOf']) ??
          SectionOf.type,
      sectionOfId: json['sectionOfId'] as String?,
      sectionOfMax: (json['sectionOfMax'] as num?)?.toDouble(),
      sectionOfMin: (json['sectionOfMin'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$SectionFSImplToJson(_$SectionFSImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sortIndex': instance.sortIndex,
      'group': instance.group,
      'enabled': instance.enabled,
      'type': _$SectionTypeEnumMap[instance.type]!,
      'sectionOf': _$SectionOfEnumMap[instance.sectionOf]!,
      'sectionOfId': instance.sectionOfId,
      'sectionOfMax': instance.sectionOfMax,
      'sectionOfMin': instance.sectionOfMin,
    };

const _$SectionTypeEnumMap = {
  SectionType.filter: 0,
  SectionType.stat: 1,
};

const _$SectionOfEnumMap = {
  SectionOf.type: 0,
  SectionOf.importance: 1,
  SectionOf.duration: 2,
  SectionOf.group: 3,
  SectionOf.readiness: 4,
  SectionOf.completion: 5,
  SectionOf.archive: 6,
  SectionOf.total: 7,
  SectionOf.timeRequired: 8,
};
