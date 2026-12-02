import 'package:final_depi/features/customer_settings/widgets/settings_section.dart';
import 'package:final_depi/features/customer_settings/widgets/settings_tile.dart';
import 'package:flutter/material.dart';

class PreferencesSection extends StatelessWidget {
  const PreferencesSection({
    super.key,
    required this.darkMode,
    required this.onAppearanceTap,
  });

  final bool darkMode;
  final VoidCallback onAppearanceTap;

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Preferences',
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: darkMode ? 'Dark mode' : 'Light mode',
            onTap: onAppearanceTap,
          ),
        ],
      ),
    );
  }
}
