// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i18;
import 'package:flutter/foundation.dart' as _i19;
import 'package:flutter/material.dart' as _i20;
import 'package:things/feature/auth/auth_screen.dart' as _i1;
import 'package:things/feature/auth/logout_screen.dart' as _i5;
import 'package:things/feature/calendar/calendar_configuration_screen.dart'
    as _i2;
import 'package:things/feature/error/page_not_found_screen.dart' as _i8;
import 'package:things/feature/error/unauthorized_screen.dart' as _i17;
import 'package:things/feature/group/group_screen.dart' as _i3;
import 'package:things/feature/hub/hub_screen.dart' as _i4;
import 'package:things/feature/need/needs_screen.dart' as _i7;
import 'package:things/feature/rejection/rejection_screen.dart' as _i9;
import 'package:things/feature/search/search_screen.dart' as _i11;
import 'package:things/feature/settings/settings_screen.dart' as _i12;
import 'package:things/feature/thing/thing_screen.dart' as _i13;
import 'package:things/feature/thing/things_of_group_screen.dart' as _i14;
import 'package:things/feature/thing/things_screen.dart' as _i15;
import 'package:things/feature/trash/trash_screen.dart' as _i16;
import 'package:things/sandbox/sandbox_screen.dart' as _i10;
import 'package:things/theme/m3_demo/main.dart' as _i6;

/// generated route for
/// [_i1.AuthScreen]
class AuthRoute extends _i18.PageRouteInfo<AuthRouteArgs> {
  AuthRoute({
    _i19.Key? key,
    void Function(bool)? onResult,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         AuthRoute.name,
         args: AuthRouteArgs(key: key, onResult: onResult),
         initialChildren: children,
       );

  static const String name = 'AuthRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AuthRouteArgs>(
        orElse: () => const AuthRouteArgs(),
      );
      return _i1.AuthScreen(key: args.key, onResult: args.onResult);
    },
  );
}

class AuthRouteArgs {
  const AuthRouteArgs({this.key, this.onResult});

  final _i19.Key? key;

  final void Function(bool)? onResult;

  @override
  String toString() {
    return 'AuthRouteArgs{key: $key, onResult: $onResult}';
  }
}

/// generated route for
/// [_i2.CalendarConfigurationScreen]
class CalendarConfigurationRoute extends _i18.PageRouteInfo<void> {
  const CalendarConfigurationRoute({List<_i18.PageRouteInfo>? children})
    : super(CalendarConfigurationRoute.name, initialChildren: children);

  static const String name = 'CalendarConfigurationRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i2.CalendarConfigurationScreen();
    },
  );
}

/// generated route for
/// [_i3.GroupScreen]
class GroupRoute extends _i18.PageRouteInfo<GroupRouteArgs> {
  GroupRoute({
    required String groupId,
    _i20.Key? key,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         GroupRoute.name,
         args: GroupRouteArgs(groupId: groupId, key: key),
         rawPathParams: {'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'GroupRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<GroupRouteArgs>(
        orElse: () => GroupRouteArgs(groupId: pathParams.getString('groupId')),
      );
      return _i3.GroupScreen(groupId: args.groupId, key: args.key);
    },
  );
}

class GroupRouteArgs {
  const GroupRouteArgs({required this.groupId, this.key});

  final String groupId;

  final _i20.Key? key;

  @override
  String toString() {
    return 'GroupRouteArgs{groupId: $groupId, key: $key}';
  }
}

/// generated route for
/// [_i4.HubScreen]
class HubRoute extends _i18.PageRouteInfo<void> {
  const HubRoute({List<_i18.PageRouteInfo>? children})
    : super(HubRoute.name, initialChildren: children);

  static const String name = 'HubRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i4.HubScreen();
    },
  );
}

/// generated route for
/// [_i5.LogoutScreen]
class LogoutRoute extends _i18.PageRouteInfo<void> {
  const LogoutRoute({List<_i18.PageRouteInfo>? children})
    : super(LogoutRoute.name, initialChildren: children);

  static const String name = 'LogoutRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i5.LogoutScreen();
    },
  );
}

/// generated route for
/// [_i6.Material3DemoScreen]
class Material3DemoRoute extends _i18.PageRouteInfo<void> {
  const Material3DemoRoute({List<_i18.PageRouteInfo>? children})
    : super(Material3DemoRoute.name, initialChildren: children);

  static const String name = 'Material3DemoRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i6.Material3DemoScreen();
    },
  );
}

/// generated route for
/// [_i7.NeedsScreen]
class NeedsRoute extends _i18.PageRouteInfo<void> {
  const NeedsRoute({List<_i18.PageRouteInfo>? children})
    : super(NeedsRoute.name, initialChildren: children);

  static const String name = 'NeedsRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i7.NeedsScreen();
    },
  );
}

/// generated route for
/// [_i8.PageNotFoundScreen]
class PageNotFoundRoute extends _i18.PageRouteInfo<void> {
  const PageNotFoundRoute({List<_i18.PageRouteInfo>? children})
    : super(PageNotFoundRoute.name, initialChildren: children);

  static const String name = 'PageNotFoundRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i8.PageNotFoundScreen();
    },
  );
}

/// generated route for
/// [_i9.RejectionScreen]
class RejectionRoute extends _i18.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    required String thingId,
    required String groupId,
    _i20.Key? key,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         RejectionRoute.name,
         args: RejectionRouteArgs(thingId: thingId, groupId: groupId, key: key),
         rawPathParams: {'thingId': thingId, 'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'RejectionRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<RejectionRouteArgs>(
        orElse:
            () => RejectionRouteArgs(
              thingId: pathParams.getString('thingId'),
              groupId: pathParams.getString('groupId'),
            ),
      );
      return _i9.RejectionScreen(
        thingId: args.thingId,
        groupId: args.groupId,
        key: args.key,
      );
    },
  );
}

class RejectionRouteArgs {
  const RejectionRouteArgs({
    required this.thingId,
    required this.groupId,
    this.key,
  });

  final String thingId;

  final String groupId;

  final _i20.Key? key;

  @override
  String toString() {
    return 'RejectionRouteArgs{thingId: $thingId, groupId: $groupId, key: $key}';
  }
}

/// generated route for
/// [_i10.SandboxScreen]
class SandboxRoute extends _i18.PageRouteInfo<void> {
  const SandboxRoute({List<_i18.PageRouteInfo>? children})
    : super(SandboxRoute.name, initialChildren: children);

  static const String name = 'SandboxRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i10.SandboxScreen();
    },
  );
}

/// generated route for
/// [_i11.SearchScreen]
class SearchRoute extends _i18.PageRouteInfo<SearchRouteArgs> {
  SearchRoute({
    _i20.Key? key,
    List<String>? preselectedFilters,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         SearchRoute.name,
         args: SearchRouteArgs(
           key: key,
           preselectedFilters: preselectedFilters,
         ),
         initialChildren: children,
       );

  static const String name = 'SearchRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SearchRouteArgs>(
        orElse: () => const SearchRouteArgs(),
      );
      return _i11.SearchScreen(
        key: args.key,
        preselectedFilters: args.preselectedFilters,
      );
    },
  );
}

class SearchRouteArgs {
  const SearchRouteArgs({this.key, this.preselectedFilters});

  final _i20.Key? key;

  final List<String>? preselectedFilters;

  @override
  String toString() {
    return 'SearchRouteArgs{key: $key, preselectedFilters: $preselectedFilters}';
  }
}

/// generated route for
/// [_i12.SettingsScreen]
class SettingsRoute extends _i18.PageRouteInfo<void> {
  const SettingsRoute({List<_i18.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i12.SettingsScreen();
    },
  );
}

/// generated route for
/// [_i13.ThingScreen]
class ThingRoute extends _i18.PageRouteInfo<ThingRouteArgs> {
  ThingRoute({
    required String thingId,
    required String groupId,
    _i19.Key? key,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         ThingRoute.name,
         args: ThingRouteArgs(thingId: thingId, groupId: groupId, key: key),
         rawPathParams: {'thingId': thingId, 'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'ThingRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ThingRouteArgs>(
        orElse:
            () => ThingRouteArgs(
              thingId: pathParams.getString('thingId'),
              groupId: pathParams.getString('groupId'),
            ),
      );
      return _i13.ThingScreen(
        thingId: args.thingId,
        groupId: args.groupId,
        key: args.key,
      );
    },
  );
}

class ThingRouteArgs {
  const ThingRouteArgs({
    required this.thingId,
    required this.groupId,
    this.key,
  });

  final String thingId;

  final String groupId;

  final _i19.Key? key;

  @override
  String toString() {
    return 'ThingRouteArgs{thingId: $thingId, groupId: $groupId, key: $key}';
  }
}

/// generated route for
/// [_i14.ThingsOfGroupScreen]
class ThingsOfGroupRoute extends _i18.PageRouteInfo<ThingsOfGroupRouteArgs> {
  ThingsOfGroupRoute({
    _i20.Key? key,
    required String groupId,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         ThingsOfGroupRoute.name,
         args: ThingsOfGroupRouteArgs(key: key, groupId: groupId),
         rawPathParams: {'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'ThingsOfGroupRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ThingsOfGroupRouteArgs>(
        orElse:
            () => ThingsOfGroupRouteArgs(
              groupId: pathParams.getString('groupId'),
            ),
      );
      return _i14.ThingsOfGroupScreen(key: args.key, groupId: args.groupId);
    },
  );
}

class ThingsOfGroupRouteArgs {
  const ThingsOfGroupRouteArgs({this.key, required this.groupId});

  final _i20.Key? key;

  final String groupId;

  @override
  String toString() {
    return 'ThingsOfGroupRouteArgs{key: $key, groupId: $groupId}';
  }
}

/// generated route for
/// [_i15.ThingsScreen]
class ThingsRoute extends _i18.PageRouteInfo<ThingsRouteArgs> {
  ThingsRoute({
    _i20.Key? key,
    Duration? durationMin,
    Duration? durationMax,
    double? importanceMin,
    double? importanceMax,
    bool includeIfCompletedForNow = true,
    bool includeIfCanNotBeDoneRightNow = true,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         ThingsRoute.name,
         args: ThingsRouteArgs(
           key: key,
           durationMin: durationMin,
           durationMax: durationMax,
           importanceMin: importanceMin,
           importanceMax: importanceMax,
           includeIfCompletedForNow: includeIfCompletedForNow,
           includeIfCanNotBeDoneRightNow: includeIfCanNotBeDoneRightNow,
         ),
         initialChildren: children,
       );

  static const String name = 'ThingsRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ThingsRouteArgs>(
        orElse: () => const ThingsRouteArgs(),
      );
      return _i15.ThingsScreen(
        key: args.key,
        durationMin: args.durationMin,
        durationMax: args.durationMax,
        importanceMin: args.importanceMin,
        importanceMax: args.importanceMax,
        includeIfCompletedForNow: args.includeIfCompletedForNow,
        includeIfCanNotBeDoneRightNow: args.includeIfCanNotBeDoneRightNow,
      );
    },
  );
}

class ThingsRouteArgs {
  const ThingsRouteArgs({
    this.key,
    this.durationMin,
    this.durationMax,
    this.importanceMin,
    this.importanceMax,
    this.includeIfCompletedForNow = true,
    this.includeIfCanNotBeDoneRightNow = true,
  });

  final _i20.Key? key;

  final Duration? durationMin;

  final Duration? durationMax;

  final double? importanceMin;

  final double? importanceMax;

  final bool includeIfCompletedForNow;

  final bool includeIfCanNotBeDoneRightNow;

  @override
  String toString() {
    return 'ThingsRouteArgs{key: $key, durationMin: $durationMin, durationMax: $durationMax, importanceMin: $importanceMin, importanceMax: $importanceMax, includeIfCompletedForNow: $includeIfCompletedForNow, includeIfCanNotBeDoneRightNow: $includeIfCanNotBeDoneRightNow}';
  }
}

/// generated route for
/// [_i16.TrashScreen]
class TrashRoute extends _i18.PageRouteInfo<TrashRouteArgs> {
  TrashRoute({
    _i19.Key? key,
    String? selectedGroupId,
    List<_i18.PageRouteInfo>? children,
  }) : super(
         TrashRoute.name,
         args: TrashRouteArgs(key: key, selectedGroupId: selectedGroupId),
         initialChildren: children,
       );

  static const String name = 'TrashRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TrashRouteArgs>(
        orElse: () => const TrashRouteArgs(),
      );
      return _i16.TrashScreen(
        key: args.key,
        selectedGroupId: args.selectedGroupId,
      );
    },
  );
}

class TrashRouteArgs {
  const TrashRouteArgs({this.key, this.selectedGroupId});

  final _i19.Key? key;

  final String? selectedGroupId;

  @override
  String toString() {
    return 'TrashRouteArgs{key: $key, selectedGroupId: $selectedGroupId}';
  }
}

/// generated route for
/// [_i17.UnauthorizedScreen]
class UnauthorizedRoute extends _i18.PageRouteInfo<void> {
  const UnauthorizedRoute({List<_i18.PageRouteInfo>? children})
    : super(UnauthorizedRoute.name, initialChildren: children);

  static const String name = 'UnauthorizedRoute';

  static _i18.PageInfo page = _i18.PageInfo(
    name,
    builder: (data) {
      return const _i17.UnauthorizedScreen();
    },
  );
}
