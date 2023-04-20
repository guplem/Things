// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i8;
import 'package:flutter/material.dart' as _i9;
import 'package:things/feature/auth/auth_gate.dart' as _i1;
import 'package:things/feature/dependency/model/dependency_fs.dart' as _i13;
import 'package:things/feature/group/group_details_screen.dart' as _i2;
import 'package:things/feature/group/group_selector_screen.dart' as _i3;
import 'package:things/feature/group/model/group_fs.dart' as _i11;
import 'package:things/feature/rejection/rejection_screen.dart' as _i4;
import 'package:things/feature/settings/settings_screen.dart' as _i5;
import 'package:things/feature/thing/model/thing_fs.dart' as _i12;
import 'package:things/feature/thing/thing_details_screen.dart' as _i6;
import 'package:things/feature/trash/trash_screen.dart' as _i7;
import 'package:things/feature/user/model/user_fs.dart' as _i10;

abstract class $AppRouter extends _i8.RootStackRouter {
  $AppRouter([_i9.GlobalKey<_i9.NavigatorState>? navigatorKey])
      : super(navigatorKey: navigatorKey);

  @override
  final Map<String, _i8.PageFactory> pagesMap = {
    AuthGate.name: (routeData) {
      return _i8.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i1.AuthGate(),
      );
    },
    GroupDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<GroupDetailsRouteArgs>();
      return _i8.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i2.GroupDetailsScreen(
          user: args.user,
          groupId: args.groupId,
          groupOriginal: args.groupOriginal,
          key: args.key,
        ),
      );
    },
    GroupSelectorRoute.name: (routeData) {
      return _i8.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i3.GroupSelectorScreen(),
      );
    },
    RejectionRoute.name: (routeData) {
      final args = routeData.argsAs<RejectionRouteArgs>();
      return _i8.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i4.RejectionScreen(
          key: args.key,
          thingId: args.thingId,
          groupId: args.groupId,
          thing: args.thing,
        ),
      );
    },
    SettingsRoute.name: (routeData) {
      return _i8.AutoRoutePage<dynamic>(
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
      return _i8.AutoRoutePage<dynamic>(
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
      return _i8.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i7.TrashScreen(),
      );
    },
  };
}

/// generated route for
/// [_i1.AuthGate]
class AuthGate extends _i8.PageRouteInfo<void> {
  const AuthGate({List<_i8.PageRouteInfo>? children})
      : super(
          AuthGate.name,
          initialChildren: children,
        );

  static const String name = 'AuthGate';

  static const _i8.PageInfo<void> page = _i8.PageInfo<void>(name);
}

/// generated route for
/// [_i2.GroupDetailsScreen]
class GroupDetailsRoute extends _i8.PageRouteInfo<GroupDetailsRouteArgs> {
  GroupDetailsRoute({
    required _i10.UserFS user,
    required String? groupId,
    required _i11.GroupFS? groupOriginal,
    _i9.Key? key,
    List<_i8.PageRouteInfo>? children,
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

  static const _i8.PageInfo<GroupDetailsRouteArgs> page =
      _i8.PageInfo<GroupDetailsRouteArgs>(name);
}

class GroupDetailsRouteArgs {
  const GroupDetailsRouteArgs({
    required this.user,
    required this.groupId,
    required this.groupOriginal,
    this.key,
  });

  final _i10.UserFS user;

  final String? groupId;

  final _i11.GroupFS? groupOriginal;

  final _i9.Key? key;

  @override
  String toString() {
    return 'GroupDetailsRouteArgs{user: $user, groupId: $groupId, groupOriginal: $groupOriginal, key: $key}';
  }
}

/// generated route for
/// [_i3.GroupSelectorScreen]
class GroupSelectorRoute extends _i8.PageRouteInfo<void> {
  const GroupSelectorRoute({List<_i8.PageRouteInfo>? children})
      : super(
          GroupSelectorRoute.name,
          initialChildren: children,
        );

  static const String name = 'GroupSelectorRoute';

  static const _i8.PageInfo<void> page = _i8.PageInfo<void>(name);
}

/// generated route for
/// [_i4.RejectionScreen]
class RejectionRoute extends _i8.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    _i9.Key? key,
    required String? thingId,
    required String groupId,
    required _i12.ThingFS thing,
    List<_i8.PageRouteInfo>? children,
  }) : super(
          RejectionRoute.name,
          args: RejectionRouteArgs(
            key: key,
            thingId: thingId,
            groupId: groupId,
            thing: thing,
          ),
          rawPathParams: {
            'id': thingId,
            'group': groupId,
          },
          initialChildren: children,
        );

  static const String name = 'RejectionRoute';

  static const _i8.PageInfo<RejectionRouteArgs> page =
      _i8.PageInfo<RejectionRouteArgs>(name);
}

class RejectionRouteArgs {
  const RejectionRouteArgs({
    this.key,
    required this.thingId,
    required this.groupId,
    required this.thing,
  });

  final _i9.Key? key;

  final String? thingId;

  final String groupId;

  final _i12.ThingFS thing;

  @override
  String toString() {
    return 'RejectionRouteArgs{key: $key, thingId: $thingId, groupId: $groupId, thing: $thing}';
  }
}

/// generated route for
/// [_i5.SettingsScreen]
class SettingsRoute extends _i8.PageRouteInfo<void> {
  const SettingsRoute({List<_i8.PageRouteInfo>? children})
      : super(
          SettingsRoute.name,
          initialChildren: children,
        );

  static const String name = 'SettingsRoute';

  static const _i8.PageInfo<void> page = _i8.PageInfo<void>(name);
}

/// generated route for
/// [_i6.ThingDetailsScreen]
class ThingDetailsRoute extends _i8.PageRouteInfo<ThingDetailsRouteArgs> {
  ThingDetailsRoute({
    required String? thingId,
    required String groupId,
    _i12.ThingFS? thing,
    Set<_i13.DependencyFS>? dependenciesBidirectional,
    _i9.Key? key,
    List<_i8.PageRouteInfo>? children,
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

  static const _i8.PageInfo<ThingDetailsRouteArgs> page =
      _i8.PageInfo<ThingDetailsRouteArgs>(name);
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

  final _i12.ThingFS? thing;

  final Set<_i13.DependencyFS>? dependenciesBidirectional;

  final _i9.Key? key;

  @override
  String toString() {
    return 'ThingDetailsRouteArgs{thingId: $thingId, groupId: $groupId, thing: $thing, dependenciesBidirectional: $dependenciesBidirectional, key: $key}';
  }
}

/// generated route for
/// [_i7.TrashScreen]
class TrashRoute extends _i8.PageRouteInfo<void> {
  const TrashRoute({List<_i8.PageRouteInfo>? children})
      : super(
          TrashRoute.name,
          initialChildren: children,
        );

  static const String name = 'TrashRoute';

  static const _i8.PageInfo<void> page = _i8.PageInfo<void>(name);
}
