import "package:flutter/foundation.dart";
import "package:things/global/app_config.dart";
import "package:things_core/things_core.dart";

// The model lives in the pure-Dart core package (see adr/0012). This file adds the app-only parts.
export "package:things_core/things_core.dart" show UserFS, UserFSMapper, UserFSMappable;

extension UserFSApp on UserFS {
  bool hasAdminAccess() {
    return kDebugMode || AppConfig.adminUserIds.contains(id);
  }
}
