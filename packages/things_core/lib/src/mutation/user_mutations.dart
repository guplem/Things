import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/user/user_fs.dart";

/// The pure part of each change to the user document. See `ThingMutations` for the conventions.
abstract final class UserMutations {
  /// The fields that make [newThing] the active Thing of [user], or clear the active Thing.
  ///
  /// A null [newThing] clears it. With [removeActiveThingIfEqualsGivenThing], it
  /// also clears it when [newThing] already is the active Thing: the app does
  /// this when the active Thing is completed, rejected, or deleted.
  static Map<String, dynamic> setActiveThing({
    required UserFS user,
    required ThingFS? newThing,
    required bool removeActiveThingIfEqualsGivenThing,
    required DateTime now,
  }) {
    String? finalNewThing;
    String? finalNewGroup;

    if (newThing != null) {
      if (user.activeThing != newThing.id || !removeActiveThingIfEqualsGivenThing) {
        finalNewThing = newThing.id;
        finalNewGroup = newThing.groupId;
      }
    }

    final Map<String, dynamic> all = UserFS(activeThing: finalNewThing, activeThingGroup: finalNewGroup, activeThingSetDate: now).toMap();
    return {"activeThing": all["activeThing"], "activeThingGroup": all["activeThingGroup"], "activeThingSetDate": all["activeThingSetDate"]};
  }
}
