import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/extensions/iterable_extensions.dart';
import 'package:time_manager/poy/utils/debug.dart';

class Utils {
  static String user = "";

  // Used to consider (for instance) 2 minutes remaining as session time as "infinite", because at that point, almost no tasks can be done so a new "session time" should be configured
  static num get lowerSessionTimeThresholdMilliseconds => 250000; //* < 5 minutes */

  static Future<UserData> getUserData() async {
    List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.user));
    if (userData.isEmpty) {
      return UserData(user: Utils.user);
    } else if (userData.length > 1) {
      Debug.logError("More than one (${userData.length}) userData entry found for the user '${Utils.user}'");
    }
    return userData.first;
  }

  static Future<Task?> getNewTaskToDo(UserData userData) async {
    List<Task> possibleTasks = await Amplify.DataStore.query(
      Task.classType,
      where: Task.CREATOR.eq(Utils.user).and(Task.COMPLETED.eq(false)),
      sortBy: [Task.PRIORITY.descending(), Task.LASTREJECTION.ascending()],
    );
    int remainingSessionTimeMilliseconds = getRemainingSessionTime(userData).inMilliseconds;
    if (remainingSessionTimeMilliseconds > lowerSessionTimeThresholdMilliseconds) {
      possibleTasks.removeWhere((element) => element.durationMin != null && element.durationMin!.getDateTime().millisecondsSinceEpoch > remainingSessionTimeMilliseconds);
    }
    return possibleTasks.firstOrNull();
  }

  static Duration getRemainingSessionTime(UserData userData) {
    try {
      int sessionDurationMilliseconds = userData.maxSessionDuration!.getDateTime().millisecondsSinceEpoch;
      DateTime sessionEndDateTime = userData.sessionStart!.getDateTimeInUtc().add(Duration(milliseconds: sessionDurationMilliseconds));
      int remainingTimeMilliseconds = sessionEndDateTime.subtract(Duration(milliseconds: DateTime.now().millisecondsSinceEpoch)).millisecondsSinceEpoch;
      Duration remainingTime = Duration(milliseconds: remainingTimeMilliseconds);
      return remainingTime;
    } catch (e) {
      return const Duration(milliseconds: -1);
    }
  }

  static Task getNewTask() {
    return Task(
      creator: user,
      completed: false,
      name: "",
    );
  }

}
