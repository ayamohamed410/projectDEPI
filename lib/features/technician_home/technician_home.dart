import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:final_depi/features/technician_home/widgets/home_request_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/home/presentation/widgets/technician_card_widget.dart';
import 'package:final_depi/features/Technician/presentation/bloc/incoming_requests/incoming_requests_bloc.dart';
import 'package:final_depi/app/routes/route_screen_name.dart';

class TechnicianHome extends StatelessWidget {
  /// Switch to the Requests tab inside TechnicianShell.
  final VoidCallback onReviewInbox;

  /// Switch to the Profile tab inside TechnicianShell.
  final VoidCallback onOpenProfile;

  const TechnicianHome({
    super.key,
    required this.onReviewInbox,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: ColorsApp.background,
      appBar: AppBar(
        backgroundColor: ColorsApp.blue,
        title: const Text('Technician Home', style: TextStyle(fontSize: 14)),
        elevation: 22,
        actions: [
          Stack(
            children: [
              Container(
                width: 33,
                height: 33,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
              ),
              IconButton(
                onPressed: onOpenProfile,
                icon: const Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Technician information
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage('assets/images/technician.png'),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child:
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: uid == null
                              ? null
                              : FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(uid)
                                    .snapshots(),
                          builder: (context, snapshot) {
                            final data = snapshot.data?.data();

                            final technicianName =
                                (data?['name'] ?? 'Technician').toString();

                            final specialization =
                                (data?['specialization'] ?? 'Technician')
                                    .toString();

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back,\n$technicianName',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  specialization,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xff44474D),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                  ),
                  const Icon(
                    Icons.handyman_outlined,
                    color: Color(0xFF555B65),
                    size: 21,
                  ),
                  Stack(
                    children: [
                      Container(
                        width: 31,
                        height: 29,
                        decoration: const BoxDecoration(
                          color: Color(0xffEFF4FF),
                          shape: BoxShape.circle,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Statistics cards
                  Row(
                    children: [
                      Expanded(
                        child: TechnicianCard(
                          icon: Icons.check_circle_outline,
                          iconColor: Colors.blue,
                          text1: 'Completed Today',
                          text2: '3 Jobs',
                          text3: '100% on-time arrival',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TechnicianCard(
                          icon: Icons.timelapse_outlined,
                          iconColor: Colors.blue,
                          text1: 'In Progress',
                          text2: '1 Active',
                          text3: 'Dispatched',
                        ),
                      ),
                    ],
                  ),

                  TechnicianCard(
                    icon: Icons.star_border,
                    iconColor: const Color(0xffBB7700),
                    text1: 'Rating Score',
                    text2: '4.9',
                    text3: '184 reviews',
                  ),

                  const SizedBox(height: 29),

                  // Ongoing Job
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'ONGOING JOB • DISPATCHED',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 0.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const Text(
                        '#7H-9482',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF555B65),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Container(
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Expanded(
                              child: Text(
                                'Kitchen Sink Pipe\nPressure Leak',
                                style: TextStyle(
                                  fontSize: 19,
                                  height: 1.3,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F0FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.navigation_outlined,
                                    size: 15,
                                    color: Colors.blue,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '~15 mins',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'Emergency plumbing & valve\nreplacement',
                          style: TextStyle(
                            color: Color(0xff44474D),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              RouteScreenName.technicianActiveJob,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Continue Active Job',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Incoming requests from Firestore through BLoC
                  BlocBuilder<IncomingRequestsBloc, IncomingRequestsState>(
                    builder: (context, state) {
                      final requests = state.requests;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Incoming Requests',
                                style: TextStyle(
                                  fontSize: 19,
                                  letterSpacing: 0.2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Color(0xffDCE9FF),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${requests.length}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: onReviewInbox,
                                child: const Text('See all'),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          if ((state.status == IncomingRequestsStatus.initial ||
                                  state.status ==
                                      IncomingRequestsStatus.loading) &&
                              requests.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (state.status ==
                                  IncomingRequestsStatus.error &&
                              requests.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    state.errorMessage ??
                                        'Could not load requests',
                                    textAlign: TextAlign.center,
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      context.read<IncomingRequestsBloc>().add(
                                        const RetryIncomingRequests(),
                                      );
                                    },
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          else if (requests.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 35,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'No incoming requests yet',
                                    style: TextStyle(
                                      color: Color(0xff17233F),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            buildHomeRequestCard(context, requests.first),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
