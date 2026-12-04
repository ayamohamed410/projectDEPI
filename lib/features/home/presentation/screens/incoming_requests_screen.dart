import 'package:final_depi/features/home/presentation/widgets/request_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_depi/features/Technician/presentation/bloc/incoming_requests/incoming_requests_bloc.dart';

import 'package:final_depi/core/theme/app_colors.dart';

class IncomingRequestsScreen extends StatelessWidget {
  final VoidCallback? onBack;

  const IncomingRequestsScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsApp.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          color: ColorsApp.primaryBlue,
          onPressed: onBack ?? () => Navigator.pop(context),
        ),
        title: const Text(
          'Incoming Requests',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: ColorsApp.primaryBlue,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: ColorsApp.primaryBlue,
              child: Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: BlocBuilder<IncomingRequestsBloc, IncomingRequestsState>(
        builder: (context, state) {
          if (state.status == IncomingRequestsStatus.initial ||
              state.status == IncomingRequestsStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: ColorsApp.primaryBlue),
            );
          }

          if (state.status == IncomingRequestsStatus.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 40),
                  const SizedBox(height: 12),
                  Text(state.errorMessage ?? 'Something went wrong'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<IncomingRequestsBloc>().add(
                        const RetryIncomingRequests(),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final requests = state.requests;

          if (state.status == IncomingRequestsStatus.empty ||
              requests.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 55, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No incoming requests yet',
                    style: TextStyle(
                      color: ColorsApp.primaryBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'New requests assigned to you will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: ColorsApp.primaryBlue,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          'New (${requests.length})',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'All Requests',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...requests.map(
                (job) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RequestCard(job: job),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
