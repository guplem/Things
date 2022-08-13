// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429
// The use of https://pub.dev/packages/freezed might help

class UserFS {
  UserFS({
    required this.selectedGroup,
  });

  final String selectedGroup;

  UserFS.fromJson(Map<String, Object?> json)
      : this(
          selectedGroup: (json['selectedGroup'] ?? "") as String,
        );

  Map<String, Object?> toJson() {
    return {
      'selectedGroup': selectedGroup,
    };
  }
}
