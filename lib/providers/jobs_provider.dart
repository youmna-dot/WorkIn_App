// providers/jobs_provider.dart
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:workin/data/models/job_model.dart';
import 'package:workin/data/models/task_model.dart';
import 'package:workin/data/models/user_model.dart';
import 'package:workin/data/repositories/job_repository.dart';

enum JobState { initial, loading, success, error }

class JobProvider extends ChangeNotifier {
  final JobRepository _jobRepository = JobRepository();
  UserModel? _currentUser;

  JobState _state = JobState.initial;
  JobState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  List<JobModel> _contracts = [];
  List<JobModel> get contracts => _contracts;

  List<JobModel> _availableJobs = [];
  List<JobModel> get availableJobs => _availableJobs;

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  List<Candidate> _appliedCandidates = [];
  List<Candidate> get appliedCandidates => _appliedCandidates;

  List<JobModel> _postedJobs = [];
  List<JobModel> get postedJobs => _postedJobs;

  List<TaskModel> _assignedTasks = [];
  List<TaskModel> get assignedTasks => _assignedTasks;

  void updateUser(UserModel? user) {
    if (_currentUser?.key != user?.key) {
      _currentUser = user;
      fetchAllData();
    }
  }

  void _setState(JobState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> fetchAllData() async {
    if (_currentUser == null) return;
    _setState(JobState.loading);

    final connectivityResult = await (Connectivity().checkConnectivity());
    _isOnline = connectivityResult != ConnectivityResult.none;

    try {
      if (_currentUser!.userType == UserType.freelancer) {
        if (_isOnline) {
          final allJobs = await _jobRepository.fetchAvailableJobs();
          _contracts = await _jobRepository.fetchContracts(_currentUser!);
          _availableJobs = allJobs.where((job) {
            final isContracted = _contracts.any((c) => c.id == job.id);
            return !isContracted;
          }).toList();
          _tasks = await _jobRepository.fetchTasksForUser(_currentUser!.key);
        } else {
          _tasks = await _jobRepository.fetchCachedTasks();
          _availableJobs = [];
          _contracts = [];
        }
      } else if (_currentUser!.userType == UserType.companyOwner) {
        if (!_isOnline) {
          throw Exception("Company features require an internet connection.");
        }
        final companyName = _currentUser!.companyName!;
        _postedJobs = await _jobRepository.fetchPostedJobs(companyName);
        _assignedTasks = await _jobRepository.fetchAssignedTasks(companyName);
        _appliedCandidates = await _jobRepository.fetchAppliedCandidates(companyName);
        _contracts = await _jobRepository.fetchContracts(_currentUser!);
      }

      _setState(JobState.success);
    } catch (e) {
      _errorMessage = e.toString().replaceAll("Exception: ", "");
      _setState(JobState.error);
    }
  }

  Future<void> postJob({
    required String title,
    required String description,
    required JobType jobType,
    double? monthlyRate,
    double? hourlyRate,
  }) async {
    if (_currentUser?.companyName == null) return;
    await _jobRepository.postJob(
      title: title,
      description: description,
      companyName: _currentUser!.companyName!,
      jobType: jobType,
      monthlyRate: monthlyRate,
      hourlyRate: hourlyRate,
    );
    await fetchAllData();
  }

  Future<void> applyToJob(String jobId) async {
    if (_currentUser == null) return;
    await _jobRepository.applyToJob(jobId, _currentUser!.key);
    await fetchAllData();
  }

  Future<void> cancelApplication(String jobId) async {
    if (_currentUser == null) return;
    await _jobRepository.cancelApplication(jobId, _currentUser!.key);
    await fetchAllData();
  }

  Future<void> acceptCandidate(String jobId, dynamic candidateId) async {
    await _jobRepository.acceptCandidate(jobId, candidateId);
    await fetchAllData();
  }

  Future<void> refuseCandidate(String jobId, dynamic candidateId) async {
    await _jobRepository.refuseCandidate(jobId, candidateId);
    await fetchAllData();
  }

  Future<void> assignTask({
    required String title,
    required String description,
    required dynamic assignedToUserId,
    required DateTime deadline,
  }) async {
    if (_currentUser?.companyName == null) return;
    await _jobRepository.assignTask(
      title: title,
      description: description,
      companyName: _currentUser!.companyName!,
      assignedToUserId: assignedToUserId,
      deadline: deadline,
    );
    await fetchAllData();
  }
}
