// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i7;
import 'package:flutter/material.dart' as _i8;
import 'package:things/feature/dependency/model/dependency_fs.dart' as _i12;
import 'package:things/feature/group/group_details_screen.dart' as _i2;
import 'package:things/feature/group/group_selector_screen.dart' as _i3;
import 'package:things/feature/group/model/group_fs.dart' as _i10;
import 'package:things/feature/rejection/rejection_screen.dart' as _i4;
import 'package:things/feature/settings/settings_screen.dart' as _i5;
import 'package:things/feature/thing/model/thing_fs.dart' as _i11;
import 'package:things/feature/thing/thing_details_screen.dart' as _i6;
import 'package:things/feature/user/model/user_fs.dart' as _i9;
import 'package:things/main.dart' as _i1;

abstract class $AppRouter extends _i7.RootStackRouter {
  $AppRouter([_i8.GlobalKey<_i8.NavigatorState>? navigatorKey])
      : super(navigatorKey);

  @override
  final Map<String, _i7.PageFactory> pagesMap = {
    AuthGate.name: (routeData) {
      return _i7.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i1.AuthGate(),
      );
    },
    GroupDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<GroupDetailsRouteArgs>();
      return _i7.AutoRoutePage<dynamic>(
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
      return _i7.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i3.GroupSelectorScreen(),
      );
    },
    RejectionRoute.name: (routeData) {
      final args = routeData.argsAs<RejectionRouteArgs>();
      return _i7.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i4.RejectionScreen(
          key: args.key,
          thingId: args.thingId,
          thing: args.thing,
        ),
      );
    },
    SettingsRoute.name: (routeData) {
      return _i7.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i5.SettingsScreen(),
      );
    },
    ThingDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<ThingDetailsRouteArgs>();
      return _i7.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i6.ThingDetailsScreen(
          thingOriginal: args.thingOriginal,
          thingId: args.thingId,
          dependenciesBidirectionalOriginal:
              args.dependenciesBidirectionalOriginal,
          key: args.key,
        ),
      );
    },
  };
}

/// generated route for
/// [_i1.AuthGate]
class AuthGate extends _i7.PageRouteInfo<void> {
  const AuthGate({List<_i7.PageRouteInfo>? children})
      : super(
          AuthGate.name,
          initialChildren: children,
        );

  static const String name = 'AuthGate';

  static const _i7.PageInfo<void> page = _i7.PageInfo<void>(name);
}

/// generated route for
/// [_i2.GroupDetailsScreen]
class GroupDetailsRoute extends _i7.PageRouteInfo<GroupDetailsRouteArgs> {
  GroupDetailsRoute({
    required _i9.UserFS user,
    required String? groupId,
    required _i10.GroupFS? groupOriginal,
    _i8.Key? key,
    List<_i7.PageRouteInfo>? children,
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

  static const _i7.PageInfo<GroupDetailsRouteArgs> page =
      _i7.PageInfo<GroupDetailsRouteArgs>(name);
}

class GroupDetailsRouteArgs {
  const GroupDetailsRouteArgs({
    required this.user,
    required this.groupId,
    required this.groupOriginal,
    this.key,
  });

  final _i9.UserFS user;

  final String? groupId;

  final _i10.GroupFS? groupOriginal;

  final _i8.Key? key;

  @override
  String toString() {
    return 'GroupDetailsRouteArgs{user: $user, groupId: $groupId, groupOriginal: $groupOriginal, key: $key}';
  }
}

/// generated route for
/// [_i3.GroupSelectorScreen]
class GroupSelectorRoute extends _i7.PageRouteInfo<void> {
  const GroupSelectorRoute({List<_i7.PageRouteInfo>? children})
      : super(
          GroupSelectorRoute.name,
          initialChildren: children,
        );

  static const String name = 'GroupSelectorRoute';

  static const _i7.PageInfo<void> page = _i7.PageInfo<void>(name);
}

/// generated route for
/// [_i4.RejectionScreen]
class RejectionRoute extends _i7.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    _i8.Key? key,
    required String? thingId,
    required _i11.ThingFS thing,
    List<_i7.PageRouteInfo>? children,
  }) : super(
          RejectionRoute.name,
          args: RejectionRouteArgs(
            key: key,
            thingId: thingId,
            thing: thing,
          ),
          rawPathParams: {'id': thingId},
          initialChildren: children,
        );

  static const String name = 'RejectionRoute';

  static const _i7.PageInfo<RejectionRouteArgs> page =
      _i7.PageInfo<RejectionRouteArgs>(name);
}

class RejectionRouteArgs {
  const RejectionRouteArgs({
    this.key,
    required this.thingId,
    required this.thing,
  });

  final _i8.Key? key;

  final String? thingId;

  final _i11.ThingFS thing;

  @override
  String toString() {
    return 'RejectionRouteArgs{key: $key, thingId: $thingId, thing: $thing}';
  }
}

/// generated route for
/// [_i5.SettingsScreen]
class SettingsRoute extends _i7.PageRouteInfo<void> {
  const SettingsRoute({List<_i7.PageRouteInfo>? children})
      : super(
          SettingsRoute.name,
          initialChildren: children,
        );

  static const String name = 'SettingsRoute';

  static const _i7.PageInfo<void> page = _i7.PageInfo<void>(name);
}

/// generated route for
/// [_i6.ThingDetailsScreen]
class ThingDetailsRoute extends _i7.PageRouteInfo<ThingDetailsRouteArgs> {
  ThingDetailsRoute({
    _i11.ThingFS? thingOriginal,
    required String? thingId,
    required Set<_i12.DependencyFS> dependenciesBidirectionalOriginal,
    _i8.Key? key,
    List<_i7.PageRouteInfo>? children,
  }) : super(
          ThingDetailsRoute.name,
          args: ThingDetailsRouteArgs(
            thingOriginal: thingOriginal,
            thingId: thingId,
            dependenciesBidirectionalOriginal:
                dependenciesBidirectionalOriginal,
            key: key,
          ),
          rawPathParams: {'id': thingId},
          initialChildren: children,
        );

  static const String name = 'ThingDetailsRoute';

  static const _i7.PageInfo<ThingDetailsRouteArgs> page =
      _i7.PageInfo<ThingDetailsRouteArgs>(name);
}

class ThingDetailsRouteArgs {
  const ThingDetailsRouteArgs({
    this.thingOriginal,
    required this.thingId,
    required this.dependenciesBidirectionalOriginal,
    this.key,
  });

  final _i11.ThingFS? thingOriginal;

  final String? thingId;

  final Set<_i12.DependencyFS> dependenciesBidirectionalOriginal;

  final _i8.Key? key;

  @override
  String toString() {
    return 'ThingDetailsRouteArgs{thingOriginal: $thingOriginal, thingId: $thingId, dependenciesBidirectionalOriginal: $dependenciesBidirectionalOriginal, key: $key}';
  }
}
