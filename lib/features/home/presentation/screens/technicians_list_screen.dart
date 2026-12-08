import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_depi/features/jobs/jobs_repository.dart';
import 'package:final_depi/features/customer_request_status/bloc/request_status_bloc.dart';
import 'package:final_depi/features/customer_request_status/bloc/request_status_event.dart';
import 'package:final_depi/features/customer_request_status/screens/request_status_screen.dart';
import '../../data/technicians_repository.dart';
import '../../logic/technicians_bloc.dart';
import '../widgets/technician_card_widget.dart';
import '../widgets/ai_flow_bottom_nav.dart';

class TechniciansListScreen extends StatelessWidget {
  const TechniciansListScreen({
    super.key,
    this.category = 'Plumbing',
    this.diagnosisTitle,
    this.problemDescription = '',
    this.serviceLocation = '',
    this.onTabSelected,
  });
  final String category;
  final String? diagnosisTitle;
  final String problemDescription;
  final String serviceLocation;
  final ValueChanged<int>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TechniciansBloc(
        FirestoreTechniciansRepository(
          FirebaseFirestore.instance,
          serviceLocation: serviceLocation,
        ),
      )..add(LoadTechnicians(category)),
      child: _TechniciansContent(
        category: category,
        diagnosisTitle: diagnosisTitle,
        problemDescription: problemDescription,
        serviceLocation: serviceLocation,
        onTabSelected: onTabSelected,
      ),
    );
  }
}

class _TechniciansContent extends StatelessWidget {
  const _TechniciansContent({
    required this.category,
    required this.diagnosisTitle,
    required this.problemDescription,
    required this.serviceLocation,
    required this.onTabSelected,
  });
  final String category;
  final String? diagnosisTitle;
  final String problemDescription;
  final String serviceLocation;
  final ValueChanged<int>? onTabSelected;
  static const navy = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AiFlowBottomNav(onTabSelected: onTabSelected),
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Book Service',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.black,
              child: Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final bloc = context.read<TechniciansBloc>();
          bloc.add(LoadTechnicians(category));
          await bloc.stream.firstWhere(
            (state) =>
                state is TechniciansLoaded || state is TechniciansFailure,
          );
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Available Technicians',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Specialty: $category',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text('Matching specialty & governorate'),
                  backgroundColor: Color(0xFFE8EEFD),
                ),
                Chip(label: Text('Same area first')),
              ],
            ),
            const SizedBox(height: 14),
            BlocBuilder<TechniciansBloc, TechniciansState>(
              builder: (context, state) {
                if (state is TechniciansLoading ||
                    state is TechniciansInitial) {
                  return const Padding(
                    padding: EdgeInsets.all(36),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state is TechniciansFailure) {
                  return _message(
                    context,
                    Icons.wifi_off_outlined,
                    state.message,
                    showRetry: true,
                  );
                }
                if (state is TechniciansLoaded) {
                  if (state.technicians.isEmpty) {
                    return _message(
                      context,
                      Icons.person_search_outlined,
                      'No technicians match this specialty and service governorate yet. '
                      'Check that the technician public profiles include governorate and area.',
                    );
                  }
                  return Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${state.technicians.length} matching technician(s)',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...state.technicians.map(
                        (tech) => TechnicianCardWidget(
                          name: tech.name,
                          role: tech.specialization,
                          experience: tech.experience,
                          rating: '—',
                          reviewsCount: '—',
                          distance: tech.sameCustomerArea
                              ? 'Same area'
                              : ((tech.area?.trim().isNotEmpty ?? false)
                                    ? '${tech.area}, ${tech.governorate ?? ''}'
                                    : (tech.governorate ??
                                          'Area not specified')),
                          eta: 'Travel time not available',
                          price: 'Ask for quote',
                          statusText: 'Availability unknown',
                          statusColor: const Color(0xFF64748B),
                          isElite: false,
                          onViewProfile: () => _confirmAndBook(context, tech),
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// A request is created only after the customer confirms a technician.
  /// Navigate only after Firestore confirms the write.
  Future<void> _confirmAndBook(
    BuildContext context,
    TechnicianInfo tech,
  ) async {
    bool submitting = false;
    String? bookingError;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text('Book ${tech.name}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Specialty: ${tech.specialization}\n'
                'Experience: ${tech.experience.isEmpty ? 'Not provided' : tech.experience}\n'
                'Service address: ${serviceLocation.trim().isEmpty ? 'Not provided' : serviceLocation.trim()}\n\n'
                'Send a maintenance request to this technician? '
                'Availability and price will be confirmed by the technician.',
              ),
              if (bookingError != null) ...[
                const SizedBox(height: 12),
                Text(
                  bookingError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      setDialogState(() {
                        submitting = true;
                        bookingError = null;
                      });
                      try {
                        final jobs = JobsRepository();
                        final jobId = await jobs.createBooking(
                          technicianId: tech.id,
                          technicianName: tech.name,
                          technicianSpecialization: tech.specialization,
                          technicianExperience: tech.experience,
                          customerArea: serviceLocation.trim(),
                          diagnosisTitle:
                              diagnosisTitle?.trim().isNotEmpty == true
                              ? diagnosisTitle!.trim()
                              : '$category service request',
                          problemDescription: problemDescription,
                        );
                        if (!dialogContext.mounted) return;
                        Navigator.of(dialogContext).pop();
                        if (!context.mounted) return;
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider<RequestStatusBloc>(
                              create: (_) =>
                                  RequestStatusBloc(jobs)
                                    ..add(LoadRequestById(jobId)),
                              child: const RequestStatusScreen(),
                            ),
                          ),
                        );
                      } catch (error) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() {
                          submitting = false;
                          bookingError = _bookingErrorMessage(error);
                        });
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }

  String _bookingErrorMessage(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Booking was not saved. Please check the Firestore jobs rules '
              'and make sure you are signed in as a customer.';
        case 'unavailable':
          return 'The service is temporarily unavailable. Check your internet '
              'connection and try again.';
        case 'unauthenticated':
          return 'Please sign in before creating a booking.';
      }
      return 'Could not create booking (${error.code}). Please try again.';
    }
    if (error is StateError) {
      return 'Please sign in before creating a booking.';
    }
    return 'Could not create the booking. Please try again.';
  }

  Widget _message(
    BuildContext context,
    IconData icon,
    String text, {
    bool showRetry = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 42),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.blueGrey),
          ),
          if (showRetry) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.read<TechniciansBloc>().add(
                LoadTechnicians(category),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
