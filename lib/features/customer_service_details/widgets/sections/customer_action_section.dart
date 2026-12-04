import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/rating_and_review/screens/rating_and_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:final_depi/features/jobs/jobs_repository.dart';

class CustomerActionsSection extends StatelessWidget {
  const CustomerActionsSection({super.key, required this.job, this.onHomeTap});
  final VoidCallback? onHomeTap;
  final JobModel job;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<JobModel>>(
      stream: JobsRepository().watchCustomerJobs(),
      builder: (context, snapshot) {
        final hasRated =
            job.rating != null ||
            (snapshot.data ?? []).any(
              (item) => item.id == job.id && item.rating != null,
            );

        if (!job.isCompleted || hasRated) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      RatingReviewScreen(job: job, onHomeTap: onHomeTap),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsApp.primaryColor,
              foregroundColor: ColorsApp.whiteColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            icon: const Icon(Icons.star_rounded, size: 18),
            label: const Text(
              'Rate Your Experience',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }
}
