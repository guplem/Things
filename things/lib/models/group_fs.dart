// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference

class GroupFS {
  GroupFS({
    required this.name,
    required this.members,
  });

  final String name;
  final List<String> members;

  GroupFS.fromJson(Map<String, Object?> json)
      : this(
          name: (json['name'] ?? "") as String,
          members: ((json['members'] ?? []) as List<dynamic>).cast<String>(),
        );

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'members': members,
    };
  }
}
