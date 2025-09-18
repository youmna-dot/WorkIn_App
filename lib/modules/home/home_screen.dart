// modules/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart' hide TextDirection; // Hide TextDirection from intl
import 'package:provider/provider.dart';
import 'package:workin/core/services/hive_service.dart';
import 'package:workin/data/models/job_model.dart';
import 'package:workin/data/models/task_model.dart';
import 'package:workin/data/models/user_model.dart';
import 'package:workin/data/repositories/job_repository.dart';
import 'package:workin/l10n/app_localizations.dart';
import 'package:workin/modules/auth/login/login_screen.dart';
import 'package:workin/modules/jobs/post_job_screen.dart';
import 'package:workin/modules/tasks/assign_task_screen.dart';
import 'package:workin/providers/auth_provider.dart';
import 'package:workin/providers/jobs_provider.dart';
import 'package:workin/providers/locale_provider.dart';

class HomeScreen extends StatelessWidget {
  final UserModel user;
  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final bool isFreelancer = user.userType == UserType.freelancer;
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<JobProvider>(context, listen: false).updateUser(user);
    });

    final String appBarTitle = isFreelancer
        ? (user.fullName ?? l10n.freelancer)
        : (user.companyName ?? l10n.company);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        body: Directionality(
          textDirection: localeProvider.locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                elevation: 1,
                toolbarHeight: 110,
                backgroundColor: Colors.blue[800],
                automaticallyImplyLeading: false,
                pinned: true,
                flexibleSpace: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                appBarTitle,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.translate, color: Colors.white),
                              tooltip: l10n.switchLanguage,
                              onPressed: () {
                                localeProvider.setLocale(
                                  localeProvider.locale.languageCode == 'ar'
                                      ? const Locale('en')
                                      : const Locale('ar'),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.logout, color: Colors.white),
                              onPressed: () async {
                                await Provider.of<AuthProvider>(context, listen: false).logout();
                                if (context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                                    (route) => false,
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      Consumer<JobProvider>(
                        builder: (context, provider, child) {
                          if (!provider.isOnline) {
                            return Container(
                              width: double.infinity,
                              color: Colors.orange.shade800,
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                l10n.offlineMode,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                ),
                bottom: TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.blue[200],
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  unselectedLabelStyle: GoogleFonts.poppins(),
                  tabs: isFreelancer
                      ? [
                          Tab(icon: const Icon(Icons.work_outline), text: l10n.jobsTab),
                          Tab(icon: const Icon(Icons.task_alt_outlined), text: l10n.myTasksTab),
                          Tab(icon: const Icon(Icons.article_outlined), text: l10n.contractsTab),
                        ]
                      : [
                          Tab(icon: const Icon(Icons.business_center_outlined), text: l10n.myJobsTab),
                          Tab(icon: const Icon(Icons.people_outline), text: l10n.candidatesTab),
                          Tab(icon: const Icon(Icons.article_outlined), text: l10n.contractsTab),
                        ],
                ),
              ),
              SliverFillRemaining(
                child: Consumer<JobProvider>(
                  builder: (context, provider, child) {
                    if (provider.state == JobState.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (provider.state == JobState.error) {
                      return _buildErrorState(provider.errorMessage!, () => provider.fetchAllData(), l10n);
                    }
                    return TabBarView(
                      children: isFreelancer
                          ? [
                              _buildJobsList(provider, user, l10n),
                              _buildFreelancerTasksList(provider, l10n),
                              _buildContractsList(provider, isFreelancer, l10n),
                            ]
                          : [
                              _buildPostedJobsList(provider, l10n),
                              _buildCandidatesList(provider, l10n),
                              _buildContractsList(provider, isFreelancer, l10n),
                            ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: isFreelancer ? null : _buildFab(context, l10n),
      ),
    );
  }

  Widget _buildFab(BuildContext context, AppLocalizations l10n) {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    return FloatingActionButton(
      onPressed: () {
        final hasContracts = jobProvider.contracts.isNotEmpty;
        if (hasContracts) {
          _showCompanyOptionsBottomSheet(context, l10n);
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const PostJobScreen()));
        }
      },
      backgroundColor: Colors.blue[800],
      tooltip: l10n.addJobTaskTooltip,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  void _showCompanyOptionsBottomSheet(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext dialogContext) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.chooseAction, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.add_business_rounded, color: Colors.blue[800]),
                title: Text(l10n.postNewJob, style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(dialogContext);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PostJobScreen()));
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.assignment_ind_rounded, color: Colors.blue[800]),
                title: Text(l10n.assignTask, style: GoogleFonts.poppins()),
                onTap: () {
                  Navigator.pop(dialogContext);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AssignTaskScreen()));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 80),
            const SizedBox(height: 16),
            Text(
              message,
              style: GoogleFonts.poppins(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobsList(JobProvider provider, UserModel currentUser, AppLocalizations l10n) {
    if (!provider.isOnline) {
      return _buildEmptyState(l10n.jobsUnavailableOffline, Icons.wifi_off);
    }
    if (provider.availableJobs.isEmpty) {
      return _buildEmptyState(l10n.noJobsFound, Icons.search_off);
    }
    return RefreshIndicator(
      onRefresh: provider.fetchAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: provider.availableJobs.length,
        itemBuilder: (context, index) {
          final job = provider.availableJobs[index];
          final isApplied = job.applicants.contains(currentUser.key);
          return _JobCard(
            job: job,
            isApplied: isApplied,
            onApply: () => provider.applyToJob(job.id),
            onCancel: () => provider.cancelApplication(job.id),
          );
        },
      ),
    );
  }

  Widget _buildFreelancerTasksList(JobProvider provider, AppLocalizations l10n) {
    if (provider.tasks.isEmpty) {
      return _buildEmptyState(
        provider.isOnline ? l10n.noTasksFound : l10n.noTasksCached,
        Icons.task_alt,
      );
    }
    return RefreshIndicator(
      onRefresh: provider.fetchAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: provider.tasks.length,
        itemBuilder: (context, index) => _FreelancerTaskCard(task: provider.tasks[index]),
      ),
    );
  }

  Widget _buildContractsList(JobProvider provider, bool isFreelancer, AppLocalizations l10n) {
    if (!provider.isOnline) {
      return _buildEmptyState(l10n.offlineMessage, Icons.wifi_off);
    }
    if (provider.contracts.isEmpty) {
      return _buildEmptyState(l10n.noContractsFound, Icons.article_outlined);
    }
    final Box<UserModel> usersBox = HiveService.instance.getUsersBox();
    return RefreshIndicator(
      onRefresh: provider.fetchAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: provider.contracts.length,
        itemBuilder: (context, index) {
          final contract = provider.contracts[index];
          List<UserModel?> acceptedUsers = [];
          if (contract.acceptedApplicantIds != null) {
            if (contract.acceptedApplicantIds is List) {
              acceptedUsers = (contract.acceptedApplicantIds as List).map((id) => usersBox.get(id)).toList();
            } else {
              acceptedUsers = [usersBox.get(contract.acceptedApplicantIds)];
            }
          }
          return isFreelancer
              ? _ContractCard(
                  contract: contract,
                  isFreelancer: isFreelancer,
                  contractedUser: acceptedUsers.isNotEmpty ? acceptedUsers.first : null,
                )
              : _CompanyContractCard(
                  contract: contract,
                  acceptedUsers: acceptedUsers,
                );
        },
      ),
    );
  }

  Widget _buildPostedJobsList(JobProvider provider, AppLocalizations l10n) {
    if (provider.postedJobs.isEmpty) {
      return _buildEmptyState(l10n.noPostedJobs, Icons.add_business_outlined);
    }
    return RefreshIndicator(
      onRefresh: provider.fetchAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: provider.postedJobs.length,
        itemBuilder: (context, index) => _PostedJobCard(job: provider.postedJobs[index]),
      ),
    );
  }

  Widget _buildCandidatesList(JobProvider provider, AppLocalizations l10n) {
    if (provider.appliedCandidates.isEmpty) {
      return _buildEmptyState(l10n.noCandidatesFound, Icons.person_search);
    }
    return RefreshIndicator(
      onRefresh: provider.fetchAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: provider.appliedCandidates.length,
        itemBuilder: (context, index) {
          final candidate = provider.appliedCandidates[index];
          return _CandidateCard(
            candidate: candidate,
            onAccept: () => provider.acceptCandidate(candidate.jobId, candidate.user.key),
            onRefuse: () => provider.refuseCandidate(candidate.jobId, candidate.user.key),
          );
        },
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final JobModel job;
  final bool isApplied;
  final VoidCallback onApply;
  final VoidCallback onCancel;

  const _JobCard({required this.job, required this.isApplied, required this.onApply, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String salaryText = job.jobType == JobType.fullTime
        ? "\$${job.monthlyRate?.toStringAsFixed(0) ?? l10n.na}/${l10n.perMonth}"
        : "\$${job.hourlyRate?.toStringAsFixed(0) ?? l10n.na}/${l10n.perHour}";

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(job.title ?? '', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold))),
                Chip(
                  label: Text(job.jobType == JobType.fullTime ? l10n.fullTime : l10n.partTime),
                  backgroundColor: Colors.blue[100],
                  labelStyle: GoogleFonts.poppins(color: Colors.blue[900], fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(job.companyName ?? '', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            Text(job.description ?? '', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600], height: 1.5)),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(salaryText, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[700])),
                ElevatedButton.icon(
                  onPressed: isApplied ? onCancel : onApply,
                  icon: Icon(isApplied ? Icons.cancel_outlined : Icons.send_outlined, size: 18),
                  label: Text(isApplied ? l10n.cancel : l10n.applyNow),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isApplied ? Colors.grey[600] : Colors.blue[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractCard extends StatelessWidget {
  final JobModel contract;
  final bool isFreelancer;
  final UserModel? contractedUser;

  const _ContractCard({required this.contract, required this.isFreelancer, this.contractedUser});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String salaryText = contract.jobType == JobType.fullTime
        ? "\$${contract.monthlyRate?.toStringAsFixed(0) ?? ''}/${l10n.perMonth}"
        : "\$${contract.hourlyRate?.toStringAsFixed(0) ?? ''}/${l10n.perHour}";

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.green[700]!, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.green[100], child: Icon(Icons.check_circle, color: Colors.green[800])),
        title: Text(contract.title ?? '', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        subtitle: Text(
          isFreelancer ? "${l10n.withText} ${contract.companyName ?? ''}" : "${l10n.withText} ${contractedUser?.fullName ?? ''}",
          style: GoogleFonts.poppins(),
        ),
        trailing: salaryText.isNotEmpty ? Text(salaryText, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.green[800])) : null,
      ),
    );
  }
}

class _CompanyContractCard extends StatelessWidget {
  final JobModel contract;
  final List<UserModel?> acceptedUsers;

  const _CompanyContractCard({required this.contract, required this.acceptedUsers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final acceptedNames = acceptedUsers.where((u) => u != null).map((u) => u!.fullName ?? '').where((name) => name.isNotEmpty).toList();
    if (acceptedNames.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.green[700]!, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: Colors.green[100], child: Icon(Icons.person, color: Colors.green[800])),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    acceptedNames.join(', '),
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.work, size: 20, color: Colors.grey[700]),
                const SizedBox(width: 8),
                Text(
                  "${l10n.jobText} ${contract.title ?? ''}",
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PostedJobCard extends StatelessWidget {
  final JobModel job;
  const _PostedJobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Box<UserModel> usersBox = HiveService.instance.getUsersBox();
    List<UserModel?> acceptedUsers = [];
    if (job.isAccepted && job.acceptedApplicantIds != null) {
      if (job.acceptedApplicantIds is List) {
        acceptedUsers = (job.acceptedApplicantIds as List).map((id) => usersBox.get(id)).toList();
      } else {
        acceptedUsers = [usersBox.get(job.acceptedApplicantIds)];
      }
    }

    final acceptedNames = acceptedUsers.where((u) => u != null).map((u) => u!.fullName ?? '').where((name) => name.isNotEmpty).toList();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(job.title ?? '', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold))),
                Chip(
                  label: Text(job.jobType == JobType.fullTime ? l10n.fullTime : l10n.partTime),
                  backgroundColor: Colors.blue[100],
                  labelStyle: GoogleFonts.poppins(color: Colors.blue[900], fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(job.isAccepted ? Icons.check_circle : Icons.hourglass_top, color: job.isAccepted ? Colors.green : Colors.orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    job.isAccepted
                        ? (acceptedNames.isNotEmpty ? "${l10n.contractWith} ${acceptedNames.join(', ')}" : l10n.activeContract)
                        : "${job.applicants.length} ${l10n.applicants}",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  final Candidate candidate;
  final VoidCallback onAccept;
  final VoidCallback onRefuse;

  const _CandidateCard({required this.candidate, required this.onAccept, required this.onRefuse});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(candidate.user.fullName ?? "", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("${l10n.appliedForJob} ${candidate.jobTitle ?? ''}", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700], fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            Text("${l10n.experience} ${candidate.user.yearsOfExperience ?? 0} ${l10n.years}", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onRefuse,
                  child: Text(l10n.refuse, style: GoogleFonts.poppins(color: Colors.red[600])),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(l10n.accept),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FreelancerTaskCard extends StatelessWidget {
  final TaskModel task;
  const _FreelancerTaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDue = task.deadline.isBefore(DateTime.now());
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title ?? '', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("${l10n.fromText} ${task.companyName ?? ''}", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            Text(task.description ?? '', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600], height: 1.5)),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.calendar_today, size: 16, color: isDue ? Colors.red[700] : Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  "${l10n.dueDate} ${DateFormat.yMMMd().format(task.deadline)}",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: isDue ? Colors.red[700] : Colors.grey[800]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}