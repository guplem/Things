import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";
import "package:rxdart/rxdart.dart";
import "package:things/data/i_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things_core/things_core.dart" show UserDirectory, UserMutations;

class UserRepository extends iRepository<UserFS> {
  // Static private reference to the instance
  static UserRepository? _instance;

  // Singleton pattern
  factory UserRepository() => _instance ??= UserRepository._initialize();

  // Private constructor
  UserRepository._initialize() : super(repositoryName: "UserRepository", collectionPath: ["users"]);

  @override
  @protected
  CollectionReference<UserFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<UserFS>(
      fromFirestore: (snapshot, _) {
        return UserFSMapper.fromMap({...snapshot.data()!, "id": snapshot.id});
      }, // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toMap();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)]!;
  }

  //#region Fetching

  DocumentReference<UserFS?> fetchFirebaseAuthLoggedUserFromDatabase() {
    if (FirebaseAuth.instance.currentUser == null) {
      Debug.logError("Trying to fetch the logged user in Firebase Auth when no user is logged in.");
    }
    return documentReference([FirebaseAuth.instance.currentUser!.uid]);
  }

  @Deprecated("Use LoggedUserService's userNotifier (ValueNotifier) unless used to initialize a new stream")
  DocumentReference<UserFS?> fetchLoggedUser() {
    if (!LoggedUserService().userIsLogged) {
      Debug.logError("Trying to fetch the logged user when no user is logged in.");
    }
    return _documentOfLoggedUser();
  }

  DocumentReference<UserFS?> _documentOfLoggedUser() {
    if (!LoggedUserService().userIsLogged) {
      Debug.logError("Trying to get the document of the logged user when no user is logged in.");
    }
    return documentReference([LoggedUserService().userNotifier.value!.id!]);
  }

  final Set<String> _uidsWithoutProfile = <String>{};

  /// Whether the last read of the profile of [uid] found no document: the member has not opened the app since issue #66.
  /// The UI then shows an honest label instead of a blank name.
  bool hasNoPublicProfile(String? uid) => _uidsWithoutProfile.contains(uid);

  /// The public profiles of [userIds], one `get` stream per user, because `firestore.rules` forbids a query on `publicProfiles`.
  /// A user whose profile does not exist yet (they have not opened the app since issue #66) comes back with only the ID.
  Stream<Set<UserFS>> publicProfilesStream({required Set<String> userIds}) {
    if (userIds.isEmpty) return Stream<Set<UserFS>>.value(<UserFS>{});
    return CombineLatestStream.list<UserFS>(
      userIds.map(
        (String uid) => _publicProfiles.doc(uid).snapshots().map((DocumentSnapshot<Map<String, dynamic>> snapshot) {
          snapshot.exists ? _uidsWithoutProfile.remove(uid) : _uidsWithoutProfile.add(uid);
          return UserDirectory.userFromPublicProfile(uid: uid, profile: snapshot.data());
        }),
      ),
    ).map((List<UserFS> users) => users.toSet());
  }

  /// Whether the sign-in token says that the email of the logged user is verified. `firestore.rules` allows
  /// [usersWhoAllowLoggedUser] only then. It reloads the user first, so a link clicked since the sign-in counts.
  Future<bool> loggedUserEmailIsVerified() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    await user.reload();
    final User? reloaded = FirebaseAuth.instance.currentUser;
    if (reloaded == null || !reloaded.emailVerified) return false;
    // The token keeps the old email_verified claim until it is refreshed, and firestore.rules reads the token.
    IdTokenResult token = await reloaded.getIdTokenResult();
    if (token.claims?["email_verified"] != true) token = await reloaded.getIdTokenResult(true);
    return token.claims?["email_verified"] == true;
  }

  /// Sends the verification email of Firebase Auth to the logged user.
  Future<void> sendEmailVerification() async {
    await FirebaseAuth.instance.currentUser?.sendEmailVerification();
  }

  /// The users who have the email of the logged user in their allow-list, so the logged user can add them to a group.
  /// Requires a verified email (see [loggedUserEmailIsVerified]).
  Future<Set<UserFS>> usersWhoAllowLoggedUser() async {
    final String? email = UserDirectory.normalizedEmail(FirebaseAuth.instance.currentUser?.email);
    if (email == null) return <UserFS>{};
    final QuerySnapshot<Map<String, dynamic>> entries = await FirebaseFirestore.instance
        .collectionGroup(UserDirectory.invitersCollection)
        .where("email", isEqualTo: email)
        .get();
    // The owner's email comes from the entry, which firestore.rules ties to the owner's verified sign-in email.
    // The picker shows it, because the display name is free text that anyone can choose.
    final Map<String, String> ownerEmailByUid = <String, String>{
      for (final QueryDocumentSnapshot<Map<String, dynamic>> entry in entries.docs)
        if (entry.reference.parent.parent?.id != null && entry.data()["ownerEmail"] is String)
          entry.reference.parent.parent!.id: entry.data()["ownerEmail"] as String,
    };
    final Set<UserFS> profiles = await publicProfilesStream(userIds: ownerEmailByUid.keys.toSet()).first;
    return profiles.map((UserFS user) => user.copyWith(email: ownerEmailByUid[user.id])).toSet();
  }

  /// The allow-list of the logged user: the emails of the people who may add the logged user to their groups.
  Stream<Set<String>> allowListStream() {
    return _allowList().snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> entry) => entry.id).toSet(),
    );
  }

  /// Adds [email] to the allow-list of the logged user. Returns false, and writes nothing, when [email] is not a complete email.
  Future<bool> addToAllowList(String email) async {
    final Map<String, dynamic>? fields = UserDirectory.inviterFields(email: email, ownerEmail: FirebaseAuth.instance.currentUser?.email);
    if (fields == null) return false;
    await _allowList().doc(fields["email"] as String).set(fields);
    Debug.logUploaded("Email added to the allow-list of the logged user");
    return true;
  }

  Future<void> removeFromAllowList(String email) async {
    await _allowList().doc(email).delete();
    Debug.logUploaded("Email removed from the allow-list of the logged user");
  }

  CollectionReference<Map<String, dynamic>> _allowList() {
    return fetchSingle([LoggedUserService().userNotifier.value!.id!]).collection(UserDirectory.invitersCollection);
  }

  CollectionReference<Map<String, dynamic>> get _publicProfiles => FirebaseFirestore.instance.collection(UserDirectory.publicProfilesCollection);

  //#endregion

  //#region Update

  // The uid is part of the key: after a sign-out, another account with the same name, photo and color must still get its profile.
  ({String uid, Map<String, dynamic> profile})? _lastPublishedProfile;

  /// Copies the public fields of the logged [user] to `publicProfiles/{uid}`, which group members read.
  ///
  /// The app calls this on every change of the logged user, so the profiles of existing users fill in
  /// without a migration. It writes only when a value changed since the last write of this session.
  Future<void> publishPublicData(UserFS user) async {
    final String? uid = user.id;
    if (uid == null || uid != FirebaseAuth.instance.currentUser?.uid) return;
    final Map<String, dynamic> profile = UserDirectory.publicProfileFields(user);
    if (_lastPublishedProfile?.uid == uid && mapEquals(profile, _lastPublishedProfile?.profile)) return;
    _lastPublishedProfile = (uid: uid, profile: profile);
    try {
      await _publicProfiles.doc(uid).set(profile);
      Debug.logUploaded("Public profile of logged user updated");
    } catch (error) {
      _lastPublishedProfile = null;
      Debug.logError("Failed to update public profile of logged user: $error");
    }
  }

  /// Creates the user if it does not exist yet.
  /// If the user already exists, it will not be created again and the existing user will be returned.
  /// If the future is wanted of the created object, do `create().future()`.
  /// If the stream is wanted of the created object, do `create().stream()`.
  Future<UserFS?> create() async {
    Debug.logStart("Creating user in Firestore");

    String userId = FirebaseAuth.instance.currentUser!.uid;

    UserFS? dbUser = await fetchSingle([userId]).future<UserFS>();
    Debug.logWarningIf(dbUser != null, "Trying to recreate user that already exists: $userId");
    if (dbUser == null) {
      await documentReference([userId]).set(UserFS());
      Debug.logUploaded("User created: $userId");
    }

    dbUser ??= await fetchSingle([userId]).future<UserFS>();
    Debug.logWarningIf(dbUser == null, "User was not created: $userId");
    return dbUser;
  }

  /// Full update of objects within the collection of the repository given a list of previous document IDs.
  /// If the future is wanted of the updated/created objects, do `set(...).future()`.
  /// If the stream is wanted of the updated/created objects, do `set(...).stream()`.
  @override
  Future<Query<UserFS>> set({required Set<UserFS> objects, List<String>? parentDocumentIds}) async {
    if (objects.any((user) => user.id != FirebaseAuth.instance.currentUser!.uid)) {
      Debug.logError(
        "Trying to update a user that is not the logged one. Logged user: ${FirebaseAuth.instance.currentUser!.uid} | Unexpected users to update: ${objects.where((user) => user.id != FirebaseAuth.instance.currentUser!.uid).map((user) => user.id).toList().join(", ")}",
      );
      // Avoid continuing with the update
      throw Exception("Trying to update a user that is not the logged one.");
    }

    // Throw error if the user is new, UserRepository "set" method must not be used to create users
    if (objects.any((user) => user.id == null)) {
      Debug.logError('Trying to create a user using the method "set". Use the method "create" instead.');
      // Avoid continuing with the update
      throw Exception("Trying to create a user using the method 'set'.");
    }

    return await super.set(objects: objects, parentDocumentIds: parentDocumentIds);
  }

  /// Updates firestore database user to match the firebase authentication user data.
  /// This does not use a "set" because it is not a full update, it is just to keep the data in sync without overwriting the whole document.
  Future<void> updateDatabaseWithFirebaseAuthUserData() {
    UserFS? databaseUser = LoggedUserService().userNotifier.value;
    User? firebaseUser = FirebaseAuth.instance.currentUser;

    if (databaseUser == null || firebaseUser == null) {
      // Avoid continuing with the update
      return Future.value();
    }

    // Check if there are changes to update
    Map<Object, Object?> changes = {};

    if (databaseUser.displayName != firebaseUser.displayName) {
      changes.addAll({"displayName": firebaseUser.displayName});
    }

    if (databaseUser.email != firebaseUser.email) {
      changes.addAll({"email": firebaseUser.email});
    }

    if (databaseUser.photoURL != firebaseUser.photoURL) {
      changes.addAll({"photoURL": firebaseUser.photoURL});
    }

    if (changes.isNotEmpty) {
      // Update the user in Firestore
      return _documentOfLoggedUser()
          .update(changes)
          .then((_) => Debug.logUploaded("Logged user updated in FS with the local data: ${changes.toString()}"))
          .catchError((error) => Debug.logError("Failed to update logged user in FS with the local data: ${changes.toString()}. Error: $error"));
    }

    return Future.value();
  }

  /// Partially updates the user with the new thing and group, and removes the active thing if it is the same as the new thing (if specified in the method parameter)
  Future<void> updateActiveThing({required ThingFS? newThing, required bool removeActiveThingIfEqualsGivenThing}) {
    Map<String, dynamic> fields = UserMutations.setActiveThing(
      user: LoggedUserService().userNotifier.value!,
      newThing: newThing,
      removeActiveThingIfEqualsGivenThing: removeActiveThingIfEqualsGivenThing,
      now: DateTime.now(),
    );
    Object? finalNewThing = fields["activeThing"];
    Object? finalNewGroup = fields["activeThingGroup"];
    return _documentOfLoggedUser()
        .update(fields)
        .then((_) => Debug.logUploaded("Active thing of logged user updated to '$finalNewThing' of group '$finalNewGroup'"))
        .catchError(
          (error) => Debug.logError("Failed to update active thing of logged user updated to '$finalNewThing' of group '$finalNewGroup': $error"),
        );
  }

  Future<void> updateSessionDuration({required Duration newSessionDuration}) {
    Map<String, dynamic> userJson = UserFS(sessionDuration: newSessionDuration, sessionStart: DateTime.now()).toMap();
    return _documentOfLoggedUser()
        .update({"sessionDuration": userJson["sessionDuration"], "sessionStart": userJson["sessionStart"]})
        .then((_) => Debug.logUploaded("Session duration of logged user updated to '$newSessionDuration'"))
        .catchError((error) => Debug.logError("Failed to update session duration of logged user to '$newSessionDuration': $error"));
  }

  Future<void> updateGroupPreference({required String groupId, required bool isPreferred}) {
    Set<String> avoidedGroupsIds = {...(LoggedUserService().userNotifier.value?.avoidedGroups ?? [])};
    if (isPreferred) {
      avoidedGroupsIds.removeWhere((id) => id == groupId);
    } else {
      avoidedGroupsIds.add(groupId);
    }
    return updateAvoidedGroups(avoidedGroupsIds: avoidedGroupsIds);
  }

  /// Updates the avoided groups for the logged user with the given set.
  /// Groups in [avoidedGroupsIds] will be marked as avoided.
  Future<void> updateAvoidedGroups({required Set<String> avoidedGroupsIds}) {
    Map<String, dynamic> userJson = UserFS(avoidedGroups: avoidedGroupsIds).toMap();
    return _documentOfLoggedUser()
        .update({"avoidedGroups": userJson["avoidedGroups"]})
        .then((_) => Debug.logUploaded("Avoided groups of logged user updated to '$avoidedGroupsIds'"))
        .catchError((error) => Debug.logError("Failed to update avoided groups of logged user updated to '$avoidedGroupsIds': $error"));
  }

  /// Updates whether a specific Need is covered for a specific Group.
  ///
  /// If [isCovered] is true, the Need will be removed from the unmet list (covered by default).
  /// If [isCovered] is false, the Need will be added to the unmet list.
  Future<void> updateCoveredNeed({required String groupId, required String needId, required bool isCovered}) {
    Map<String, Set<String>> currentUnmetNeeds = Map<String, Set<String>>.from(LoggedUserService().userNotifier.value?.unmetNeeds ?? {});

    Set<String> groupUnmetNeeds = Set<String>.from(currentUnmetNeeds[groupId] ?? {});

    if (isCovered) {
      groupUnmetNeeds.remove(needId);
    } else {
      groupUnmetNeeds.add(needId);
    }

    // Update the map with the new set, or remove the entry if it's empty
    if (groupUnmetNeeds.isEmpty) {
      currentUnmetNeeds.remove(groupId);
    } else {
      currentUnmetNeeds[groupId] = groupUnmetNeeds;
    }

    return updateUnmetNeeds(newUnmetNeeds: currentUnmetNeeds);
  }

  /// Updates the unmet Needs for a specific Group, replacing all unmet Needs for that Group.
  Future<void> updateUnmetNeedsForGroup({required String groupId, required Set<String> unmetNeedIds}) {
    Map<String, Set<String>> currentUnmetNeeds = Map<String, Set<String>>.from(LoggedUserService().userNotifier.value?.unmetNeeds ?? {});

    if (unmetNeedIds.isEmpty) {
      currentUnmetNeeds.remove(groupId);
    } else {
      currentUnmetNeeds[groupId] = unmetNeedIds;
    }

    return updateUnmetNeeds(newUnmetNeeds: currentUnmetNeeds);
  }

  /// Updates the complete unmet Needs map for the logged user.
  Future<void> updateUnmetNeeds({required Map<String, Set<String>> newUnmetNeeds}) {
    Map<String, dynamic> userJson = UserFS(unmetNeeds: newUnmetNeeds).toMap();
    return _documentOfLoggedUser()
        .update({"unmetGroupNeeds": userJson["unmetGroupNeeds"]})
        .then((_) => Debug.logUploaded("Unmet needs of logged user updated to '$newUnmetNeeds'"))
        .catchError((error) => Debug.logError("Failed to update unmet needs of logged user updated to '$newUnmetNeeds': $error"));
  }

  /// Updates the group avoidance type for the logged user.
  Future<void> updateGroupAvoidanceType({required GroupAvoidanceType newAvoidanceType}) {
    Map<String, dynamic> userJson = UserFS(groupAvoidanceType: newAvoidanceType).toMap();
    return _documentOfLoggedUser()
        .update({"groupAvoidanceType": userJson["groupAvoidanceType"]})
        .then((_) => Debug.logUploaded("Group avoidance type of logged user updated to '$newAvoidanceType'"))
        .catchError((error) => Debug.logError("Failed to update group avoidance type of logged user to '$newAvoidanceType': $error"));
  }

  /// Updates the minimum importance required for the logged user.
  /// Things with importance below this value will be filtered out by the prioritization algorithm.
  Future<void> updateMinimumImportanceRequired({required double newMinimumImportance}) {
    Map<String, dynamic> userJson = UserFS(minimumImportanceRequired: newMinimumImportance).toMap();
    return _documentOfLoggedUser()
        .update({"minimumImportanceRequired": userJson["minimumImportanceRequired"]})
        .then((_) => Debug.logUploaded("Minimum importance required of logged user updated to '$newMinimumImportance'"))
        .catchError((error) => Debug.logError("Failed to update minimum importance required of logged user to '$newMinimumImportance': $error"));
  }

  //#endregion
}
