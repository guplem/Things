// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'firestore_document.dart';

class FirestoreDocumentMapper extends ClassMapperBase<FirestoreDocument> {
  FirestoreDocumentMapper._();

  static FirestoreDocumentMapper? _instance;
  static FirestoreDocumentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FirestoreDocumentMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'FirestoreDocument';

  static String? _$id(FirestoreDocument v) => v.id;
  static const Field<FirestoreDocument, String> _f$id = Field(
    'id',
    _$id,
    opt: true,
  );
  static String _$creationId(FirestoreDocument v) => v.creationId;
  static const Field<FirestoreDocument, String> _f$creationId = Field(
    'creationId',
    _$creationId,
    opt: true,
    def: "",
  );

  @override
  final MappableFields<FirestoreDocument> fields = const {
    #id: _f$id,
    #creationId: _f$creationId,
  };

  static FirestoreDocument _instantiate(DecodingData data) {
    return FirestoreDocument(
      id: data.dec(_f$id),
      creationId: data.dec(_f$creationId),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static FirestoreDocument fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<FirestoreDocument>(map);
  }

  static FirestoreDocument fromJson(String json) {
    return ensureInitialized().decodeJson<FirestoreDocument>(json);
  }
}

mixin FirestoreDocumentMappable {
  String toJson() {
    return FirestoreDocumentMapper.ensureInitialized()
        .encodeJson<FirestoreDocument>(this as FirestoreDocument);
  }

  Map<String, dynamic> toMap() {
    return FirestoreDocumentMapper.ensureInitialized()
        .encodeMap<FirestoreDocument>(this as FirestoreDocument);
  }

  FirestoreDocumentCopyWith<
    FirestoreDocument,
    FirestoreDocument,
    FirestoreDocument
  >
  get copyWith =>
      _FirestoreDocumentCopyWithImpl<FirestoreDocument, FirestoreDocument>(
        this as FirestoreDocument,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return FirestoreDocumentMapper.ensureInitialized().stringifyValue(
      this as FirestoreDocument,
    );
  }

  @override
  bool operator ==(Object other) {
    return FirestoreDocumentMapper.ensureInitialized().equalsValue(
      this as FirestoreDocument,
      other,
    );
  }

  @override
  int get hashCode {
    return FirestoreDocumentMapper.ensureInitialized().hashValue(
      this as FirestoreDocument,
    );
  }
}

extension FirestoreDocumentValueCopy<$R, $Out>
    on ObjectCopyWith<$R, FirestoreDocument, $Out> {
  FirestoreDocumentCopyWith<$R, FirestoreDocument, $Out>
  get $asFirestoreDocument => $base.as(
    (v, t, t2) => _FirestoreDocumentCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class FirestoreDocumentCopyWith<
  $R,
  $In extends FirestoreDocument,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? creationId});
  FirestoreDocumentCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _FirestoreDocumentCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, FirestoreDocument, $Out>
    implements FirestoreDocumentCopyWith<$R, FirestoreDocument, $Out> {
  _FirestoreDocumentCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<FirestoreDocument> $mapper =
      FirestoreDocumentMapper.ensureInitialized();
  @override
  $R call({Object? id = $none, String? creationId}) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (creationId != null) #creationId: creationId,
    }),
  );
  @override
  FirestoreDocument $make(CopyWithData data) => FirestoreDocument(
    id: data.get(#id, or: $value.id),
    creationId: data.get(#creationId, or: $value.creationId),
  );

  @override
  FirestoreDocumentCopyWith<$R2, FirestoreDocument, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _FirestoreDocumentCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

