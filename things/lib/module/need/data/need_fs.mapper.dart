// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'need_fs.dart';

class NeedFSMapper extends SubClassMapperBase<NeedFS> {
  NeedFSMapper._();

  static NeedFSMapper? _instance;
  static NeedFSMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = NeedFSMapper._());
      FirestoreDocumentMapper.ensureInitialized().addSubMapper(_instance!);
    }
    return _instance!;
  }

  @override
  final String id = 'NeedFS';

  static String? _$id(NeedFS v) => v.id;
  static const Field<NeedFS, String> _f$id = Field('id', _$id, opt: true);
  static String _$creationId(NeedFS v) => v.creationId;
  static const Field<NeedFS, String> _f$creationId = Field(
    'creationId',
    _$creationId,
    opt: true,
    def: "",
  );
  static String _$name(NeedFS v) => v.name;
  static const Field<NeedFS, String> _f$name = Field('name', _$name);

  @override
  final MappableFields<NeedFS> fields = const {
    #id: _f$id,
    #creationId: _f$creationId,
    #name: _f$name,
  };

  @override
  final String discriminatorKey = 'documentType';
  @override
  final dynamic discriminatorValue = "Need";
  @override
  late final ClassMapperBase superMapper =
      FirestoreDocumentMapper.ensureInitialized();

  static NeedFS _instantiate(DecodingData data) {
    return NeedFS(
      id: data.dec(_f$id),
      creationId: data.dec(_f$creationId),
      name: data.dec(_f$name),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static NeedFS fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<NeedFS>(map);
  }

  static NeedFS fromJson(String json) {
    return ensureInitialized().decodeJson<NeedFS>(json);
  }
}

mixin NeedFSMappable {
  String toJson() {
    return NeedFSMapper.ensureInitialized().encodeJson<NeedFS>(this as NeedFS);
  }

  Map<String, dynamic> toMap() {
    return NeedFSMapper.ensureInitialized().encodeMap<NeedFS>(this as NeedFS);
  }

  NeedFSCopyWith<NeedFS, NeedFS, NeedFS> get copyWith =>
      _NeedFSCopyWithImpl<NeedFS, NeedFS>(this as NeedFS, $identity, $identity);
  @override
  String toString() {
    return NeedFSMapper.ensureInitialized().stringifyValue(this as NeedFS);
  }

  @override
  bool operator ==(Object other) {
    return NeedFSMapper.ensureInitialized().equalsValue(this as NeedFS, other);
  }

  @override
  int get hashCode {
    return NeedFSMapper.ensureInitialized().hashValue(this as NeedFS);
  }
}

extension NeedFSValueCopy<$R, $Out> on ObjectCopyWith<$R, NeedFS, $Out> {
  NeedFSCopyWith<$R, NeedFS, $Out> get $asNeedFS =>
      $base.as((v, t, t2) => _NeedFSCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class NeedFSCopyWith<$R, $In extends NeedFS, $Out>
    implements FirestoreDocumentCopyWith<$R, $In, $Out> {
  @override
  $R call({String? id, String? creationId, String? name});
  NeedFSCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _NeedFSCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, NeedFS, $Out>
    implements NeedFSCopyWith<$R, NeedFS, $Out> {
  _NeedFSCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<NeedFS> $mapper = NeedFSMapper.ensureInitialized();
  @override
  $R call({Object? id = $none, String? creationId, String? name}) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (creationId != null) #creationId: creationId,
      if (name != null) #name: name,
    }),
  );
  @override
  NeedFS $make(CopyWithData data) => NeedFS(
    id: data.get(#id, or: $value.id),
    creationId: data.get(#creationId, or: $value.creationId),
    name: data.get(#name, or: $value.name),
  );

  @override
  NeedFSCopyWith<$R2, NeedFS, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _NeedFSCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

