import 'package:final_depi/features/Technician/presentation/bloc/profile/profile_bloc.dart';
import 'package:final_depi/features/Technician/presentation/bloc/profile/profile_event.dart';
import 'package:final_depi/features/Technician/presentation/pages/technician_profile.dart';
import 'package:final_depi/features/Technician/technician_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tappable profile avatar used in the AppBar of the chat and active-job
/// screens. It opens the technician profile and provides its own ProfileBloc,
/// because ProfileBloc is only provided inside TechnicianShell.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key});

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider<ProfileBloc>(
          create: (_) =>
              TechnicianDependencies.getProfileBloc()..add(const ProfileStarted()),
          child: const Sc22TechnicianProfile(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _openProfile(context),
        child: const CircleAvatar(
          radius: 18,
          backgroundColor: Colors.black,
          child: Icon(Icons.person, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
