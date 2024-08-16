// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'dependency_fs.dart';

class DependencyFSMapper extends SubClassMapperBase<DependencyFS> {
  DependencyFSMapper._();

  static DependencyFSMapper? _instance;
  static DependencyFSMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DependencyFSMapper._());
      FirestoreDocumentMapper.ensureInitialized().addSubMapper(_instance!);
      ThingRefMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DependencyFS';

  static String? _$id(DependencyFS v) => v.id;
  static const Field<DependencyFS, String> _f$id = Field('id', _$id, opt: true);
  static String _$creationId(DependencyFS v) => v.creationId;
  static const Field<DependencyFS, String> _f$creationId =
      Field('creationId', _$creationId, opt: true, def: "");
  static ThingRef _$dependent(DependencyFS v) => v.dependent;
  static const Field<DependencyFS, ThingRef> _f$dependent =
      Field('dependent', _$dependent);
  static ThingRef _$required(DependencyFS v) => v.required;
  static const Field<DependencyFS, ThingRef> _f$required =
      Field('required', _$required);

  @override
  final MappableFields<DependencyFS> fields = const {
    #id: _f$id,
    #creationId: _f$creationId,
    #dependent: _f$dependent,
    #required: _f$required,
  };

  @override
  final String discriminatorKey = 'documentType';
  @override
  final dynamic discriminatorValue = "Dependency";
  @override
  late final ClassMapperBase superMapper =
      FirestoreDocumentMapper.ensureInitialized();

  static DependencyFS _instantiate(DecodingData data) {
    return DependencyFS(
        id: data.dec(_f$id),
        creationId: data.dec(_f$creationId),
        dependent: data.dec(_f$dependent),
        required: data.dec(_f$required));
  }

  @override
  final Function instantiate = _instantiate;

  static DependencyFS fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DependencyFS>(map);
  }

  static DependencyFS fromJson(String json) {
    return ensureInitialized().decodeJson<DependencyFS>(json);
  }
}

mixin DependencyFSMappable {
  String toJson() {
    return DependencyFSMapper.ensureInitialized()
        .encodeJson<DependencyFS>(this as DependencyFS);
  }

  Map<String, dynamic> toMap() {
    return DependencyFSMapper.ensureInitialized()
        .encodeMap<DependencyFS>(this as DependencyFS);
  }

  DependencyFSCopyWith<DependencyFS, DependencyFS, DependencyFS> get copyWith =>
      _DependencyFSCopyWithImpl(this as DependencyFS, $identity, $identity);
  @override
  String toString() {
    return DependencyFSMapper.ensureInitialized()
        .stringifyValue(this as DependencyFS);
  }

  @override
  bool operator ==(Object other) {
    return DependencyFSMapper.ensureInitialized()
        .equalsValue(this as DependencyFS, other);
  }

  @override
  int get hashCode {
    return DependencyFSMapper.ensureInitialized()
        .hashValue(this as DependencyFS);
  }
}

extension DependencyFSValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DependencyFS, $Out> {
  DependencyFSCopyWith<$R, DependencyFS, $Out> get $asDependencyFS =>
      $base.as((v, t, t2) => _DependencyFSCopyWithImpl(v, t, t2));
}

abstract class DependencyFSCopyWith<$R, $In extends DependencyFS, $Out>
    implements FirestoreDocumentCopyWith<$R, $In, $Out> {
  ThingRefCopyWith<$R, ThingRef, ThingRef> get dependent;
  ThingRefCopyWith<$R, ThingRef, ThingRef> get required;
  @override
  $R call(
      {String? id,
      String? creationId,
      ThingRef? dependent,
      ThingRef? required});
  DependencyFSCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DependencyFSCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DependencyFS, $Out>
    implements DependencyFSCopyWith<$R, DependencyFS, $Out> {
  _DependencyFSCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DependencyFS> $mapper =
      DependencyFSMapper.ensureInitialized();
  @override
  ThingRefCopyWith<$R, ThingRef, ThingRef> get dependent =>
      $value.dependent.copyWith.$chain((v) => call(dependent: v));
  @override
  ThingRefCopyWith<$R, ThingRef, ThingRef> get required =>
      $value.required.copyWith.$chain((v) => call(required: v));
  @override
  $R call(
          {Object? id = $none,
          String? creationId,
          ThingRef? dependent,
          ThingRef? required}) =>
      $apply(FieldCopyWithData({
        if (id != $none) #id: id,
        if (creationId != null) #creationId: creationId,
        if (dependent != null) #dependent: dependent,
        if (required != null) #required: required
      }));
  @override
  DependencyFS $make(CopyWithData data) => DependencyFS(
      id: data.get(#id, or: $value.id),
      creationId: data.get(#creationId, or: $value.creationId),
      dependent: data.get(#dependent, or: $value.dependent),
      required: data.get(#required, or: $value.required));

  @override
  DependencyFSCopyWith<$R2, DependencyFS, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _DependencyFSCopyWithImpl($value, $cast, t);
}
