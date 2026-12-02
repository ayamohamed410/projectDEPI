import 'package:final_depi/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import '../common/section_card.dart';
import '../common/status_badge.dart';
import 'package:final_depi/features/jobs/job_model.dart';

class BookingReferenceSection extends StatelessWidget {
  final JobModel job;

  const BookingReferenceSection({super.key, required this.job});

  String _getStatusText() {
    switch (job.status) {
      case JobStatus.pending:
        return 'Pending';
      case JobStatus.accepted:
        return 'Accepted';
      case JobStatus.onWay:
        return 'On the way';
      case JobStatus.arrived:
        return 'Arrived';
      case JobStatus.inProgress:
        return 'In progress';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.cancelled:
        return 'Cancelled';
      case JobStatus.disputed:
        return 'Disputed';
      default:
        return 'Unknown';
    }
  }

  IconData _getStatusIcon() {
    switch (job.status) {
      case JobStatus.completed:
        return Icons.check_circle;
      case JobStatus.cancelled:
        return Icons.cancel;
      case JobStatus.disputed:
        return Icons.warning;
      case JobStatus.pending:
        return Icons.hourglass_empty;
      default:
        return Icons.access_time;
    }
  }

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

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${months[date.month - 1]} ${date.day}, '
        '${date.year} • $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'BOOKING REFERENCE',
                  style: TextStyle(
                    fontSize: 9,
                    color: ColorsApp.secondaryText,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              StatusBadge(
                text: _getStatusText(),
                icon: _getStatusIcon(),
                foregroundColor: ColorsApp.accentBlue,
                backgroundColor: ColorsApp.blueColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  '#${job.requestNumber.isNotEmpty ? job.requestNumber : job.id}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ColorsApp.primaryColor,
                  ),
                ),
              ),
              Text(
                _formatDate(job.createdAt),
                style: const TextStyle(
                  fontSize: 9,
                  color: ColorsApp.secondaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
