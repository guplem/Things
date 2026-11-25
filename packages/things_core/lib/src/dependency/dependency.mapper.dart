// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'dependency.dart';

class FinishedStatusMapper extends EnumMapper<FinishedStatus> {
  FinishedStatusMapper._();

  static FinishedStatusMapper? _instance;
  static FinishedStatusMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FinishedStatusMapper._());
    }
    return _instance!;
  }

  static FinishedStatus fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  FinishedStatus decode(dynamic value) {
    switch (value) {
      case 0:
        return FinishedStatus.fullyFinished;
      case 1:
        return FinishedStatus.temporallyFinished;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(FinishedStatus self) {
    switch (self) {
      case FinishedStatus.fullyFinished:
        return 0;
      case FinishedStatus.temporallyFinished:
        return 1;
    }
  }
}

extension FinishedStatusMapperExtension on FinishedStatus {
  dynamic toValue() {
    FinishedStatusMapper.ensureInitialized();
    return MapperContainer.globals.toValue<FinishedStatus>(this);
  }
}

class DependencyMapper extends ClassMapperBase<Dependency> {
  DependencyMapper._();

  static DependencyMapper? _instance;
  static DependencyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DependencyMapper._());
      FinishedStatusMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'Dependency';

  static String _$thingId(Dependency v) => v.thingId;
  static const Field<Dependency, String> _f$thingId = Field(
    'thingId',
    _$thingId,
  );
  static String _$groupId(Dependency v) => v.groupId;
  static const Field<Dependency, String> _f$groupId = Field(
    'groupId',
    _$groupId,
  );
  static FinishedStatus _$completionCriteria(Dependency v) =>
      v.completionCriteria;
  static const Field<Dependency, FinishedStatus> _f$completionCriteria = Field(
    'completionCriteria',
    _$completionCriteria,
  );
  static String? _$dependantThingId(Dependency v) => v.dependantThingId;
  static const Field<Dependency, String> _f$dependantThingId = Field(
    'dependantThingId',
    _$dependantThingId,
    opt: true,
  );

  @override
  final MappableFields<Dependency> fields = const {
    #thingId: _f$thingId,
    #groupId: _f$groupId,
    #completionCriteria: _f$completionCriteria,
    #dependantThingId: _f$dependantThingId,
  };

  static Dependency _instantiate(DecodingData data) {
    return Dependency(
      thingId: data.dec(_f$thingId),
      groupId: data.dec(_f$groupId),
      completionCriteria: data.dec(_f$completionCriteria),
      dependantThingId: data.dec(_f$dependantThingId),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static Dependency fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Dependency>(map);
  }

  static Dependency fromJson(String json) {
    return ensureInitialized().decodeJson<Dependency>(json);
  }
}

mixin DependencyMappable {
  String toJson() {
    return DependencyMapper.ensureInitialized().encodeJson<Dependency>(
      this as Dependency,
    );
  }

  Map<String, dynamic> toMap() {
    return DependencyMapper.ensureInitialized().encodeMap<Dependency>(
      this as Dependency,
    );
  }

  DependencyCopyWith<Dependency, Dependency, Dependency> get copyWith =>
      _DependencyCopyWithImpl<Dependency, Dependency>(
        this as Dependency,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DependencyMapper.ensureInitialized().stringifyValue(
      this as Dependency,
    );
  }

  @override
  bool operator ==(Object other) {
    return DependencyMapper.ensureInitialized().equalsValue(
      this as Dependency,
      other,
    );
  }

  @override
  int get hashCode {
    return DependencyMapper.ensureInitialized().hashValue(this as Dependency);
  }
}

extension DependencyValueCopy<$R, $Out>
    on ObjectCopyWith<$R, Dependency, $Out> {
  DependencyCopyWith<$R, Dependency, $Out> get $asDependency =>
      $base.as((v, t, t2) => _DependencyCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DependencyCopyWith<$R, $In extends Dependency, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? thingId,
    String? groupId,
    FinishedStatus? completionCriteria,
    String? dependantThingId,
  });
  DependencyCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DependencyCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, Dependency, $Out>
    implements DependencyCopyWith<$R, Dependency, $Out> {
  _DependencyCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Dependency> $mapper =
      DependencyMapper.ensureInitialized();
  @override
  $R call({
    String? thingId,
    String? groupId,
    FinishedStatus? completionCriteria,
    Object? dependantThingId = $none,
  }) => $apply(
    FieldCopyWithData({
      if (thingId != null) #thingId: thingId,
      if (groupId != null) #groupId: groupId,
      if (completionCriteria != null) #completionCriteria: completionCriteria,
      if (dependantThingId != $none) #dependantThingId: dependantThingId,
    }),
  );
  @override
  Dependency $make(CopyWithData data) => Dependency(
    thingId: data.get(#thingId, or: $value.thingId),
    groupId: data.get(#groupId, or: $value.groupId),
    completionCriteria: data.get(
      #completionCriteria,
      or: $value.completionCriteria,
    ),
    dependantThingId: data.get(#dependantThingId, or: $value.dependantThingId),
  );

  @override
  DependencyCopyWith<$R2, Dependency, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DependencyCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

