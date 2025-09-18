// data/repositories/job_repository.dart
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:workin/core/services/hive_service.dart';
import 'package:workin/data/models/job_model.dart';
import 'package:workin/data/models/task_model.dart';
import 'package:workin/data/models/user_model.dart';

class Candidate {
  final UserModel user;
  final String jobTitle;
  final String jobId;

  Candidate({required this.user, required this.jobTitle, required this.jobId});
}

class JobRepository {
  final Box<JobModel> _jobsBox = HiveService.instance.getJobsBox();
  final Box<UserModel> _usersBox = HiveService.instance.getUsersBox();
  final Box<TaskModel> _tasksBox = HiveService.instance.getTasksBox();
  final Box<TaskModel> _cachedTasksBox = HiveService.instance.getCachedTasksBox();
  final _uuid = const Uuid();

  // ----------------- Jobs -----------------
  Future<void> postJob({
    required String title,
    required String description,
    required String companyName,
    required JobType jobType,
    double? monthlyRate,
    double? hourlyRate,
  }) async {
    final newJob = JobModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      companyName: companyName,
      jobType: jobType,
      monthlyRate: monthlyRate,
      hourlyRate: hourlyRate,
    );
    await _jobsBox.put(newJob.id, newJob);
  }

  Future<List<JobModel>> fetchAvailableJobs() async {
    return _jobsBox.values.toList();
  }

  Future<List<JobModel>> fetchPostedJobs(String companyName) async {
    return _jobsBox.values.where((job) => job.companyName == companyName).toList();
  }

  // ----------------- Candidates -----------------
  Future<List<Candidate>> fetchAppliedCandidates(String companyName) async {
    final List<Candidate> candidates = [];
    final companyJobs = _jobsBox.values.where(
      (job) => job.companyName == companyName && !job.isAccepted,
    );

    for (var job in companyJobs) {
      for (var applicantId in job.applicants) {
        final user = _usersBox.values.firstWhere((u) => u.key == applicantId);
        candidates.add(
          Candidate(user: user, jobTitle: job.title, jobId: job.id),
        );
      }
    }
    return candidates;
  }

  Future<void> applyToJob(String jobId, dynamic applicantId) async {
    final job = _jobsBox.get(jobId);
    if (job != null && !job.applicants.contains(applicantId)) {
      job.applicants.add(applicantId);
      await job.save();
    }
  }

  Future<void> cancelApplication(String jobId, dynamic applicantId) async {
    final job = _jobsBox.get(jobId);
    if (job != null) {
      job.applicants.remove(applicantId);
      await job.save();
    }
  }

  Future<void> acceptCandidate(String jobId, dynamic candidateId) async {
    final job = _jobsBox.get(jobId);
    if (job != null) {
      job.isAccepted = true;
      if (!job.acceptedApplicantIds.contains(candidateId)) {
        job.acceptedApplicantIds.add(candidateId);
      }
      job.applicants.remove(candidateId);
      await job.save();
    }
  }

  Future<void> refuseCandidate(String jobId, dynamic candidateId) async {
    final job = _jobsBox.get(jobId);
    if (job != null) {
      job.applicants.remove(candidateId);
      await job.save();
    }
  }

  Future<List<JobModel>> fetchContracts(UserModel currentUser) async {
    if (currentUser.userType == UserType.freelancer) {
      return _jobsBox.values
          .where((job) =>
              job.isAccepted && job.acceptedApplicantIds.contains(currentUser.key))
          .toList();
    } else {
      return _jobsBox.values
          .where((job) => job.companyName == currentUser.companyName && job.isAccepted)
          .toList();
    }
  }

  // ----------------- Tasks -----------------
  Future<void> assignTask({
    required String title,
    required String description,
    required String companyName,
    required dynamic assignedToUserId,
    required DateTime deadline,
  }) async {
    final newTask = TaskModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      companyName: companyName,
      assignedToUserId: assignedToUserId,
      creationDate: DateTime.now(),
      deadline: deadline,
    );
    await _tasksBox.put(newTask.id, newTask);
  }

  Future<List<TaskModel>> fetchTasksForUser(dynamic userId) async {
    final liveTasks =
        _tasksBox.values.where((task) => task.assignedToUserId == userId).toList();

    // Cache tasks
    await _cachedTasksBox.clear();
    final Map<String, TaskModel> taskMap = {
      for (var task in liveTasks) task.id: task.copyWith(),
    };
    await _cachedTasksBox.putAll(taskMap);

    return liveTasks;
  }

  Future<List<TaskModel>> fetchCachedTasks() async {
    return _cachedTasksBox.values.toList();
  }

  Future<List<TaskModel>> fetchAssignedTasks(String companyName) async {
    return _tasksBox.values.where((task) => task.companyName == companyName).toList();
  }
}
