// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i14;
import 'package:flutter/foundation.dart' as _i15;
import 'package:flutter/material.dart' as _i18;
import 'package:things/feature/auth/auth_screen.dart' as _i1;
import 'package:things/feature/auth/logout_screen.dart' as _i2;
import 'package:things/feature/dependency/model/dependency_fs.dart' as _i20;
import 'package:things/feature/error/page_not_found_screen.dart' as _i3;
import 'package:things/feature/error/unauthorized_screen.dart' as _i4;
import 'package:things/feature/group/group_details_screen.dart' as _i5;
import 'package:things/feature/group/group_selector_screen.dart' as _i6;
import 'package:things/feature/group/model/group_fs.dart' as _i17;
import 'package:things/feature/hub/hub_screen.dart' as _i7;
import 'package:things/feature/rejection/rejection_screen.dart' as _i8;
import 'package:things/feature/settings/settings_screen.dart' as _i9;
import 'package:things/feature/thing/model/thing_fs.dart' as _i19;
import 'package:things/feature/thing/thing_details_screen.dart' as _i10;
import 'package:things/feature/trash/trash_screen.dart' as _i11;
import 'package:things/feature/user/model/user_fs.dart' as _i16;
import 'package:things/sandbox_screen.dart' as _i12;
import 'package:things/theme/m3_demo/main.dart' as _i13;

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
    GroupDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<GroupDetailsRouteArgs>();
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i5.GroupDetailsScreen(
          user: args.user,
          groupId: args.groupId,
          groupOriginal: args.groupOriginal,
          key: args.key,
        ),
      );
    },
    GroupSelectorRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i6.GroupSelectorScreen(),
      );
    },
    HubRoute.name: (routeData) {
      final args =
          routeData.argsAs<HubRouteArgs>(orElse: () => const HubRouteArgs());
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i7.HubScreen(key: args.key),
      );
    },
    RejectionRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<RejectionRouteArgs>(
          orElse: () => RejectionRouteArgs(
                thingId: pathParams.optString('id'),
                groupId: pathParams.getString('groupId'),
              ));
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i8.RejectionScreen(
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
          key: args.key,
        ),
      );
    },
    SettingsRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i9.SettingsScreen(),
      );
    },
    ThingDetailsRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<ThingDetailsRouteArgs>(
          orElse: () => ThingDetailsRouteArgs(
                thingId: pathParams.getString('thingId'),
                groupId: pathParams.getString('groupId'),
              ));
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i10.ThingDetailsScreen(
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
          dependenciesBidirectional: args.dependenciesBidirectional,
          key: args.key,
        ),
      );
    },
    TrashRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i11.TrashScreen(),
      );
    },
    SandboxRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i12.SandboxScreen(),
      );
    },
    Material3DemoRoute.name: (routeData) {
      return _i14.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i13.Material3DemoScreen(),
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
/// [_i5.GroupDetailsScreen]
class GroupDetailsRoute extends _i14.PageRouteInfo<GroupDetailsRouteArgs> {
  GroupDetailsRoute({
    required _i16.UserFS user,
    required String? groupId,
    required _i17.GroupFS? groupOriginal,
    _i18.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          GroupDetailsRoute.name,
          args: GroupDetailsRouteArgs(
            user: user,
            groupId: groupId,
            groupOriginal: groupOriginal,
            key: key,
          ),
          rawPathParams: {'groupId': groupId},
          initialChildren: children,
        );

  static const String name = 'GroupDetailsRoute';

  static const _i14.PageInfo<GroupDetailsRouteArgs> page =
      _i14.PageInfo<GroupDetailsRouteArgs>(name);
}

class GroupDetailsRouteArgs {
  const GroupDetailsRouteArgs({
    required this.user,
    required this.groupId,
    required this.groupOriginal,
    this.key,
  });

  final _i16.UserFS user;

  final String? groupId;

  final _i17.GroupFS? groupOriginal;

  final _i18.Key? key;

  @override
  String toString() {
    return 'GroupDetailsRouteArgs{user: $user, groupId: $groupId, groupOriginal: $groupOriginal, key: $key}';
  }
}

/// generated route for
/// [_i6.GroupSelectorScreen]
class GroupSelectorRoute extends _i14.PageRouteInfo<void> {
  const GroupSelectorRoute({List<_i14.PageRouteInfo>? children})
      : super(
          GroupSelectorRoute.name,
          initialChildren: children,
        );

  static const String name = 'GroupSelectorRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}

/// generated route for
/// [_i7.HubScreen]
class HubRoute extends _i14.PageRouteInfo<HubRouteArgs> {
  HubRoute({
    _i18.Key? key,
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

  final _i18.Key? key;

  @override
  String toString() {
    return 'HubRouteArgs{key: $key}';
  }
}

/// generated route for
/// [_i8.RejectionScreen]
class RejectionRoute extends _i14.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    required String? thingId,
    required String groupId,
    _i19.ThingFS? thing,
    _i18.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          RejectionRoute.name,
          args: RejectionRouteArgs(
            thingId: thingId,
            groupId: groupId,
            thing: thing,
            key: key,
          ),
          rawPathParams: {
            'id': thingId,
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
    this.key,
  });

  final String? thingId;

  final String groupId;

  final _i19.ThingFS? thing;

  final _i18.Key? key;

  @override
  String toString() {
    return 'RejectionRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, key: $key}';
  }
}

/// generated route for
/// [_i9.SettingsScreen]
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
/// [_i10.ThingDetailsScreen]
class ThingDetailsRoute extends _i14.PageRouteInfo<ThingDetailsRouteArgs> {
  ThingDetailsRoute({
    required String thingId,
    required String groupId,
    _i19.ThingFS? thing,
    Set<_i20.DependencyFS>? dependenciesBidirectional,
    _i18.Key? key,
    List<_i14.PageRouteInfo>? children,
  }) : super(
          ThingDetailsRoute.name,
          args: ThingDetailsRouteArgs(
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

  static const String name = 'ThingDetailsRoute';

  static const _i14.PageInfo<ThingDetailsRouteArgs> page =
      _i14.PageInfo<ThingDetailsRouteArgs>(name);
}

class ThingDetailsRouteArgs {
  const ThingDetailsRouteArgs({
    required this.thingId,
    required this.groupId,
    this.thing,
    this.dependenciesBidirectional,
    this.key,
  });

  final String thingId;

  final String groupId;

  final _i19.ThingFS? thing;

  final Set<_i20.DependencyFS>? dependenciesBidirectional;

  final _i18.Key? key;

  @override
  String toString() {
    return 'ThingDetailsRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, dependenciesBidirectional: $dependenciesBidirectional, key: $key}';
  }
}

/// generated route for
/// [_i11.TrashScreen]
class TrashRoute extends _i14.PageRouteInfo<void> {
  const TrashRoute({List<_i14.PageRouteInfo>? children})
      : super(
          TrashRoute.name,
          initialChildren: children,
        );

  static const String name = 'TrashRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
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
/// [_i13.Material3DemoScreen]
class Material3DemoRoute extends _i14.PageRouteInfo<void> {
  const Material3DemoRoute({List<_i14.PageRouteInfo>? children})
      : super(
          Material3DemoRoute.name,
          initialChildren: children,
        );

  static const String name = 'Material3DemoRoute';

  static const _i14.PageInfo<void> page = _i14.PageInfo<void>(name);
}
