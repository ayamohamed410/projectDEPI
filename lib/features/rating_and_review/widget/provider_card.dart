import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/customer_request_status/data/technician_status_repository.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

class ProviderCard extends StatelessWidget {
  final JobModel job;

  const ProviderCard({super.key, required this.job});

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    if (job.technicianId.isEmpty) {
      return _buildCard(
        technicianName: 'No technician assigned',
        specialization: 'Specialization unavailable',
      );
    }

    return FutureBuilder<TechnicianStatusInfo?>(
      future: TechnicianStatusRepository().fetchTechnicianById(
        job.technicianId,
      ),
      builder: (context, snapshot) {
        final technician = snapshot.data;

        return _buildCard(
          technicianName: snapshot.connectionState == ConnectionState.waiting
              ? 'Loading technician...'
              : technician?.name ?? 'Technician unavailable',
          specialization:
              technician?.specialization ?? 'Specialization unavailable',
        );
      },
    );
  }

  Widget _buildCard({
    required String technicianName,
    required String specialization,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorsApp.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorsApp.blueColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'REF: ${job.requestNumber.isNotEmpty ? job.requestNumber : job.id}',
                  style: const TextStyle(
                    color: ColorsApp.greyColor,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: ColorsApp.blueColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: ColorsApp.primaryColor,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      job.isCompleted
                          ? 'Completed ${_formatDate(job.closedAt)}'
                          : 'Service ${job.status}',
                      style: const TextStyle(
                        color: ColorsApp.primaryColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: ColorsApp.blueColor,
                child: Icon(Icons.person, size: 34, color: ColorsApp.greyColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      technicianName,
                      style: const TextStyle(
                        color: ColorsApp.primaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      specialization,
                      style: const TextStyle(
                        color: ColorsApp.greyColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
