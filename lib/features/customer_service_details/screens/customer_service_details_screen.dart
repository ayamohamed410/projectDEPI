import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/customer_service_details/widgets/sections/booking_reference_section.dart';
import 'package:final_depi/features/customer_service_details/widgets/sections/customer_action_section.dart';
import 'package:final_depi/features/customer_service_details/widgets/sections/job_visual_evidence_section.dart';
import 'package:final_depi/features/customer_service_details/widgets/sections/scope_diagnosis_section.dart';
import 'package:final_depi/features/customer_service_details/widgets/sections/service_timline_section.dart';
import 'package:final_depi/features/customer_service_details/widgets/sections/technical_section.dart';
import 'package:final_depi/features/customer_settings/screens/customer_settings_screens.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:final_depi/features/jobs/jobs_repository.dart';
import 'package:flutter/material.dart';

class CustomerServiceDetailsScreen extends StatefulWidget {
  const CustomerServiceDetailsScreen({
    super.key,
    required this.job,
    this.onHomeTap,
  });

  final JobModel job;
  final VoidCallback? onHomeTap;

  @override
  State<CustomerServiceDetailsScreen> createState() =>
      _CustomerServiceDetailsScreenState();
}

class _CustomerServiceDetailsScreenState
    extends State<CustomerServiceDetailsScreen> {
  bool _dialogOpen = false;
  bool _handledCompletionRequest = false;

  late final Stream<JobModel?> _jobStream;

  @override
  void initState() {
    super.initState();
    _jobStream = JobsRepository().watchJob(widget.job.id);
  }

  void _showCompletionDialog(JobModel job) {
    if (_dialogOpen || _handledCompletionRequest) return;

    _dialogOpen = true;
    _handledCompletionRequest = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _dialogOpen = false;
        return;
      }

      final reasonController = TextEditingController();
      var showIssueForm = false;
      var isSubmitting = false;
      String? submissionError;

      try {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return StatefulBuilder(
              builder: (dialogContext, setDialogState) {
                Future<void> submit() async {
                  if (isSubmitting) return;
                  final reason = reasonController.text.trim();
                  if (showIssueForm && reason.isEmpty) {
                    setDialogState(() {
                      submissionError = 'Please describe the problem.';
                    });
                    return;
                  }

                  setDialogState(() {
                    isSubmitting = true;
                    submissionError = null;
                  });

                  try {
                    final repository = JobsRepository();
                    if (showIssueForm) {
                      await repository.reportIssue(job.id, reason);
                    } else {
                      await repository.confirmCompletion(job.id);
                    }

                    if (!dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop();
                  } catch (error) {
                    if (!dialogContext.mounted) return;
                    setDialogState(() {
                      isSubmitting = false;
                      // Show the error INSIDE the dialog, not behind it.
                      submissionError =
                          'Could not submit your response. Please try again.\n$error';
                    });
                  }
                }

                return AlertDialog(
                  title: Text(
                    showIssueForm ? 'Report a Problem' : 'Service Completion',
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showIssueForm)
                          TextField(
                            controller: reasonController,
                            enabled: !isSubmitting,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              hintText: 'Describe the problem...',
                              border: OutlineInputBorder(),
                            ),
                          )
                        else
                          const Text(
                            'Has the technician completed the service?',
                          ),
                        if (submissionError != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            submissionError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                        if (isSubmitting) ...[
                          const SizedBox(height: 12),
                          const Center(child: CircularProgressIndicator()),
                        ],
                      ],
                    ),
                  ),
                  actions: [
                    if (!showIssueForm)
                      TextButton(
                        onPressed: isSubmitting
                            ? null
                            : () => setDialogState(() {
                                showIssueForm = true;
                                submissionError = null;
                              }),
                        child: const Text('No, there is a problem'),
                      ),
                    if (showIssueForm)
                      TextButton(
                        onPressed: isSubmitting
                            ? null
                            : () => setDialogState(() {
                                showIssueForm = false;
                                submissionError = null;
                              }),
                        child: const Text('Back'),
                      ),
                    ElevatedButton(
                      onPressed: isSubmitting ? null : submit,
                      child: Text(showIssueForm ? 'Submit' : 'Yes, completed'),
                    ),
                  ],
                );
              },
            );
          },
        );
      } finally {
        reasonController.dispose();
        _dialogOpen = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsApp.background,
      appBar: AppBar(
        backgroundColor: ColorsApp.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          color: ColorsApp.primaryColor,
        ),
        title: const Text(
          'Customer Service Details',
          style: TextStyle(
            color: ColorsApp.primaryColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              tooltip: 'Settings',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CustomerSettingsScreen(),
                  ),
                );
              },
              icon: const CircleAvatar(
                radius: 13,
                backgroundColor: ColorsApp.primaryColor,
                child: Icon(
                  Icons.person_outline,
                  size: 17,
                  color: ColorsApp.whiteColor,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: StreamBuilder<JobModel?>(
          stream: _jobStream,
          initialData: widget.job,
          builder: (context, snapshot) {
            final currentJob = snapshot.data ?? widget.job;

            if (currentJob.completionRequested) {
              _showCompletionDialog(currentJob);
            } else {
              _handledCompletionRequest = false;
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                BookingReferenceSection(job: currentJob),
                const SizedBox(height: 12),
                TechnicianSection(job: currentJob),
                const SizedBox(height: 12),
                ScopeDiagnosisSection(job: currentJob),
                const SizedBox(height: 12),
                JobVisualEvidenceSection(job: currentJob),
                const SizedBox(height: 12),
                ServiceTimelineSection(job: currentJob),
                const SizedBox(height: 16),
                CustomerActionsSection(
                  job: currentJob,
                  onHomeTap: widget.onHomeTap,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
