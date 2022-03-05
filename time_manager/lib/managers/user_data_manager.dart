import 'dart:math';

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:time_manager/models/Task.dart';
import 'package:time_manager/models/UserData.dart';
import 'package:time_manager/utils.dart';

extension UserDataExtension on UserData {

  Future<void> setCurrentlyActiveTask ({required String id}) async {
    //List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));

    // if (userData.isNotEmpty) {
    //   newUserData = userData.copyWith(selectedTaskId: id);
    // } else {
    //   newUserData = UserData(user: Utils.userId, selectedTaskId: id);
    // }

    UserData newUserData = copyWith(selectedTaskId: id);
    await Amplify.DataStore.save(newUserData);
  }

}