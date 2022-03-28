import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/utils/debug.dart';

class Utils {
  static String userId = "";

  static Future<UserData> getUserData() async {
    List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));
    if (userData.isEmpty) {
      return UserData(user: Utils.userId);
    } else if (userData.length > 1) {
      Debug.logError("More than one (${userData.length}) userData entry found for the user '${Utils.userId}'");
    }
    return userData.first;
  }

  static Future<Task> getNewTaskToDo(UserData userData) async {
    List<Task> possibleTasks = await Amplify.DataStore.query(
      Task.classType,
      where: Task.CREATOR.eq(Utils.userId).and(Task.COMPLETED.eq(false)),
      sortBy: [Task.PRIORITY.descending(), Task.LASTREJECTION.ascending()],
    );
    possibleTasks.removeWhere((element) => element.durationMin != null && element.durationMin!.getDateTime().millisecondsSinceEpoch > getRemainingSessionTime(userData).inMilliseconds);
    return possibleTasks.first;
  }

  static Duration getRemainingSessionTime(UserData userData) {
    int sessionDurationMilliseconds = userData.maxSessionDuration!.getDateTime().millisecondsSinceEpoch;
    DateTime sessionEndDateTime = userData.sessionStart!.getDateTimeInUtc().add(Duration(milliseconds: sessionDurationMilliseconds));
    int remainingTimeMilliseconds = sessionEndDateTime.subtract(Duration(milliseconds: DateTime.now().millisecondsSinceEpoch)).millisecondsSinceEpoch;
    Duration remainingTime = Duration(milliseconds: remainingTimeMilliseconds);
    return remainingTime;
  }


}