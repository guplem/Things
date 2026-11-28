import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things_core/things_core.dart" show GroupMembership;

/// Messages for a change of a group's members, which firestore.rules may refuse.
///
/// The member picker offers only people who allow-listed the logged user, so a refusal is a fallback:
/// for example, that person removed the logged user from their allow-list after the picker loaded.
abstract final class GroupMembersFeedback {
  /// A message when the change adds more people than one write may add, or null when the change may be written.
  static String? checkBeforeWrite(BuildContext context, {required Iterable<String> before, required Iterable<String> after}) {
    final String? writerId = LoggedUserService().userNotifier.value?.id;
    if (writerId == null) return null;
    if (!GroupMembership.addsTooMany(before: before, after: after, writerId: writerId)) return null;
    return localizedText(context).tooManyMembersAddedAtOnce(GroupMembership.maxAddedPerWrite);
  }

  /// The message for a write of the group that failed with [error].
  ///
  /// The rules also refuse a write for other reasons (a size cap, an unverified email), so the consent
  /// message shows only when the write added someone.
  static String messageForError(BuildContext context, Object error, {required Iterable<String> before, required Iterable<String> after}) {
    final String? writerId = LoggedUserService().userNotifier.value?.id;
    final bool addedSomeone = writerId != null && GroupMembership.addedMembers(before: before, after: after, writerId: writerId).isNotEmpty;
    if (addedSomeone && error is FirebaseException && error.code == "permission-denied") return localizedText(context).memberDidNotAllowYou;
    return localizedText(context).couldNotSaveChange;
  }

  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }
}
