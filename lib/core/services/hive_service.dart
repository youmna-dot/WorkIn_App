// core/services/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workin/data/models/job_model.dart';
import 'package:workin/data/models/task_model.dart';
import 'package:workin/data/models/user_model.dart';

class HiveService {
  HiveService._privateConstructor();
  static final HiveService _instance = HiveService._privateConstructor();
  static HiveService get instance => _instance;

  static const String _usersBoxName = 'usersBox';
  static const String _authBoxName = 'authBox';
  static const String _jobsBoxName = 'jobsBox';
  static const String _tasksBoxName = 'tasksBox';
  static const String _cachedTasksBoxName = 'cachedTasksBox';

  Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    Hive.registerAdapter(UserTypeAdapter());
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(JobModelAdapter());
    Hive.registerAdapter(TaskModelAdapter());
    Hive.registerAdapter(JobTypeAdapter()); 

    // Open boxes
    await Hive.openBox<UserModel>(_usersBoxName);
    await Hive.openBox<JobModel>(_jobsBoxName);
    await Hive.openBox<TaskModel>(_tasksBoxName);
    await Hive.openBox(_authBoxName);
    await Hive.openBox<TaskModel>(_cachedTasksBoxName);
  }

  Box<UserModel> getUsersBox() => Hive.box<UserModel>(_usersBoxName);
  Box<JobModel> getJobsBox() => Hive.box<JobModel>(_jobsBoxName);
  Box<TaskModel> getTasksBox() => Hive.box<TaskModel>(_tasksBoxName);
  Box getAuthBox() => Hive.box(_authBoxName);
  Box<TaskModel> getCachedTasksBox() => Hive.box<TaskModel>(_cachedTasksBoxName);

  Future<void> closeBoxes() async {
    await getUsersBox().close();
    await getAuthBox().close();
    await getJobsBox().close();
    await getTasksBox().close();
    await getCachedTasksBox().close();
  }
}
