// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i10;
import 'package:flutter/material.dart' as _i13;
import 'package:things/feature/auth/auth_screen.dart' as _i8;
import 'package:things/feature/dependency/model/dependency_fs.dart' as _i15;
import 'package:things/feature/group/group_details_screen.dart' as _i1;
import 'package:things/feature/group/group_selector_screen.dart' as _i2;
import 'package:things/feature/group/model/group_fs.dart' as _i12;
import 'package:things/feature/hub/hub_screen.dart' as _i3;
import 'package:things/feature/rejection/rejection_screen.dart' as _i4;
import 'package:things/feature/settings/settings_screen.dart' as _i5;
import 'package:things/feature/thing/model/thing_fs.dart' as _i14;
import 'package:things/feature/thing/thing_details_screen.dart' as _i6;
import 'package:things/feature/trash/trash_screen.dart' as _i7;
import 'package:things/feature/user/model/user_fs.dart' as _i11;
import 'package:things/sandbox_screen.dart' as _i9;

abstract class $AppRouter extends _i10.RootStackRouter {
  $AppRouter({super.navigatorKey});

  @override
  final Map<String, _i10.PageFactory> pagesMap = {
    GroupDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<GroupDetailsRouteArgs>();
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i1.GroupDetailsScreen(
          user: args.user,
          groupId: args.groupId,
          groupOriginal: args.groupOriginal,
          key: args.key,
        ),
      );
    },
    GroupSelectorRoute.name: (routeData) {
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i2.GroupSelectorScreen(),
      );
    },
    HubRoute.name: (routeData) {
      final args =
          routeData.argsAs<HubRouteArgs>(orElse: () => const HubRouteArgs());
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i3.HubScreen(key: args.key),
      );
    },
    RejectionRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<RejectionRouteArgs>(
          orElse: () => RejectionRouteArgs(
                thingId: pathParams.optString('id'),
                groupId: pathParams.getString('group'),
              ));
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i4.RejectionScreen(
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
          key: args.key,
        ),
      );
    },
    SettingsRoute.name: (routeData) {
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i5.SettingsScreen(),
      );
    },
    ThingDetailsRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<ThingDetailsRouteArgs>(
          orElse: () => ThingDetailsRouteArgs(
                thingId: pathParams.optString('id'),
                groupId: pathParams.getString('group'),
              ));
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i6.ThingDetailsScreen(
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
          dependenciesBidirectional: args.dependenciesBidirectional,
          key: args.key,
        ),
      );
    },
    TrashRoute.name: (routeData) {
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i7.TrashScreen(),
      );
    },
    AuthRoute.name: (routeData) {
      final args =
          routeData.argsAs<AuthRouteArgs>(orElse: () => const AuthRouteArgs());
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i8.AuthScreen(
          key: args.key,
          onResult: args.onResult,
        ),
      );
    },
    SandboxRoute.name: (routeData) {
      return _i10.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i9.SandboxScreen(),
      );
    },
  };
}

/// generated route for
/// [_i1.GroupDetailsScreen]
class GroupDetailsRoute extends _i10.PageRouteInfo<GroupDetailsRouteArgs> {
  GroupDetailsRoute({
    required _i11.UserFS user,
    required String? groupId,
    required _i12.GroupFS? groupOriginal,
    _i13.Key? key,
    List<_i10.PageRouteInfo>? children,
  }) : super(
          GroupDetailsRoute.name,
          args: GroupDetailsRouteArgs(
            user: user,
            groupId: groupId,
            groupOriginal: groupOriginal,
            key: key,
          ),
          rawPathParams: {'id': groupId},
          initialChildren: children,
        );

  static const String name = 'GroupDetailsRoute';

  static const _i10.PageInfo<GroupDetailsRouteArgs> page =
      _i10.PageInfo<GroupDetailsRouteArgs>(name);
}

class GroupDetailsRouteArgs {
  const GroupDetailsRouteArgs({
    required this.user,
    required this.groupId,
    required this.groupOriginal,
    this.key,
  });

  final _i11.UserFS user;

  final String? groupId;

  final _i12.GroupFS? groupOriginal;

  final _i13.Key? key;

  @override
  String toString() {
    return 'GroupDetailsRouteArgs{user: $user, groupId: $groupId, groupOriginal: $groupOriginal, key: $key}';
  }
}

/// generated route for
/// [_i2.GroupSelectorScreen]
class GroupSelectorRoute extends _i10.PageRouteInfo<void> {
  const GroupSelectorRoute({List<_i10.PageRouteInfo>? children})
      : super(
          GroupSelectorRoute.name,
          initialChildren: children,
        );

  static const String name = 'GroupSelectorRoute';

  static const _i10.PageInfo<void> page = _i10.PageInfo<void>(name);
}

/// generated route for
/// [_i3.HubScreen]
class HubRoute extends _i10.PageRouteInfo<HubRouteArgs> {
  HubRoute({
    _i13.Key? key,
    List<_i10.PageRouteInfo>? children,
  }) : super(
          HubRoute.name,
          args: HubRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'HubRoute';

  static const _i10.PageInfo<HubRouteArgs> page =
      _i10.PageInfo<HubRouteArgs>(name);
}

class HubRouteArgs {
  const HubRouteArgs({this.key});

  final _i13.Key? key;

  @override
  String toString() {
    return 'HubRouteArgs{key: $key}';
  }
}

/// generated route for
/// [_i4.RejectionScreen]
class RejectionRoute extends _i10.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    required String? thingId,
    required String groupId,
    _i14.ThingFS? thing,
    _i13.Key? key,
    List<_i10.PageRouteInfo>? children,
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
            'group': groupId,
          },
          initialChildren: children,
        );

  static const String name = 'RejectionRoute';

  static const _i10.PageInfo<RejectionRouteArgs> page =
      _i10.PageInfo<RejectionRouteArgs>(name);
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

  final _i14.ThingFS? thing;

  final _i13.Key? key;

  @override
  String toString() {
    return 'RejectionRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, key: $key}';
  }
}

/// generated route for
/// [_i5.SettingsScreen]
class SettingsRoute extends _i10.PageRouteInfo<void> {
  const SettingsRoute({List<_i10.PageRouteInfo>? children})
      : super(
          SettingsRoute.name,
          initialChildren: children,
        );

  static const String name = 'SettingsRoute';

  static const _i10.PageInfo<void> page = _i10.PageInfo<void>(name);
}

/// generated route for
/// [_i6.ThingDetailsScreen]
class ThingDetailsRoute extends _i10.PageRouteInfo<ThingDetailsRouteArgs> {
  ThingDetailsRoute({
    required String? thingId,
    required String groupId,
    _i14.ThingFS? thing,
    Set<_i15.DependencyFS>? dependenciesBidirectional,
    _i13.Key? key,
    List<_i10.PageRouteInfo>? children,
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
            'id': thingId,
            'group': groupId,
          },
          initialChildren: children,
        );

  static const String name = 'ThingDetailsRoute';

  static const _i10.PageInfo<ThingDetailsRouteArgs> page =
      _i10.PageInfo<ThingDetailsRouteArgs>(name);
}

class ThingDetailsRouteArgs {
  const ThingDetailsRouteArgs({
    required this.thingId,
    required this.groupId,
    this.thing,
    this.dependenciesBidirectional,
    this.key,
  });

  final String? thingId;

  final String groupId;

  final _i14.ThingFS? thing;

  final Set<_i15.DependencyFS>? dependenciesBidirectional;

  final _i13.Key? key;

  @override
  String toString() {
    return 'ThingDetailsRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, dependenciesBidirectional: $dependenciesBidirectional, key: $key}';
  }
}

/// generated route for
/// [_i7.TrashScreen]
class TrashRoute extends _i10.PageRouteInfo<void> {
  const TrashRoute({List<_i10.PageRouteInfo>? children})
      : super(
          TrashRoute.name,
          initialChildren: children,
        );

  static const String name = 'TrashRoute';

  static const _i10.PageInfo<void> page = _i10.PageInfo<void>(name);
}

/// generated route for
/// [_i8.AuthScreen]
class AuthRoute extends _i10.PageRouteInfo<AuthRouteArgs> {
  AuthRoute({
    _i13.Key? key,
    void Function(bool)? onResult,
    List<_i10.PageRouteInfo>? children,
  }) : super(
          AuthRoute.name,
          args: AuthRouteArgs(
            key: key,
            onResult: onResult,
          ),
          initialChildren: children,
        );

  static const String name = 'AuthRoute';

  static const _i10.PageInfo<AuthRouteArgs> page =
      _i10.PageInfo<AuthRouteArgs>(name);
}

class AuthRouteArgs {
  const AuthRouteArgs({
    this.key,
    this.onResult,
  });

  final _i13.Key? key;

  final void Function(bool)? onResult;

  @override
  String toString() {
    return 'AuthRouteArgs{key: $key, onResult: $onResult}';
  }
}

/// generated route for
/// [_i9.SandboxScreen]
class SandboxRoute extends _i10.PageRouteInfo<void> {
  const SandboxRoute({List<_i10.PageRouteInfo>? children})
      : super(
          SandboxRoute.name,
          initialChildren: children,
        );

  static const String name = 'SandboxRoute';

  static const _i10.PageInfo<void> page = _i10.PageInfo<void>(name);
}
