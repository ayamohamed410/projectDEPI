import 'package:final_depi/app/routes/route_screen_name.dart';
import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

class RequestCard extends StatelessWidget {
  final JobModel job;

  const RequestCard({super.key, required this.job});

  String _formatDate(DateTime? date) {
    if (date == null) return 'Recently';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle, size: 8, color: Colors.orange),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'NEW REQUEST',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ),
              const Icon(Icons.calendar_today_outlined, size: 12),
              const SizedBox(width: 4),
              Text(
                _formatDate(job.createdAt),
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: ColorsApp.lightBackground,
                child: Icon(Icons.person, color: ColorsApp.primaryBlue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.diagnosisTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: ColorsApp.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      job.customerName.isEmpty ? 'Customer' : job.customerName,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.customerArea.isEmpty
                          ? 'Location not provided'
                          : job.customerArea,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (job.problemDescription.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ColorsApp.lightBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                job.problemDescription,
                style: const TextStyle(
                  fontSize: 11,
                  color: ColorsApp.primaryBlue,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  RouteScreenName.requestDetailsScreen,
                  arguments: job,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsApp.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('View Request Details'),
            ),
          ),
        ],
      ),
    );
  }
}
