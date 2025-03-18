// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'search_filter.dart';

class FilterSectionMapper extends EnumMapper<FilterSection> {
  FilterSectionMapper._();

  static FilterSectionMapper? _instance;
  static FilterSectionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FilterSectionMapper._());
    }
    return _instance!;
  }

  static FilterSection fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  FilterSection decode(dynamic value) {
    switch (value) {
      case 0:
        return FilterSection.importance;
      case 1:
        return FilterSection.duration;
      case 2:
        return FilterSection.readiness;
      case 3:
        return FilterSection.completion;
      case 4:
        return FilterSection.archive;
      case 5:
        return FilterSection.total;
      case 6:
        return FilterSection.timeRequired;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(FilterSection self) {
    switch (self) {
      case FilterSection.importance:
        return 0;
      case FilterSection.duration:
        return 1;
      case FilterSection.readiness:
        return 2;
      case FilterSection.completion:
        return 3;
      case FilterSection.archive:
        return 4;
      case FilterSection.total:
        return 5;
      case FilterSection.timeRequired:
        return 6;
    }
  }
}

extension FilterSectionMapperExtension on FilterSection {
  dynamic toValue() {
    FilterSectionMapper.ensureInitialized();
    return MapperContainer.globals.toValue<FilterSection>(this);
  }
}

class SearchFilterMapper extends ClassMapperBase<SearchFilter> {
  SearchFilterMapper._();

  static SearchFilterMapper? _instance;
  static SearchFilterMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SearchFilterMapper._());
      FilterSectionMapper.ensureInitialized();
      ThingFSMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SearchFilter';

  static String? _$id(SearchFilter v) => v.id;
  static const Field<SearchFilter, String> _f$id = Field('id', _$id);
  static int _$sortIndex(SearchFilter v) => v.sortIndex;
  static const Field<SearchFilter, int> _f$sortIndex =
      Field('sortIndex', _$sortIndex);
  static int _$group(SearchFilter v) => v.group;
  static const Field<SearchFilter, int> _f$group =
      Field('group', _$group, opt: true, def: -1);
  static bool _$enabled(SearchFilter v) => v.enabled;
  static const Field<SearchFilter, bool> _f$enabled =
      Field('enabled', _$enabled, opt: true, def: true);
  static FilterSection _$filterSection(SearchFilter v) => v.filterSection;
  static const Field<SearchFilter, FilterSection> _f$filterSection =
      Field('filterSection', _$filterSection);
  static double? _$filterMax(SearchFilter v) => v.filterMax;
  static const Field<SearchFilter, double> _f$filterMax =
      Field('filterMax', _$filterMax, opt: true);
  static double? _$filterMin(SearchFilter v) => v.filterMin;
  static const Field<SearchFilter, double> _f$filterMin =
      Field('filterMin', _$filterMin, opt: true);
  static int? _$displayedNumber(SearchFilter v) => v.displayedNumber;
  static const Field<SearchFilter, int> _f$displayedNumber =
      Field('displayedNumber', _$displayedNumber, opt: true);
  static Set<ThingFS>? _$matchingThings(SearchFilter v) => v.matchingThings;
  static const Field<SearchFilter, Set<ThingFS>> _f$matchingThings =
      Field('matchingThings', _$matchingThings, opt: true);
  static bool _$invalidCachedMatches(SearchFilter v) => v.invalidCachedMatches;
  static const Field<SearchFilter, bool> _f$invalidCachedMatches = Field(
      'invalidCachedMatches', _$invalidCachedMatches,
      opt: true, def: true);
  static Function _$nameFunction(SearchFilter v) =>
      (v as dynamic).nameFunction as Function;
  static dynamic _arg$nameFunction(f) => f<String Function(dynamic)>();
  static const Field<SearchFilter, Function> _f$nameFunction =
      Field('nameFunction', _$nameFunction, arg: _arg$nameFunction);

  @override
  final MappableFields<SearchFilter> fields = const {
    #id: _f$id,
    #sortIndex: _f$sortIndex,
    #group: _f$group,
    #enabled: _f$enabled,
    #filterSection: _f$filterSection,
    #filterMax: _f$filterMax,
    #filterMin: _f$filterMin,
    #displayedNumber: _f$displayedNumber,
    #matchingThings: _f$matchingThings,
    #invalidCachedMatches: _f$invalidCachedMatches,
    #nameFunction: _f$nameFunction,
  };

  static SearchFilter _instantiate(DecodingData data) {
    return SearchFilter(
        id: data.dec(_f$id),
        sortIndex: data.dec(_f$sortIndex),
        group: data.dec(_f$group),
        enabled: data.dec(_f$enabled),
        filterSection: data.dec(_f$filterSection),
        filterMax: data.dec(_f$filterMax),
        filterMin: data.dec(_f$filterMin),
        displayedNumber: data.dec(_f$displayedNumber),
        matchingThings: data.dec(_f$matchingThings),
        invalidCachedMatches: data.dec(_f$invalidCachedMatches),
        nameFunction: data.dec(_f$nameFunction));
  }

  @override
  final Function instantiate = _instantiate;

  static SearchFilter fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SearchFilter>(map);
  }

  static SearchFilter fromJson(String json) {
    return ensureInitialized().decodeJson<SearchFilter>(json);
  }
}

mixin SearchFilterMappable {
  String toJson() {
    return SearchFilterMapper.ensureInitialized()
        .encodeJson<SearchFilter>(this as SearchFilter);
  }

  Map<String, dynamic> toMap() {
    return SearchFilterMapper.ensureInitialized()
        .encodeMap<SearchFilter>(this as SearchFilter);
  }

  SearchFilterCopyWith<SearchFilter, SearchFilter, SearchFilter> get copyWith =>
      _SearchFilterCopyWithImpl(this as SearchFilter, $identity, $identity);
  @override
  String toString() {
    return SearchFilterMapper.ensureInitialized()
        .stringifyValue(this as SearchFilter);
  }

  @override
  bool operator ==(Object other) {
    return SearchFilterMapper.ensureInitialized()
        .equalsValue(this as SearchFilter, other);
  }

  @override
  int get hashCode {
    return SearchFilterMapper.ensureInitialized()
        .hashValue(this as SearchFilter);
  }
}

extension SearchFilterValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SearchFilter, $Out> {
  SearchFilterCopyWith<$R, SearchFilter, $Out> get $asSearchFilter =>
      $base.as((v, t, t2) => _SearchFilterCopyWithImpl(v, t, t2));
}

abstract class SearchFilterCopyWith<$R, $In extends SearchFilter, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call(
      {String? id,
      int? sortIndex,
      int? group,
      bool? enabled,
      FilterSection? filterSection,
      double? filterMax,
      double? filterMin,
      int? displayedNumber,
      Set<ThingFS>? matchingThings,
      bool? invalidCachedMatches,
      String Function(dynamic)? nameFunction});
  SearchFilterCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _SearchFilterCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SearchFilter, $Out>
    implements SearchFilterCopyWith<$R, SearchFilter, $Out> {
  _SearchFilterCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SearchFilter> $mapper =
      SearchFilterMapper.ensureInitialized();
  @override
  $R call(
          {Object? id = $none,
          int? sortIndex,
          int? group,
          bool? enabled,
          FilterSection? filterSection,
          Object? filterMax = $none,
          Object? filterMin = $none,
          Object? displayedNumber = $none,
          Object? matchingThings = $none,
          bool? invalidCachedMatches,
          String Function(dynamic)? nameFunction}) =>
      $apply(FieldCopyWithData({
        if (id != $none) #id: id,
        if (sortIndex != null) #sortIndex: sortIndex,
        if (group != null) #group: group,
        if (enabled != null) #enabled: enabled,
        if (filterSection != null) #filterSection: filterSection,
        if (filterMax != $none) #filterMax: filterMax,
        if (filterMin != $none) #filterMin: filterMin,
        if (displayedNumber != $none) #displayedNumber: displayedNumber,
        if (matchingThings != $none) #matchingThings: matchingThings,
        if (invalidCachedMatches != null)
          #invalidCachedMatches: invalidCachedMatches,
        if (nameFunction != null) #nameFunction: nameFunction
      }));
  @override
  SearchFilter $make(CopyWithData data) => SearchFilter(
      id: data.get(#id, or: $value.id),
      sortIndex: data.get(#sortIndex, or: $value.sortIndex),
      group: data.get(#group, or: $value.group),
      enabled: data.get(#enabled, or: $value.enabled),
      filterSection: data.get(#filterSection, or: $value.filterSection),
      filterMax: data.get(#filterMax, or: $value.filterMax),
      filterMin: data.get(#filterMin, or: $value.filterMin),
      displayedNumber: data.get(#displayedNumber, or: $value.displayedNumber),
      matchingThings: data.get(#matchingThings, or: $value.matchingThings),
      invalidCachedMatches:
          data.get(#invalidCachedMatches, or: $value.invalidCachedMatches),
      nameFunction: data.get(#nameFunction, or: $value.nameFunction));

  @override
  SearchFilterCopyWith<$R2, SearchFilter, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _SearchFilterCopyWithImpl($value, $cast, t);
}
