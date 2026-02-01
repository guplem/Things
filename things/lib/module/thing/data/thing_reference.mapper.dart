// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'thing_reference.dart';

class ThingRefMapper extends ClassMapperBase<ThingRef> {
  ThingRefMapper._();

  static ThingRefMapper? _instance;
  static ThingRefMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ThingRefMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ThingRef';

  static String _$thingId(ThingRef v) => v.thingId;
  static const Field<ThingRef, String> _f$thingId = Field('thingId', _$thingId);
  static String _$groupId(ThingRef v) => v.groupId;
  static const Field<ThingRef, String> _f$groupId = Field('groupId', _$groupId);

  @override
  final MappableFields<ThingRef> fields = const {
    #thingId: _f$thingId,
    #groupId: _f$groupId,
  };

  static ThingRef _instantiate(DecodingData data) {
    return ThingRef(
      thingId: data.dec(_f$thingId),
      groupId: data.dec(_f$groupId),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ThingRef fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ThingRef>(map);
  }

  static ThingRef fromJson(String json) {
    return ensureInitialized().decodeJson<ThingRef>(json);
  }
}

mixin ThingRefMappable {
  String toJson() {
    return ThingRefMapper.ensureInitialized().encodeJson<ThingRef>(
      this as ThingRef,
    );
  }

  Map<String, dynamic> toMap() {
    return ThingRefMapper.ensureInitialized().encodeMap<ThingRef>(
      this as ThingRef,
    );
  }

  ThingRefCopyWith<ThingRef, ThingRef, ThingRef> get copyWith =>
      _ThingRefCopyWithImpl<ThingRef, ThingRef>(
        this as ThingRef,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ThingRefMapper.ensureInitialized().stringifyValue(this as ThingRef);
  }

  @override
  bool operator ==(Object other) {
    return ThingRefMapper.ensureInitialized().equalsValue(
      this as ThingRef,
      other,
    );
  }

  @override
  int get hashCode {
    return ThingRefMapper.ensureInitialized().hashValue(this as ThingRef);
  }
}

extension ThingRefValueCopy<$R, $Out> on ObjectCopyWith<$R, ThingRef, $Out> {
  ThingRefCopyWith<$R, ThingRef, $Out> get $asThingRef =>
      $base.as((v, t, t2) => _ThingRefCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ThingRefCopyWith<$R, $In extends ThingRef, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? thingId, String? groupId});
  ThingRefCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ThingRefCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ThingRef, $Out>
    implements ThingRefCopyWith<$R, ThingRef, $Out> {
  _ThingRefCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ThingRef> $mapper =
      ThingRefMapper.ensureInitialized();
  @override
  $R call({String? thingId, String? groupId}) => $apply(
    FieldCopyWithData({
      if (thingId != null) #thingId: thingId,
      if (groupId != null) #groupId: groupId,
    }),
  );
  @override
  ThingRef $make(CopyWithData data) => ThingRef(
    thingId: data.get(#thingId, or: $value.thingId),
    groupId: data.get(#groupId, or: $value.groupId),
  );

  @override
  ThingRefCopyWith<$R2, ThingRef, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ThingRefCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

