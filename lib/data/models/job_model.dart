// data/models/job_model.dart
import 'package:hive/hive.dart';

part 'job_model.g.dart';

@HiveType(typeId: 4)
enum JobType {
  @HiveField(0)
  fullTime,
  @HiveField(1)
  partTime,
}

@HiveType(typeId: 2)
class JobModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String companyName;
  
  @HiveField(4)
  final double? monthlyRate; 
  
  @HiveField(5)
  final double? hourlyRate; 

  @HiveField(6)
  bool isApplied;

  @HiveField(7)
  bool isAccepted;

  @HiveField(8)
  List<dynamic> applicants; 

  @HiveField(9)
  List<dynamic> acceptedApplicantIds; 

  @HiveField(10)
  final JobType jobType;

  JobModel({
    required this.id,
    required this.title,
    required this.description,
    required this.companyName,
    required this.jobType,
    this.monthlyRate,
    this.hourlyRate,
    this.isApplied = false,
    this.isAccepted = false,
    List<dynamic>? applicants,
    List<dynamic>? acceptedApplicantIds, 
  })  : applicants = applicants ?? [],
        acceptedApplicantIds = acceptedApplicantIds ?? []; 
}
