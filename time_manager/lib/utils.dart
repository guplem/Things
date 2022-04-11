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
      name: taskDefaults.name,
      creator: user,
      completed: taskDefaults.completed,
    );
  }

}

class taskDefaults {

  // Whenever a "..._DB" ecists in the name, indicates that that is the value to store, by default, in the database, not to use in flutter
  // But the flutter default value can be stored in the database if if no field ended in _DB exists for it

  static const String name = '';
  static const bool completed = false;
  static const double priority = 1;

  static const DateTime? lastRejection = null; // It will possibly need a "..._DB" of type "TemporalTime" in the future

  static const String? description_DB = null;
  static final String description = description_DB == null? '' : description_DB!;

  static const TemporalTime? durationMin_DB = null;
  static final Duration? durationMin = durationMin_DB == null ? null : Duration(milliseconds: durationMin_DB!.getDateTime().millisecondsSinceEpoch);
  static const TemporalTime? durationMax_DB = null;
  static final Duration? durationMax = durationMax_DB == null ? null : Duration(milliseconds: durationMax_DB!.getDateTime().millisecondsSinceEpoch);
}
