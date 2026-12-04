import 'package:final_depi/app/routes/route_screen_name.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

Widget buildHomeRequestCard(BuildContext context, JobModel job) {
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle, size: 9, color: Colors.orange),
            const SizedBox(width: 7),
            const Text(
              'NEW REQUEST',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const Spacer(),
            Text(
              job.requestNumber.isEmpty ? job.id : job.requestNumber,
              style: const TextStyle(fontSize: 11, color: Color(0xff555B65)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          job.diagnosisTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xff17233F),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          job.customerName.isEmpty ? 'Customer' : job.customerName,
          style: const TextStyle(fontSize: 13, color: Color(0xff44474D)),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 15,
              color: Colors.grey,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                job.customerArea.isEmpty
                    ? 'Location not provided'
                    : job.customerArea,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xff44474D)),
              ),
            ),
          ],
        ),
        if (job.problemDescription.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            job.problemDescription,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xff44474D)),
          ),
        ],
        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                RouteScreenName.requestDetailsScreen,
                arguments: job,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff17233F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('View Details', style: TextStyle(fontSize: 15)),
          ),
        ),
      ],
    ),
  );
}
