import "package:flutter/widgets.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things_core/things_core.dart";

// The model lives in the pure-Dart core package (see adr/0011). This file adds the app-only parts.
export "package:things_core/things_core.dart" show GroupFS, GroupFSMapper, GroupFSMappable;

extension GroupFSApp on GroupFS {
  /// Returns an error message if the document is not valid
  String? getInvalidErrors(BuildContext context) {
    if (name.trimAndSetNullIfEmpty == null) return localizedText(context).nameRequired;
    return null;
  }
}
