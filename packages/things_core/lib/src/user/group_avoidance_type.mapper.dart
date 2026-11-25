// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'group_avoidance_type.dart';

class GroupAvoidanceTypeMapper extends EnumMapper<GroupAvoidanceType> {
  GroupAvoidanceTypeMapper._();

  static GroupAvoidanceTypeMapper? _instance;
  static GroupAvoidanceTypeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GroupAvoidanceTypeMapper._());
    }
    return _instance!;
  }

  static GroupAvoidanceType fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  GroupAvoidanceType decode(dynamic value) {
    switch (value) {
      case 0:
        return GroupAvoidanceType.deprioritize;
      case 1:
        return GroupAvoidanceType.avoid;
      case 2:
        return GroupAvoidanceType.completelyAvoid;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(GroupAvoidanceType self) {
    switch (self) {
      case GroupAvoidanceType.deprioritize:
        return 0;
      case GroupAvoidanceType.avoid:
        return 1;
      case GroupAvoidanceType.completelyAvoid:
        return 2;
    }
  }
}

extension GroupAvoidanceTypeMapperExtension on GroupAvoidanceType {
  dynamic toValue() {
    GroupAvoidanceTypeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<GroupAvoidanceType>(this);
  }
}

