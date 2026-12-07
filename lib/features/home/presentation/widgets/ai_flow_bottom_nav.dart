import 'package:flutter/material.dart';
import '../screens/customer_shell.dart';
import 'custom_bottom_nav.dart';

/// Use on detail routes which sit above the customer's primary tab shell.
class AiFlowBottomNav extends StatelessWidget {
  const AiFlowBottomNav({super.key, this.onTabSelected});
  final ValueChanged<int>? onTabSelected;

  @override
  Widget build(BuildContext context) => CustomBottomNavBar(
    selectedIndex: 0,
    onSelected: (index) {
      if (onTabSelected != null) {
        onTabSelected!(index);
      } else {
        // Fallback when the AI flow was opened outside CustomerHome.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => CustomerShell(initialIndex: index),
          ),
          (_) => false,
        );
      }
    },
  );
}
