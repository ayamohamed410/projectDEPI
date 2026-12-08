import 'package:final_depi/features/technician_home/widgets/technician_info.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/Technician/presentation/bloc/incoming_requests/incoming_requests_bloc.dart';
import 'package:final_depi/features/technician_home/widgets/home_request_card.dart';

import 'package:final_depi/features/jobs/job_model.dart';
import 'package:final_depi/features/jobs/jobs_repository.dart';

class TechnicianHome extends StatelessWidget {
  final VoidCallback onReviewInbox;
  final VoidCallback onOpenProfile;

  const TechnicianHome({
    super.key,
    required this.onReviewInbox,
    required this.onOpenProfile,
  });

  static final JobsRepository _jobsRepository = JobsRepository();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: ColorsApp.background,
      appBar: AppBar(
        backgroundColor: ColorsApp.blue,
        title: const Text('Technician Home', style: TextStyle(fontSize: 14)),
        elevation: 22,
        actions: [
          Padding(
            padding: const EdgeInsets.all(11),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.black,
              child: IconButton(
                icon: const Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 18,
                ),
                onPressed: onOpenProfile,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildTechnicianInfo(uid),

              const SizedBox(height: 10),

              if (uid == null)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Please sign in to view your dashboard.'),
                  ),
                )
              else
                StreamBuilder<List<JobModel>>(
                  stream: _jobsRepository.watchTechnicianJobs(uid),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text('Could not load dashboard statistics.'),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final jobs = snapshot.data ?? [];

                    final now = DateTime.now();

                    final completedToday = jobs.where((job) {
                      if (!job.isCompleted || job.closedAt == null) {
                        return false;
                      }

                      final completedAt = job.closedAt!.toLocal();

                      return completedAt.year == now.year &&
                          completedAt.month == now.month &&
                          completedAt.day == now.day;
                    }).length;

                    final activeJobs = jobs
                        .where((job) => job.isActive)
                        .toList();

                    //  rating
                    final ratedJobs = jobs
                        .where((job) => job.rating != null)
                        .toList();

                    final averageRating = ratedJobs.isEmpty
                        ? null
                        : ratedJobs.fold<double>(
                                0,
                                (total, job) => total + job.rating!,
                              ) /
                              ratedJobs.length;

                    final JobModel? ongoingJob = activeJobs.isEmpty
                        ? null
                        : activeJobs.first;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildStatistics(
                          completedToday: completedToday,
                          activeCount: activeJobs.length,
                          activeJob: ongoingJob,
                          averageRating: averageRating,
                          reviewsCount: ratedJobs.length,
                        ),

                        const SizedBox(height: 29),

                        buildOngoingJob(context, ongoingJob),
                      ],
                    );
                  },
                ),

              const SizedBox(height: 18),

              BlocBuilder<IncomingRequestsBloc, IncomingRequestsState>(
                builder: (context, state) {
                  final requests = state.requests;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Incoming Requests',
                            style: TextStyle(
                              fontSize: 19,
                              letterSpacing: 0.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xffDCE9FF),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${requests.length}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: onReviewInbox,
                            child: const Text('See all'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      if ((state.status == IncomingRequestsStatus.initial ||
                              state.status == IncomingRequestsStatus.loading) &&
                          requests.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (state.status == IncomingRequestsStatus.error &&
                          requests.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Text(
                                state.errorMessage ?? 'Could not load requests',
                                textAlign: TextAlign.center,
                              ),
                              TextButton(
                                onPressed: () {
                                  context.read<IncomingRequestsBloc>().add(
                                    const RetryIncomingRequests(),
                                  );
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      else if (requests.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 35,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No incoming requests yet',
                                style: TextStyle(
                                  color: Color(0xff17233F),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        buildHomeRequestCard(context, requests.first),
                    ],
                  );
                },
              ),

              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}
