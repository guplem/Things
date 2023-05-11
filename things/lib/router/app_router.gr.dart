// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i14;
import 'package:flutter/foundation.dart' as _i15;
import 'package:flutter/material.dart' as _i16;
import 'package:things/feature/auth/auth_screen.dart' as _i1;
import 'package:things/feature/auth/logout_screen.dart' as _i2;
import 'package:things/feature/dependency/model/dependency_fs.dart' as _i18;
import 'package:things/feature/error/page_not_found_screen.dart' as _i3;
import 'package:things/feature/error/unauthorized_screen.dart' as _i4;
import 'package:things/feature/group/group_screen.dart' as _i10;
import 'package:things/feature/group/model/group_fs.dart' as _i19;
import 'package:things/feature/hub/hub_screen.dart' as _i5;
import 'package:things/feature/rejection/rejection_screen.dart' as _i6;
import 'package:things/feature/settings/settings_screen.dart' as _i7;
import 'package:things/feature/thing/model/thing_fs.dart' as _i17;
import 'package:things/feature/thing/thing_screen.dart' as _i11;
import 'package:things/feature/thing/things_of_group_screen.dart' as _i13;
import 'package:things/feature/trash/trash_screen.dart' as _i8;
import 'package:things/sandbox/sandbox_screen.dart' as _i12;
import 'package:things/theme/m3_demo/main.dart' as _i9;

abstract class $AppRouter extends _i14.RootStackRouter {
  $AppRouter({super.navigatorKey});

  @override
  final Map<String, _i14.PageFactory> pagesMap = {
    AuthRoute.name: (routeData) {
      final args =
          routeData.argsAs<AuthRouteArgs>(orElse: () => const AuthRouteArgs());
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i1.AuthScreen(
          key: args.key,
          onResult: args.onResult,
        ),
      );
    },
    LogoutRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i2.LogoutScreen(),
      );
    },
    PageNotFoundRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i3.PageNotFoundScreen(),
      );
    },
    UnauthorizedRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i4.UnauthorizedScreen(),
      );
    },
    HubRoute.name: (routeData) {
      final args =
          routeData.argsAs<HubRouteArgs>(orElse: () => const HubRouteArgs());
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i5.HubScreen(key: args.key),
      );
    },
    RejectionRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<RejectionRouteArgs>(
          orElse: () => RejectionRouteArgs(
                thingId: pathParams.getString('thingId'),
                groupId: pathParams.getString('groupId'),
              ));
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i6.RejectionScreen(
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
          requiredDependencies: args.requiredDependencies,
          key: args.key,
        ),
      );
    },
    SettingsRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i7.SettingsScreen(),
      );
    },
    TrashRoute.name: (routeData) {
      final args = routeData.argsAs<TrashRouteArgs>(
          orElse: () => const TrashRouteArgs());
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i8.TrashScreen(
          key: args.key,
          selectedGroupId: args.selectedGroupId,
        ),
      );
    },
    Material3DemoRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i9.Material3DemoScreen(),
      );
    },
    GroupRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<GroupRouteArgs>(
          orElse: () =>
              GroupRouteArgs(groupId: pathParams.getString('groupId')));
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i10.GroupScreen(
          groupId: args.groupId,
          group: args.group,
          key: args.key,
        ),
      );
    },
    ThingRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<ThingRouteArgs>(
          orElse: () => ThingRouteArgs(
                thingId: pathParams.getString('thingId'),
                groupId: pathParams.getString('groupId'),
              ));
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i11.ThingScreen(
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
          dependenciesBidirectional: args.dependenciesBidirectional,
          key: args.key,
        ),
      );
    },
    SandboxRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i12.SandboxScreen(),
      );
    },
    ThingsOfGroupRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<ThingsOfGroupRouteArgs>(
          orElse: () =>
              ThingsOfGroupRouteArgs(groupId: pathParams.getString('groupId')));
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i13.ThingsOfGroupScreen(
          key: args.key,
          groupId: args.groupId,
          group: args.group,
        ),
      );
    },
  };
}

/// generated route for
/// [_i1.AuthScreen]
class AuthRoute extends _i14.PageRouteInfo<AuthRouteArgs> {
  AuthRoute({
    _i15.Key? key,
    void Function(bool)? onResult,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          AuthRoute.name,
          args: AuthRouteArgs(
            key: key,
            onResult: onResult,
          ),
          initialChildren: children,
        );

  static const String name = 'AuthRoute';

  static const _i14.PageInfo<AuthRouteArgs> page =
      _i14.PageInfo<AuthRouteArgs>(name);
}

class AuthRouteArgs {
  const AuthRouteArgs({
    this.key,
    this.onResult,
  });

  final _i15.Key? key;

  final void Function(bool)? onResult;

  @override
  String toString() {
    return 'AuthRouteArgs{key: $key, onResult: $onResult}';
  }
}

/// generated route for
/// [_i2.LogoutScreen]
class LogoutRoute extends _i14.PageRouteInfo<void> {
  const LogoutRoute({List<_i14.PageRouteInfo>? children})
      : super(
          LogoutRoute.name,
          initialChildren: children,
        );

  static const String name = 'LogoutRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i3.PageNotFoundScreen]
class PageNotFoundRoute extends _i14.PageRouteInfo<void> {
  const PageNotFoundRoute({List<_i14.PageRouteInfo>? children})
      : super(
          PageNotFoundRoute.name,
          initialChildren: children,
        );

  static const String name = 'PageNotFoundRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i4.UnauthorizedScreen]
class UnauthorizedRoute extends _i14.PageRouteInfo<void> {
  const UnauthorizedRoute({List<_i14.PageRouteInfo>? children})
      : super(
          UnauthorizedRoute.name,
          initialChildren: children,
        );

  static const String name = 'UnauthorizedRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i5.HubScreen]
class HubRoute extends _i14.PageRouteInfo<HubRouteArgs> {
  HubRoute({
    _i16.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          HubRoute.name,
          args: HubRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'HubRoute';

  static const _i14.PageInfo<HubRouteArgs> page =
      _i14.PageInfo<HubRouteArgs>(name);
}

class HubRouteArgs {
  const HubRouteArgs({this.key});

  final _i16.Key? key;

  @override
  String toString() {
    return 'HubRouteArgs{key: $key}';
  }
}

/// generated route for
/// [_i6.RejectionScreen]
class RejectionRoute extends _i14.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    required String thingId,
    required String groupId,
    _i17.ThingFS? thing,
    Set<_i18.DependencyFS>? requiredDependencies,
    _i16.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          RejectionRoute.name,
          args: RejectionRouteArgs(
            thingId: thingId,
            groupId: groupId,
            thing: thing,
            requiredDependencies: requiredDependencies,
            key: key,
          ),
          rawPathParams: {
            'thingId': thingId,
            'groupId': groupId,
          },
          initialChildren: children,
        );

  static const String name = 'RejectionRoute';

  static const _i14.PageInfo<RejectionRouteArgs> page =
      _i14.PageInfo<RejectionRouteArgs>(name);
}

class RejectionRouteArgs {
  const RejectionRouteArgs({
    required this.thingId,
    required this.groupId,
    this.thing,
    this.requiredDependencies,
    this.key,
  });

  final String thingId;

  final String groupId;

  final _i17.ThingFS? thing;

  final Set<_i18.DependencyFS>? requiredDependencies;

  final _i16.Key? key;

  @override
  String toString() {
    return 'RejectionRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, requiredDependencies: $requiredDependencies, key: $key}';
  }
}

/// generated route for
/// [_i7.SettingsScreen]
class SettingsRoute extends _i14.PageRouteInfo<void> {
  const SettingsRoute({List<_i14.PageRouteInfo>? children})
      : super(
          SettingsRoute.name,
          initialChildren: children,
        );

  static const String name = 'SettingsRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i8.TrashScreen]
class TrashRoute extends _i14.PageRouteInfo<TrashRouteArgs> {
  TrashRoute({
    _i16.Key? key,
    String? selectedGroupId,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          TrashRoute.name,
          args: TrashRouteArgs(
            key: key,
            selectedGroupId: selectedGroupId,
          ),
          initialChildren: children,
        );

  static const String name = 'TrashRoute';

  static const _i14.PageInfo<TrashRouteArgs> page =
      _i14.PageInfo<TrashRouteArgs>(name);
}

class TrashRouteArgs {
  const TrashRouteArgs({
    this.key,
    this.selectedGroupId,
  });

  final _i16.Key? key;

  final String? selectedGroupId;

  @override
  String toString() {
    return 'TrashRouteArgs{key: $key, selectedGroupId: $selectedGroupId}';
  }
}

/// generated route for
/// [_i9.Material3DemoScreen]
class Material3DemoRoute extends _i14.PageRouteInfo<void> {
  const Material3DemoRoute({List<_i14.PageRouteInfo>? children})
      : super(
          Material3DemoRoute.name,
          initialChildren: children,
        );

  static const String name = 'Material3DemoRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i10.GroupScreen]
class GroupRoute extends _i14.PageRouteInfo<GroupRouteArgs> {
  GroupRoute({
    required String groupId,
    _i19.GroupFS? group,
    _i16.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          GroupRoute.name,
          args: GroupRouteArgs(
            groupId: groupId,
            group: group,
            key: key,
          ),
          rawPathParams: {'groupId': groupId},
          initialChildren: children,
        );

  static const String name = 'GroupRoute';

  static const _i14.PageInfo<GroupRouteArgs> page =
      _i14.PageInfo<GroupRouteArgs>(name);
}

class GroupRouteArgs {
  const GroupRouteArgs({
    required this.groupId,
    this.group,
    this.key,
  });

  final String groupId;

  final _i19.GroupFS? group;

  final _i16.Key? key;

  @override
  String toString() {
    return 'GroupRouteArgs{groupId: $groupId, group: $group, key: $key}';
  }
}

/// generated route for
/// [_i11.ThingScreen]
class ThingRoute extends _i14.PageRouteInfo<ThingRouteArgs> {
  ThingRoute({
    required String thingId,
    required String groupId,
    _i17.ThingFS? thing,
    Set<_i18.DependencyFS>? dependenciesBidirectional,
    _i16.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          ThingRoute.name,
          args: ThingRouteArgs(
            thingId: thingId,
            groupId: groupId,
            thing: thing,
            dependenciesBidirectional: dependenciesBidirectional,
            key: key,
          ),
          rawPathParams: {
            'thingId': thingId,
            'groupId': groupId,
          },
          initialChildren: children,
        );

  static const String name = 'ThingRoute';

  static const _i14.PageInfo<ThingRouteArgs> page =
      _i14.PageInfo<ThingRouteArgs>(name);
}

class ThingRouteArgs {
  const ThingRouteArgs({
    required this.thingId,
    required this.groupId,
    this.thing,
    this.dependenciesBidirectional,
    this.key,
  });

  final String thingId;

  final String groupId;

  final _i17.ThingFS? thing;

  final Set<_i18.DependencyFS>? dependenciesBidirectional;

  final _i16.Key? key;

  @override
  String toString() {
    return 'ThingRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, dependenciesBidirectional: $dependenciesBidirectional, key: $key}';
  }
}

/// generated route for
/// [_i12.SandboxScreen]
class SandboxRoute extends _i14.PageRouteInfo<void> {
  const SandboxRoute({List<_i14.PageRouteInfo>? children})
      : super(
          SandboxRoute.name,
          initialChildren: children,
        );

  static const String name = 'SandboxRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i13.ThingsOfGroupScreen]
class ThingsOfGroupRoute extends _i14.PageRouteInfo<ThingsOfGroupRouteArgs> {
  ThingsOfGroupRoute({
    _i16.Key? key,
    required String groupId,
    _i19.GroupFS? group,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          ThingsOfGroupRoute.name,
          args: ThingsOfGroupRouteArgs(
            key: key,
            groupId: groupId,
            group: group,
          ),
          rawPathParams: {'groupId': groupId},
          initialChildren: children,
        );

  static const String name = 'ThingsOfGroupRoute';

  static const _i14.PageInfo<ThingsOfGroupRouteArgs> page =
      _i14.PageInfo<ThingsOfGroupRouteArgs>(name);
}

class ThingsOfGroupRouteArgs {
  const ThingsOfGroupRouteArgs({
    this.key,
    required this.groupId,
    this.group,
  });

  final _i16.Key? key;

  final String groupId;

  final _i19.GroupFS? group;

  @override
  String toString() {
    return 'ThingsOfGroupRouteArgs{key: $key, groupId: $groupId, group: $group}';
  }
}
