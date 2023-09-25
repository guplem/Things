// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_fs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_SectionFS _$$_SectionFSFromJson(Map<String, dynamic> json) => _$_SectionFS(
      id: json['id'] as String?,
      name: json['name'] as String? ?? "Section",
      sortIndex: json['sortIndex'] as int? ?? 0,
      enabled: json['enabled'] as bool? ?? true,
      type: $enumDecodeNullable(_$SectionTypeEnumMap, json['type']) ??
          SectionType.filter,
      sectionOf: $enumDecodeNullable(_$SectionOfEnumMap, json['sectionOf']) ??
          SectionOf.isTask,
      sectionOfId: json['sectionOfId'] as String?,
      sectionOfMax: (json['sectionOfMax'] as num?)?.toDouble(),
      sectionOfMin: (json['sectionOfMin'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$_SectionFSToJson(_$_SectionFS instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sortIndex': instance.sortIndex,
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
  SectionOf.isTask: 0,
  SectionOf.isNote: 1,
  SectionOf.isBehaviourChange: 2,
  SectionOf.duration: 3,
  SectionOf.fromGroup: 4,
  SectionOf.isBlocked: 5,
  SectionOf.isTemporallyFinished: 6,
  SectionOf.isFinished: 7,
  SectionOf.isDeleted: 8,
  SectionOf.importance: 9,
  SectionOf.total: 10,
  SectionOf.minutesRequired: 11,
  SectionOf.hoursRequired: 12,
  SectionOf.workingDaysRequired: 13,
};
