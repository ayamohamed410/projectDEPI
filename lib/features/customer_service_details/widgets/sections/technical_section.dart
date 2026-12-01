import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/customer_request_status/data/technician_status_repository.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

import '../common/section_card.dart';

class TechnicianSection extends StatefulWidget {
  final JobModel job;

  const TechnicianSection({super.key, required this.job});

  @override
  State<TechnicianSection> createState() => _TechnicianSectionState();
}

class _TechnicianSectionState extends State<TechnicianSection> {
  final TechnicianStatusRepository _repository = TechnicianStatusRepository();

  late Future<TechnicianStatusInfo?> _technicianFuture;

  @override
  void initState() {
    super.initState();

    _technicianFuture = widget.job.technicianId.isEmpty
        ? Future.value(null)
        : _repository.fetchTechnicianById(widget.job.technicianId);
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: FutureBuilder<TechnicianStatusInfo?>(
        future: _technicianFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Text(
              'Could not load technician information',
              style: TextStyle(fontSize: 11),
            );
          }

          final technician = snapshot.data;

          if (technician == null) {
            return const Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: ColorsApp.blueColor,
                  child: Icon(
                    Icons.person,
                    color: ColorsApp.primaryColor,
                    size: 25,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No technician assigned yet',
                    style: TextStyle(
                      fontSize: 12,
                      color: ColorsApp.secondaryText,
                    ),
                  ),
                ),
              ],
            );
          }

          return Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: ColorsApp.blueColor,
                child: Icon(
                  Icons.person,
                  color: ColorsApp.primaryColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      technician.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ColorsApp.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${technician.specialization} • '
                      '${technician.experience} experience',
                      style: const TextStyle(
                        fontSize: 9,
                        color: ColorsApp.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
