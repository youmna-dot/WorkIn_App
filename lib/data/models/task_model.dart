// data/models/task_model.dart
import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 3)
class TaskModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String companyName;

  @HiveField(4)
  final dynamic assignedToUserId;

  @HiveField(5)
  final DateTime creationDate;

  @HiveField(6)
  final DateTime deadline;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.companyName,
    required this.assignedToUserId,
    required this.creationDate,
    required this.deadline,
  });

  TaskModel copyWith() {
    return TaskModel(
      id: id,
      title: title,
      description: description,
      companyName: companyName,
      assignedToUserId: assignedToUserId,
      creationDate: creationDate,
      deadline: deadline,
    );
  }
}
