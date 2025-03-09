// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'search_section.dart';

class SectionTypeMapper extends EnumMapper<SectionType> {
  SectionTypeMapper._();

  static SectionTypeMapper? _instance;
  static SectionTypeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SectionTypeMapper._());
    }
    return _instance!;
  }

  static SectionType fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  SectionType decode(dynamic value) {
    switch (value) {
      case 0:
        return SectionType.filter;
      case 1:
        return SectionType.stat;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(SectionType self) {
    switch (self) {
      case SectionType.filter:
        return 0;
      case SectionType.stat:
        return 1;
    }
  }
}

extension SectionTypeMapperExtension on SectionType {
  dynamic toValue() {
    SectionTypeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<SectionType>(this);
  }
}

class SectionOfMapper extends EnumMapper<SectionOf> {
  SectionOfMapper._();

  static SectionOfMapper? _instance;
  static SectionOfMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SectionOfMapper._());
    }
    return _instance!;
  }

  static SectionOf fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  SectionOf decode(dynamic value) {
    switch (value) {
      case 0:
        return SectionOf.importance;
      case 1:
        return SectionOf.duration;
      case 2:
        return SectionOf.group;
      case 3:
        return SectionOf.readiness;
      case 4:
        return SectionOf.completion;
      case 5:
        return SectionOf.archive;
      case 6:
        return SectionOf.total;
      case 7:
        return SectionOf.timeRequired;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(SectionOf self) {
    switch (self) {
      case SectionOf.importance:
        return 0;
      case SectionOf.duration:
        return 1;
      case SectionOf.group:
        return 2;
      case SectionOf.readiness:
        return 3;
      case SectionOf.completion:
        return 4;
      case SectionOf.archive:
        return 5;
      case SectionOf.total:
        return 6;
      case SectionOf.timeRequired:
        return 7;
    }
  }
}

extension SectionOfMapperExtension on SectionOf {
  dynamic toValue() {
    SectionOfMapper.ensureInitialized();
    return MapperContainer.globals.toValue<SectionOf>(this);
  }
}

class SearchSectionMapper extends ClassMapperBase<SearchSection> {
  SearchSectionMapper._();

  static SearchSectionMapper? _instance;
  static SearchSectionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SearchSectionMapper._());
      SectionTypeMapper.ensureInitialized();
      SectionOfMapper.ensureInitialized();
      ThingFSMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SearchSection';

  static String? _$id(SearchSection v) => v.id;
  static const Field<SearchSection, String> _f$id =
      Field('id', _$id, opt: true);
  static int _$sortIndex(SearchSection v) => v.sortIndex;
  static const Field<SearchSection, int> _f$sortIndex =
      Field('sortIndex', _$sortIndex);
  static int _$group(SearchSection v) => v.group;
  static const Field<SearchSection, int> _f$group =
      Field('group', _$group, opt: true, def: -1);
  static bool _$enabled(SearchSection v) => v.enabled;
  static const Field<SearchSection, bool> _f$enabled =
      Field('enabled', _$enabled, opt: true, def: true);
  static SectionType _$type(SearchSection v) => v.type;
  static const Field<SearchSection, SectionType> _f$type =
      Field('type', _$type);
  static SectionOf _$sectionOf(SearchSection v) => v.sectionOf;
  static const Field<SearchSection, SectionOf> _f$sectionOf =
      Field('sectionOf', _$sectionOf);
  static String? _$sectionOfId(SearchSection v) => v.sectionOfId;
  static const Field<SearchSection, String> _f$sectionOfId =
      Field('sectionOfId', _$sectionOfId, opt: true);
  static double? _$sectionOfMax(SearchSection v) => v.sectionOfMax;
  static const Field<SearchSection, double> _f$sectionOfMax =
      Field('sectionOfMax', _$sectionOfMax, opt: true);
  static double? _$sectionOfMin(SearchSection v) => v.sectionOfMin;
  static const Field<SearchSection, double> _f$sectionOfMin =
      Field('sectionOfMin', _$sectionOfMin, opt: true);
  static int? _$displayedNumber(SearchSection v) => v.displayedNumber;
  static const Field<SearchSection, int> _f$displayedNumber =
      Field('displayedNumber', _$displayedNumber, opt: true);
  static Set<ThingFS>? _$matchingThings(SearchSection v) => v.matchingThings;
  static const Field<SearchSection, Set<ThingFS>> _f$matchingThings =
      Field('matchingThings', _$matchingThings, opt: true);
  static bool _$invalidCachedMatches(SearchSection v) => v.invalidCachedMatches;
  static const Field<SearchSection, bool> _f$invalidCachedMatches = Field(
      'invalidCachedMatches', _$invalidCachedMatches,
      opt: true, def: true);
  static Function _$nameFunction(SearchSection v) =>
      (v as dynamic).nameFunction as Function;
  static dynamic _arg$nameFunction(f) => f<String Function(dynamic)>();
  static const Field<SearchSection, Function> _f$nameFunction =
      Field('nameFunction', _$nameFunction, arg: _arg$nameFunction);

  @override
  final MappableFields<SearchSection> fields = const {
    #id: _f$id,
    #sortIndex: _f$sortIndex,
    #group: _f$group,
    #enabled: _f$enabled,
    #type: _f$type,
    #sectionOf: _f$sectionOf,
    #sectionOfId: _f$sectionOfId,
    #sectionOfMax: _f$sectionOfMax,
    #sectionOfMin: _f$sectionOfMin,
    #displayedNumber: _f$displayedNumber,
    #matchingThings: _f$matchingThings,
    #invalidCachedMatches: _f$invalidCachedMatches,
    #nameFunction: _f$nameFunction,
  };

  static SearchSection _instantiate(DecodingData data) {
    return SearchSection(
        id: data.dec(_f$id),
        sortIndex: data.dec(_f$sortIndex),
        group: data.dec(_f$group),
        enabled: data.dec(_f$enabled),
        type: data.dec(_f$type),
        sectionOf: data.dec(_f$sectionOf),
        sectionOfId: data.dec(_f$sectionOfId),
        sectionOfMax: data.dec(_f$sectionOfMax),
        sectionOfMin: data.dec(_f$sectionOfMin),
        displayedNumber: data.dec(_f$displayedNumber),
        matchingThings: data.dec(_f$matchingThings),
        invalidCachedMatches: data.dec(_f$invalidCachedMatches),
        nameFunction: data.dec(_f$nameFunction));
  }

  @override
  final Function instantiate = _instantiate;

  static SearchSection fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SearchSection>(map);
  }

  static SearchSection fromJson(String json) {
    return ensureInitialized().decodeJson<SearchSection>(json);
  }
}

mixin SearchSectionMappable {
  String toJson() {
    return SearchSectionMapper.ensureInitialized()
        .encodeJson<SearchSection>(this as SearchSection);
  }

  Map<String, dynamic> toMap() {
    return SearchSectionMapper.ensureInitialized()
        .encodeMap<SearchSection>(this as SearchSection);
  }

  SearchSectionCopyWith<SearchSection, SearchSection, SearchSection>
      get copyWith => _SearchSectionCopyWithImpl(
          this as SearchSection, $identity, $identity);
  @override
  String toString() {
    return SearchSectionMapper.ensureInitialized()
        .stringifyValue(this as SearchSection);
  }

  @override
  bool operator ==(Object other) {
    return SearchSectionMapper.ensureInitialized()
        .equalsValue(this as SearchSection, other);
  }

  @override
  int get hashCode {
    return SearchSectionMapper.ensureInitialized()
        .hashValue(this as SearchSection);
  }
}

extension SearchSectionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SearchSection, $Out> {
  SearchSectionCopyWith<$R, SearchSection, $Out> get $asSearchSection =>
      $base.as((v, t, t2) => _SearchSectionCopyWithImpl(v, t, t2));
}

abstract class SearchSectionCopyWith<$R, $In extends SearchSection, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call(
      {String? id,
      int? sortIndex,
      int? group,
      bool? enabled,
      SectionType? type,
      SectionOf? sectionOf,
      String? sectionOfId,
      double? sectionOfMax,
      double? sectionOfMin,
      int? displayedNumber,
      Set<ThingFS>? matchingThings,
      bool? invalidCachedMatches,
      String Function(dynamic)? nameFunction});
  SearchSectionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _SearchSectionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SearchSection, $Out>
    implements SearchSectionCopyWith<$R, SearchSection, $Out> {
  _SearchSectionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SearchSection> $mapper =
      SearchSectionMapper.ensureInitialized();
  @override
  $R call(
          {Object? id = $none,
          int? sortIndex,
          int? group,
          bool? enabled,
          SectionType? type,
          SectionOf? sectionOf,
          Object? sectionOfId = $none,
          Object? sectionOfMax = $none,
          Object? sectionOfMin = $none,
          Object? displayedNumber = $none,
          Object? matchingThings = $none,
          bool? invalidCachedMatches,
          String Function(dynamic)? nameFunction}) =>
      $apply(FieldCopyWithData({
        if (id != $none) #id: id,
        if (sortIndex != null) #sortIndex: sortIndex,
        if (group != null) #group: group,
        if (enabled != null) #enabled: enabled,
        if (type != null) #type: type,
        if (sectionOf != null) #sectionOf: sectionOf,
        if (sectionOfId != $none) #sectionOfId: sectionOfId,
        if (sectionOfMax != $none) #sectionOfMax: sectionOfMax,
        if (sectionOfMin != $none) #sectionOfMin: sectionOfMin,
        if (displayedNumber != $none) #displayedNumber: displayedNumber,
        if (matchingThings != $none) #matchingThings: matchingThings,
        if (invalidCachedMatches != null)
          #invalidCachedMatches: invalidCachedMatches,
        if (nameFunction != null) #nameFunction: nameFunction
      }));
  @override
  SearchSection $make(CopyWithData data) => SearchSection(
      id: data.get(#id, or: $value.id),
      sortIndex: data.get(#sortIndex, or: $value.sortIndex),
      group: data.get(#group, or: $value.group),
      enabled: data.get(#enabled, or: $value.enabled),
      type: data.get(#type, or: $value.type),
      sectionOf: data.get(#sectionOf, or: $value.sectionOf),
      sectionOfId: data.get(#sectionOfId, or: $value.sectionOfId),
      sectionOfMax: data.get(#sectionOfMax, or: $value.sectionOfMax),
      sectionOfMin: data.get(#sectionOfMin, or: $value.sectionOfMin),
      displayedNumber: data.get(#displayedNumber, or: $value.displayedNumber),
      matchingThings: data.get(#matchingThings, or: $value.matchingThings),
      invalidCachedMatches:
          data.get(#invalidCachedMatches, or: $value.invalidCachedMatches),
      nameFunction: data.get(#nameFunction, or: $value.nameFunction));

  @override
  SearchSectionCopyWith<$R2, SearchSection, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _SearchSectionCopyWithImpl($value, $cast, t);
}
