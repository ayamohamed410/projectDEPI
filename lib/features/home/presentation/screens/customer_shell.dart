import 'package:final_depi/features/customer_request_status/bloc/request_status_bloc.dart';
import 'package:final_depi/features/customer_request_status/bloc/request_status_event.dart';
import 'package:final_depi/features/jobs/jobs_repository.dart';
import 'package:flutter/material.dart';
import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/customer_chat/screens/customer_chat_screen.dart';
import 'package:final_depi/features/customer_request_status/screens/request_status_screen.dart';
import 'package:final_depi/features/customer_settings/screens/customer_settings_screens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'customer_home_screen.dart';
import '../widgets/custom_bottom_nav.dart';

/// Keeps the four primary customer tabs alive and shows one persistent navbar.
/// Detail screens (e.g. AI diagnosis and technician lists) are normal routes.
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  /// Selects a tab on the existing shell rather than creating another shell.
  static void selectTab(BuildContext shellDescendantContext, int index) {
    shellDescendantContext.findAncestorStateOfType<_CustomerShellState>()?._select(index);
  }

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  late int _index = widget.initialIndex;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _index != 0) _select(0);
      },
      child: Scaffold(
        backgroundColor: ColorsApp.background,
        body: IndexedStack(
          index: _index,
          children: [
            const CustomerHomeScreen(),
            // ********* Mohamed **********
            BlocProvider<RequestStatusBloc>(
              create: (_) =>
                  RequestStatusBloc(JobsRepository())
                    ..add(const LoadLatestRequest()),
              child: RequestStatusScreen(
                onBack: () => _select(0),
                onHomeTap: () => _select(0),
              ),
            ),
            //*************************
            CustomerChatScreen(onBack: () => _select(0)),
            CustomerSettingsScreen(onBack: () => _select(0)),
          ],
        ),
        bottomNavigationBar: CustomBottomNavBar(
          selectedIndex: _index,
          onSelected: _select,
        ),
      ),
    );
  }
}
