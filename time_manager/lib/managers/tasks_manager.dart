import 'package:time_manager/models/Task.dart';

class TaskManager {
  static Task? currentlyActiveTask;
}

extension TaskExtension on Task {
  bool isCurrentlyActiveTask () {
    return TaskManager.currentlyActiveTask == this;
  }
}