



// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
// MANDATORY PARTS (rename each line for each model)
part 'user_profile_basic_data.freezed.dart';
part 'user_profile_basic_data.g.dart';
// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserProfileBasicData with _$UserProfileBasicData {
  const factory UserProfileBasicData({
    final String? name,
    required final String id,
    final String? photoUrl,
  }) = _UserProfileBasicData;

  // UserProfileBasicData({this.name, required this.id, this.photoUrl});

  factory UserProfileBasicData.fromJson(Map<String, Object?> json) => _$UserProfileBasicDataFromJson(json);
}