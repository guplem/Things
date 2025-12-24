// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i15;
import 'package:collection/collection.dart' as _i18;
import 'package:flutter/foundation.dart' as _i17;
import 'package:flutter/material.dart' as _i16;
import 'package:things/module/auth/login_page.dart' as _i3;
import 'package:things/module/auth/logout_page.dart' as _i4;
import 'package:things/module/group/group_page.dart' as _i1;
import 'package:things/module/hub/hub_page.dart' as _i2;
import 'package:things/module/need/need_page.dart' as _i6;
import 'package:things/module/need/needs_page.dart' as _i7;
import 'package:things/module/rejection/rejection_page.dart' as _i9;
import 'package:things/module/search/search_page.dart' as _i11;
import 'package:things/module/settings/settings_page.dart' as _i12;
import 'package:things/module/thing/thing_page.dart' as _i13;
import 'package:things/router/error_page/not_found_page.dart' as _i8;
import 'package:things/router/error_page/unauthorized_page.dart' as _i14;
import 'package:things/sandbox/sandbox_page.dart' as _i10;
import 'package:things/theme/m3_demo/main.dart' as _i5;

/// generated route for
/// [_i1.GroupPage]
class GroupRoute extends _i15.PageRouteInfo<GroupRouteArgs> {
  GroupRoute({
    required String groupId,
    _i16.Key? key,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         GroupRoute.name,
         args: GroupRouteArgs(groupId: groupId, key: key),
         rawPathParams: {'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'GroupRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<GroupRouteArgs>(
        orElse: () => GroupRouteArgs(groupId: pathParams.getString('groupId')),
      );
      return _i1.GroupPage(groupId: args.groupId, key: args.key);
    },
  );
}

class GroupRouteArgs {
  const GroupRouteArgs({required this.groupId, this.key});

  final String groupId;

  final _i16.Key? key;

  @override
  String toString() {
    return 'GroupRouteArgs{groupId: $groupId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GroupRouteArgs) return false;
    return groupId == other.groupId && key == other.key;
  }

  @override
  int get hashCode => groupId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i2.HubPage]
class HubRoute extends _i15.PageRouteInfo<void> {
  const HubRoute({List<_i15.PageRouteInfo>? children})
    : super(HubRoute.name, initialChildren: children);

  static const String name = 'HubRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i2.HubPage();
    },
  );
}

/// generated route for
/// [_i3.LoginPage]
class LoginRoute extends _i15.PageRouteInfo<LoginRouteArgs> {
  LoginRoute({
    _i17.Key? key,
    void Function(bool)? onResult,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         LoginRoute.name,
         args: LoginRouteArgs(key: key, onResult: onResult),
         initialChildren: children,
       );

  static const String name = 'LoginRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<LoginRouteArgs>(
        orElse: () => const LoginRouteArgs(),
      );
      return _i3.LoginPage(key: args.key, onResult: args.onResult);
    },
  );
}

class LoginRouteArgs {
  const LoginRouteArgs({this.key, this.onResult});

  final _i17.Key? key;

  final void Function(bool)? onResult;

  @override
  String toString() {
    return 'LoginRouteArgs{key: $key, onResult: $onResult}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LoginRouteArgs) return false;
    return key == other.key;
  }

  @override
  int get hashCode => key.hashCode;
}

/// generated route for
/// [_i4.LogoutPage]
class LogoutRoute extends _i15.PageRouteInfo<void> {
  const LogoutRoute({List<_i15.PageRouteInfo>? children})
    : super(LogoutRoute.name, initialChildren: children);

  static const String name = 'LogoutRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i4.LogoutPage();
    },
  );
}

/// generated route for
/// [_i5.Material3DemoPage]
class Material3DemoRoute extends _i15.PageRouteInfo<void> {
  const Material3DemoRoute({List<_i15.PageRouteInfo>? children})
    : super(Material3DemoRoute.name, initialChildren: children);

  static const String name = 'Material3DemoRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i5.Material3DemoPage();
    },
  );
}

/// generated route for
/// [_i6.NeedPage]
class NeedRoute extends _i15.PageRouteInfo<NeedRouteArgs> {
  NeedRoute({
    required String needId,
    _i16.Key? key,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         NeedRoute.name,
         args: NeedRouteArgs(needId: needId, key: key),
         rawPathParams: {'needId': needId},
         initialChildren: children,
       );

  static const String name = 'NeedRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<NeedRouteArgs>(
        orElse: () => NeedRouteArgs(needId: pathParams.getString('needId')),
      );
      return _i6.NeedPage(needId: args.needId, key: args.key);
    },
  );
}

class NeedRouteArgs {
  const NeedRouteArgs({required this.needId, this.key});

  final String needId;

  final _i16.Key? key;

  @override
  String toString() {
    return 'NeedRouteArgs{needId: $needId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NeedRouteArgs) return false;
    return needId == other.needId && key == other.key;
  }

  @override
  int get hashCode => needId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i7.NeedsPage]
class NeedsRoute extends _i15.PageRouteInfo<void> {
  const NeedsRoute({List<_i15.PageRouteInfo>? children})
    : super(NeedsRoute.name, initialChildren: children);

  static const String name = 'NeedsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i7.NeedsPage();
    },
  );
}

/// generated route for
/// [_i8.NotFoundPage]
class NotFoundRoute extends _i15.PageRouteInfo<void> {
  const NotFoundRoute({List<_i15.PageRouteInfo>? children})
    : super(NotFoundRoute.name, initialChildren: children);

  static const String name = 'NotFoundRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i8.NotFoundPage();
    },
  );
}

/// generated route for
/// [_i9.RejectionPage]
class RejectionRoute extends _i15.PageRouteInfo<RejectionRouteArgs> {
  RejectionRoute({
    required String thingId,
    required String groupId,
    _i16.Key? key,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         RejectionRoute.name,
         args: RejectionRouteArgs(thingId: thingId, groupId: groupId, key: key),
         rawPathParams: {'thingId': thingId, 'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'RejectionRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<RejectionRouteArgs>(
        orElse: () => RejectionRouteArgs(
          thingId: pathParams.getString('thingId'),
          groupId: pathParams.getString('groupId'),
        ),
      );
      return _i9.RejectionPage(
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

  final _i16.Key? key;

  @override
  String toString() {
    return 'RejectionRouteArgs{thingId: $thingId, groupId: $groupId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RejectionRouteArgs) return false;
    return thingId == other.thingId &&
        groupId == other.groupId &&
        key == other.key;
  }

  @override
  int get hashCode => thingId.hashCode ^ groupId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i10.SandboxPage]
class SandboxRoute extends _i15.PageRouteInfo<void> {
  const SandboxRoute({List<_i15.PageRouteInfo>? children})
    : super(SandboxRoute.name, initialChildren: children);

  static const String name = 'SandboxRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i10.SandboxPage();
    },
  );
}

/// generated route for
/// [_i11.SearchPage]
class SearchRoute extends _i15.PageRouteInfo<SearchRouteArgs> {
  SearchRoute({
    _i16.Key? key,
    List<String>? preselectedFilters,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         SearchRoute.name,
         args: SearchRouteArgs(
           key: key,
           preselectedFilters: preselectedFilters,
         ),
         initialChildren: children,
       );

  static const String name = 'SearchRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SearchRouteArgs>(
        orElse: () => const SearchRouteArgs(),
      );
      return _i11.SearchPage(
        key: args.key,
        preselectedFilters: args.preselectedFilters,
      );
    },
  );
}

class SearchRouteArgs {
  const SearchRouteArgs({this.key, this.preselectedFilters});

  final _i16.Key? key;

  final List<String>? preselectedFilters;

  @override
  String toString() {
    return 'SearchRouteArgs{key: $key, preselectedFilters: $preselectedFilters}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SearchRouteArgs) return false;
    return key == other.key &&
        const _i18.ListEquality<String>().equals(
          preselectedFilters,
          other.preselectedFilters,
        );
  }

  @override
  int get hashCode =>
      key.hashCode ^ const _i18.ListEquality<String>().hash(preselectedFilters);
}

/// generated route for
/// [_i12.SettingsPage]
class SettingsRoute extends _i15.PageRouteInfo<void> {
  const SettingsRoute({List<_i15.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i12.SettingsPage();
    },
  );
}

/// generated route for
/// [_i13.ThingPage]
class ThingRoute extends _i15.PageRouteInfo<ThingRouteArgs> {
  ThingRoute({
    required String thingId,
    required String groupId,
    _i16.Key? key,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         ThingRoute.name,
         args: ThingRouteArgs(thingId: thingId, groupId: groupId, key: key),
         rawPathParams: {'thingId': thingId, 'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'ThingRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ThingRouteArgs>(
        orElse: () => ThingRouteArgs(
          thingId: pathParams.getString('thingId'),
          groupId: pathParams.getString('groupId'),
        ),
      );
      return _i13.ThingPage(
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

  final _i16.Key? key;

  @override
  String toString() {
    return 'ThingRouteArgs{thingId: $thingId, groupId: $groupId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ThingRouteArgs) return false;
    return thingId == other.thingId &&
        groupId == other.groupId &&
        key == other.key;
  }

  @override
  int get hashCode => thingId.hashCode ^ groupId.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i14.UnauthorizedPage]
class UnauthorizedRoute extends _i15.PageRouteInfo<void> {
  const UnauthorizedRoute({List<_i15.PageRouteInfo>? children})
    : super(UnauthorizedRoute.name, initialChildren: children);

  static const String name = 'UnauthorizedRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i14.UnauthorizedPage();
    },
  );
}
