// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'group_fs.dart';

class GroupFSMapper extends SubClassMapperBase<GroupFS> {
  GroupFSMapper._();

  static GroupFSMapper? _instance;
  static GroupFSMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GroupFSMapper._());
      FirestoreDocumentMapper.ensureInitialized().addSubMapper(_instance!);
      NeedDefinitionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GroupFS';

  static String? _$id(GroupFS v) => v.id;
  static const Field<GroupFS, String> _f$id = Field('id', _$id, opt: true);
  static String _$creationId(GroupFS v) => v.creationId;
  static const Field<GroupFS, String> _f$creationId = Field(
    'creationId',
    _$creationId,
    opt: true,
    def: "",
  );
  static String? _$name(GroupFS v) => v.name;
  static const Field<GroupFS, String> _f$name = Field(
    'name',
    _$name,
    opt: true,
  );
  static String? _$description(GroupFS v) => v.description;
  static const Field<GroupFS, String> _f$description = Field(
    'description',
    _$description,
    opt: true,
  );
  static Set<String> _$members(GroupFS v) => v.members;
  static const Field<GroupFS, Set<String>> _f$members = Field(
    'members',
    _$members,
    opt: true,
    def: const {},
  );
  static Set<NeedDefinition> _$needs(GroupFS v) => v.needs;
  static const Field<GroupFS, Set<NeedDefinition>> _f$needs = Field(
    'needs',
    _$needs,
    opt: true,
    def: const {},
  );

  @override
  final MappableFields<GroupFS> fields = const {
    #id: _f$id,
    #creationId: _f$creationId,
    #name: _f$name,
    #description: _f$description,
    #members: _f$members,
    #needs: _f$needs,
  };

  @override
  final String discriminatorKey = 'documentType';
  @override
  final dynamic discriminatorValue = "Group";
  @override
  late final ClassMapperBase superMapper =
      FirestoreDocumentMapper.ensureInitialized();

  static GroupFS _instantiate(DecodingData data) {
    return GroupFS(
      id: data.dec(_f$id),
      creationId: data.dec(_f$creationId),
      name: data.dec(_f$name),
      description: data.dec(_f$description),
      members: data.dec(_f$members),
      needs: data.dec(_f$needs),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GroupFS fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GroupFS>(map);
  }

  static GroupFS fromJson(String json) {
    return ensureInitialized().decodeJson<GroupFS>(json);
  }
}

mixin GroupFSMappable {
  String toJson() {
    return GroupFSMapper.ensureInitialized().encodeJson<GroupFS>(
      this as GroupFS,
    );
  }

  Map<String, dynamic> toMap() {
    return GroupFSMapper.ensureInitialized().encodeMap<GroupFS>(
      this as GroupFS,
    );
  }

  GroupFSCopyWith<GroupFS, GroupFS, GroupFS> get copyWith =>
      _GroupFSCopyWithImpl<GroupFS, GroupFS>(
        this as GroupFS,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GroupFSMapper.ensureInitialized().stringifyValue(this as GroupFS);
  }

  @override
  bool operator ==(Object other) {
    return GroupFSMapper.ensureInitialized().equalsValue(
      this as GroupFS,
      other,
    );
  }

  @override
  int get hashCode {
    return GroupFSMapper.ensureInitialized().hashValue(this as GroupFS);
  }
}

extension GroupFSValueCopy<$R, $Out> on ObjectCopyWith<$R, GroupFS, $Out> {
  GroupFSCopyWith<$R, GroupFS, $Out> get $asGroupFS =>
      $base.as((v, t, t2) => _GroupFSCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GroupFSCopyWith<$R, $In extends GroupFS, $Out>
    implements FirestoreDocumentCopyWith<$R, $In, $Out> {
  @override
  $R call({
    String? id,
    String? creationId,
    String? name,
    String? description,
    Set<String>? members,
    Set<NeedDefinition>? needs,
  });
  GroupFSCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GroupFSCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GroupFS, $Out>
    implements GroupFSCopyWith<$R, GroupFS, $Out> {
  _GroupFSCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GroupFS> $mapper =
      GroupFSMapper.ensureInitialized();
  @override
  $R call({
    Object? id = $none,
    String? creationId,
    Object? name = $none,
    Object? description = $none,
    Set<String>? members,
    Set<NeedDefinition>? needs,
  }) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (creationId != null) #creationId: creationId,
      if (name != $none) #name: name,
      if (description != $none) #description: description,
      if (members != null) #members: members,
      if (needs != null) #needs: needs,
    }),
  );
  @override
  GroupFS $make(CopyWithData data) => GroupFS(
    id: data.get(#id, or: $value.id),
    creationId: data.get(#creationId, or: $value.creationId),
    name: data.get(#name, or: $value.name),
    description: data.get(#description, or: $value.description),
    members: data.get(#members, or: $value.members),
    needs: data.get(#needs, or: $value.needs),
  );

  @override
  GroupFSCopyWith<$R2, GroupFS, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _GroupFSCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

