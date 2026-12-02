import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

import '../common/section_card.dart';
import '../common/section_heading.dart';

class ServiceTimelineSection extends StatelessWidget {
  final JobModel job;

  const ServiceTimelineSection({super.key, required this.job});

  String _getStatusTitle(String status) {
    switch (status) {
      case JobStatus.pending:
        return 'Request Submitted';
      case JobStatus.accepted:
        return 'Technician Accepted';
      case JobStatus.onWay:
        return 'Technician on the Way';
      case JobStatus.arrived:
        return 'Technician Arrived';
      case JobStatus.inProgress:
        return 'Work Started';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.cancelled:
        return 'Request Cancelled';
      case JobStatus.disputed:
        return 'Request Disputed';
      default:
        return status;
    }
  }

  String _formatTime(DateTime? date) {
    if (date == null) return 'Time unavailable';

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final events = job.statusHistory.isNotEmpty
        ? job.statusHistory
              .map(
                (event) => TimelineEvent(
                  title: _getStatusTitle(event.status),
                  time: _formatTime(event.at),
                ),
              )
              .toList()
        : [
            TimelineEvent(
              title: _getStatusTitle(job.status),
              time: _formatTime(job.createdAt),
            ),
          ];

    return SectionCard(
      child: Column(
        children: [
          const SectionHeading(
            icon: Icons.access_time,
            title: 'Service Timeline',
          ),
          const SizedBox(height: 12),
          ...List.generate(events.length, (index) {
            return TimelineItem(
              event: events[index],
              isLast: index == events.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

class TimelineEvent {
  const TimelineEvent({required this.title, required this.time});

  final String title;
  final String time;
}

class TimelineItem extends StatelessWidget {
  const TimelineItem({super.key, required this.event, required this.isLast});

  final TimelineEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 29,
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!isLast)
                  Positioned(
                    top: 15,
                    bottom: -14,
                    child: Container(width: 2, color: ColorsApp.borderColor),
                  ),
                Container(
                  width: 15,
                  height: 15,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD9E6FF),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: ColorsApp.accentBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              event.title,
              style: TextStyle(
                fontSize: 10,
                color: ColorsApp.primaryColor,
                fontWeight: isLast ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            event.time,
            style: TextStyle(
              fontSize: 9,
              color: isLast ? ColorsApp.accentBlue : ColorsApp.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
