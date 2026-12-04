import 'package:final_depi/features/customer_settings/widgets/settings_divider.dart';
import 'package:final_depi/features/customer_settings/widgets/settings_section.dart';
import 'package:final_depi/features/customer_settings/widgets/settings_switch.dart';
import 'package:final_depi/features/customer_settings/widgets/settings_tile.dart';
import 'package:flutter/material.dart';

class NotificationsSection extends StatelessWidget {
  const NotificationsSection({
    super.key,

    required this.pushEnabled,
    required this.smsEnabled,

    required this.onPushChanged,
    required this.onSmsChanged,
  });

  final bool pushEnabled;
  final bool smsEnabled;

  final ValueChanged<bool> onPushChanged;
  final ValueChanged<bool> onSmsChanged;

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Notifications',
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Push Notifications',
            subtitle: 'Order updates and reminders',
            trailing: SettingsSwitch(
              value: pushEnabled,
              onChanged: onPushChanged,
            ),
          ),
          const SettingsDivider(),
          SettingsTile(
            icon: Icons.sms_outlined,
            title: 'SMS Notifications',
            subtitle: 'Important updates by text',
            trailing: SettingsSwitch(
              value: smsEnabled,
              onChanged: onSmsChanged,
            ),
          ),
        ],
      ),
    );
  }
}
