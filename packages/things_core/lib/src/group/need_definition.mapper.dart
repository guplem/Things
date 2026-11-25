// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'need_definition.dart';

class NeedDefinitionMapper extends ClassMapperBase<NeedDefinition> {
  NeedDefinitionMapper._();

  static NeedDefinitionMapper? _instance;
  static NeedDefinitionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = NeedDefinitionMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'NeedDefinition';

  static String _$id(NeedDefinition v) => v.id;
  static const Field<NeedDefinition, String> _f$id = Field(
    'id',
    _$id,
    opt: true,
  );
  static String _$name(NeedDefinition v) => v.name;
  static const Field<NeedDefinition, String> _f$name = Field('name', _$name);

  @override
  final MappableFields<NeedDefinition> fields = const {
    #id: _f$id,
    #name: _f$name,
  };

  static NeedDefinition _instantiate(DecodingData data) {
    return NeedDefinition(id: data.dec(_f$id), name: data.dec(_f$name));
  }

  @override
  final Function instantiate = _instantiate;

  static NeedDefinition fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<NeedDefinition>(map);
  }

  static NeedDefinition fromJson(String json) {
    return ensureInitialized().decodeJson<NeedDefinition>(json);
  }
}

mixin NeedDefinitionMappable {
  String toJson() {
    return NeedDefinitionMapper.ensureInitialized().encodeJson<NeedDefinition>(
      this as NeedDefinition,
    );
  }

  Map<String, dynamic> toMap() {
    return NeedDefinitionMapper.ensureInitialized().encodeMap<NeedDefinition>(
      this as NeedDefinition,
    );
  }

  NeedDefinitionCopyWith<NeedDefinition, NeedDefinition, NeedDefinition>
  get copyWith => _NeedDefinitionCopyWithImpl<NeedDefinition, NeedDefinition>(
    this as NeedDefinition,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return NeedDefinitionMapper.ensureInitialized().stringifyValue(
      this as NeedDefinition,
    );
  }

  @override
  bool operator ==(Object other) {
    return NeedDefinitionMapper.ensureInitialized().equalsValue(
      this as NeedDefinition,
      other,
    );
  }

  @override
  int get hashCode {
    return NeedDefinitionMapper.ensureInitialized().hashValue(
      this as NeedDefinition,
    );
  }
}

extension NeedDefinitionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, NeedDefinition, $Out> {
  NeedDefinitionCopyWith<$R, NeedDefinition, $Out> get $asNeedDefinition =>
      $base.as((v, t, t2) => _NeedDefinitionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class NeedDefinitionCopyWith<$R, $In extends NeedDefinition, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? name});
  NeedDefinitionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _NeedDefinitionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, NeedDefinition, $Out>
    implements NeedDefinitionCopyWith<$R, NeedDefinition, $Out> {
  _NeedDefinitionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<NeedDefinition> $mapper =
      NeedDefinitionMapper.ensureInitialized();
  @override
  $R call({Object? id = $none, String? name}) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (name != null) #name: name,
    }),
  );
  @override
  NeedDefinition $make(CopyWithData data) => NeedDefinition(
    id: data.get(#id, or: $value.id),
    name: data.get(#name, or: $value.name),
  );

  @override
  NeedDefinitionCopyWith<$R2, NeedDefinition, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _NeedDefinitionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

