import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:time_manager/models/Task.dart';

class TasksManager {
  static Task? currentlyActiveTask = null;
}

extension TaskExtension on Task {

  bool isCurrentlyActiveTask () {
    return TasksManager.currentlyActiveTask == this;
  }

  Future<void> setIsComplete (completed) async {
    // copy the Task we wish to update, but with updated properties
    Task updatedTask = copyWith(completed: completed);
    try {
      // to update data in DataStore, we again pass an instance of a model to
      // Amplify.DataStore.save()
      await Amplify.DataStore.save(updatedTask);
    } catch (e) {
      print('An error occurred while saving Task: $e');
    }
  }

}