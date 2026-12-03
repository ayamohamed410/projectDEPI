import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/Technician/presentation/bloc/incoming_requests/incoming_requests_bloc.dart';
import 'package:final_depi/features/Technician/presentation/bloc/profile/profile_bloc.dart';
import 'package:final_depi/features/Technician/presentation/bloc/profile/profile_event.dart';
import 'package:final_depi/features/Technician/presentation/pages/jobsHistory.dart';
import 'package:final_depi/features/Technician/presentation/pages/technician_profile.dart';
import 'package:final_depi/features/Technician/technician_dependencies.dart';
import 'package:final_depi/features/home/presentation/screens/incoming_requests_screen.dart';
import 'package:final_depi/features/home/presentation/widgets/custom_button_nav_technician.dart';
import 'package:final_depi/features/jobs/jobs_repository.dart';
import 'package:final_depi/features/technician_home/technician_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Keeps the four technician tabs alive and shows one persistent navbar.
/// Detail screens (request details, active job, chat) are normal routes
/// pushed on top of this shell.
class TechnicianShell extends StatefulWidget {
  const TechnicianShell({super.key});

  @override
  State<TechnicianShell> createState() => _TechnicianShellState();
}

class _TechnicianShellState extends State<TechnicianShell> {
  static const int _dashboardTab = 0;
  static const int _requestsTab = 1;
  static const int _profileTab = 3;

  int _index = _dashboardTab;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Used by the Requests tab (and the dashboard preview).
        BlocProvider<IncomingRequestsBloc>(
          create: (_) =>
              IncomingRequestsBloc(JobsRepository())
                ..add(const LoadIncomingRequests()),
        ),
        // Used by the Profile tab. It was not provided anywhere before.
        BlocProvider<ProfileBloc>(
          create: (_) =>
              TechnicianDependencies.getProfileBloc()
                ..add(const ProfileStarted()),
        ),
      ],
      child: PopScope<Object?>(
        canPop: _index == _dashboardTab,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _index != _dashboardTab) _select(_dashboardTab);
        },
        child: Scaffold(
          backgroundColor: ColorsApp.background,
          body: IndexedStack(
            index: _index,
            children: [
              TechnicianHome(
                onReviewInbox: () => _select(_requestsTab),
                onOpenProfile: () => _select(_profileTab),
              ),
              IncomingRequestsScreen(onBack: () => _select(_dashboardTab)),
              jobsHistory(onOpenProfile: () => _select(_profileTab)),
              const Sc22TechnicianProfile(),
            ],
          ),
          bottomNavigationBar: DashboardBottomNav(
            currentIndex: _index,
            onTap: _select,
          ),
        ),
      ),
    );
  }
}
