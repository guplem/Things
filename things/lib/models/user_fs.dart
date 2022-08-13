// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference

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
