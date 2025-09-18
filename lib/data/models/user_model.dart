// data/models/user_model.dart
import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
enum UserType {
  @HiveField(0)
  freelancer,
  @HiveField(1)
  companyOwner,
}

@HiveType(typeId: 1)
class UserModel extends HiveObject {
  @HiveField(0)
  final String uid; 
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String password;
  @HiveField(3)
  final UserType userType;
  @HiveField(4)
  final String? fullName;
  @HiveField(5)
  final String? jobTitle;
  @HiveField(6)
  final int? yearsOfExperience;
  @HiveField(7)
  final String? cvText;
  @HiveField(8)
  final double? monthlyRate;
  @HiveField(9)
  final double? hourlyRate;
  @HiveField(10)
  final String? companyName;

  UserModel({
    required this.uid,
    required this.email,
    required this.password,
    required this.userType,
    this.fullName,
    this.jobTitle,
    this.yearsOfExperience,
    this.cvText,
    this.monthlyRate,
    this.hourlyRate,
    this.companyName,
  });
}