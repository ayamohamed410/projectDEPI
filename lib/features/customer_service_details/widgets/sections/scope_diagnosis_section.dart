import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

import '../common/section_card.dart';
import '../common/section_heading.dart';

class ScopeDiagnosisSection extends StatelessWidget {
  final JobModel job;

  const ScopeDiagnosisSection({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            icon: Icons.build_outlined,
            title: 'SCOPE & DIAGNOSIS',
          ),
          const SizedBox(height: 9),
          Text(
            job.diagnosisTitle.isNotEmpty
                ? job.diagnosisTitle
                : 'No issue title provided',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ColorsApp.primaryColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            job.problemDescription.isNotEmpty
                ? job.problemDescription
                : 'No problem description provided.',
            style: const TextStyle(
              fontSize: 10,
              height: 1.5,
              color: ColorsApp.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
