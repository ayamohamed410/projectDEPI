 import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_depi/app/routes/route_screen_name.dart';
import 'package:final_depi/features/home/presentation/widgets/technician_card_widget.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

Widget buildTechnicianInfo(String? uid) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: uid == null
                ? null
                : FirebaseFirestore.instance
                      .collection('users')
                      .doc(uid)
                      .snapshots(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data();

              final technicianName = (data?['name'] ?? 'Technician').toString();

              final specialization = (data?['specialization'] ?? 'Technician')
                  .toString();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,\n$technicianName',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    specialization,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xff44474D),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const Icon(Icons.handyman_outlined, color: Color(0xFF555B65), size: 21),
      ],
    );
  }

  Widget buildStatistics({
    required int completedToday,
    required int activeCount,
    required JobModel? activeJob,
    required double? averageRating,
    required int reviewsCount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TechnicianCard(
                icon: Icons.check_circle_outline,
                iconColor: Colors.blue,
                text1: 'Completed Today',
                text2: '$completedToday Jobs',
                text3: 'Completed today',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TechnicianCard(
                icon: Icons.timelapse_outlined,
                iconColor: Colors.blue,
                text1: 'In Progress',
                text2: '$activeCount Active',
                text3: activeJob == null
                    ? 'No active jobs'
                    : _formatStatus(activeJob.status),
              ),
            ),
          ],
        ),

        TechnicianCard(
          icon: Icons.star_border,
          iconColor: const Color(0xffBB7700),
          text1: 'Rating Score',
          text2: averageRating == null
              ? 'No rating'
              : averageRating.toStringAsFixed(1),
          text3: '$reviewsCount reviews',
        ),
      ],
    );
  }

  Widget buildOngoingJob(BuildContext context, JobModel? job) {
    if (job == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NO ACTIVE JOB',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'You have no active jobs right now.',
              style: TextStyle(fontSize: 15),
            ),
          ],
        ),
      );
    }

    final title = job.diagnosisTitle.isNotEmpty
        ? job.diagnosisTitle
        : 'Service Request';

    final description = job.problemDescription.isNotEmpty
        ? job.problemDescription
        : 'No additional description';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'ONGOING JOB • ${_formatStatus(job.status).toUpperCase()}',
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.2,
                  fontWeight: FontWeight.w700,
                  color: Colors.blue,
                ),
              ),
            ),
            Text(
              job.requestNumber.isNotEmpty ? job.requestNumber : job.id,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF555B65),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.3,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                description,
                style: const TextStyle(color: Color(0xff44474D), fontSize: 14),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      RouteScreenName.technicianActiveJob,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue Active Job',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatStatus(String status) {
    switch (status) {
      case JobStatus.accepted:
        return 'Accepted';
      case JobStatus.onWay:
        return 'On the Way';
      case JobStatus.arrived:
        return 'Arrived';
      case JobStatus.inProgress:
        return 'In Progress';
      default:
        return status;
    }
  }
