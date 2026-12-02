import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/customer_settings/data/customer_settings_repository.dart';
import 'package:final_depi/features/customer_settings/section_settings_screen/account_section.dart';
import 'package:final_depi/features/customer_settings/section_settings_screen/notifications_section.dart';
import 'package:final_depi/features/customer_settings/widgets/edit_address_dialog.dart';
import 'package:final_depi/features/customer_settings/widgets/security_section.dart';
import 'package:flutter/material.dart';
import '../widgets/settings_profile_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_depi/app/routes/route_screen_name.dart';
import 'package:final_depi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:final_depi/features/auth/presentation/bloc/auth_event.dart';
import 'package:final_depi/features/auth/presentation/bloc/auth_state.dart';
import 'package:final_depi/features/customer_settings/widgets/change_password_dialog.dart';
import 'package:final_depi/features/customer_settings/widgets/edit_personal_information_dialog.dart';

class CustomerSettingsScreen extends StatefulWidget {
  const CustomerSettingsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<CustomerSettingsScreen> createState() => _CustomerSettingsScreenState();
}

class _CustomerSettingsScreenState extends State<CustomerSettingsScreen> {
  final CustomerSettingsRepository _repository = CustomerSettingsRepository();

  late Future<DocumentSnapshot<Map<String, dynamic>>?> _customerDataFuture;

  void _loadCustomerData() {
    _customerDataFuture = _repository.getCustomerData();
  }

  Future<void> _editPersonalInformation() async {
    final snapshot = await _customerDataFuture;
    if (!mounted) return;

    final data = snapshot?.data();

    await showEditPersonalInformationDialog(
      context: context,
      initialName: data?['name']?.toString() ?? '',
      initialPhone: data?['phone']?.toString() ?? '',
      onSaved: () {
        setState(_loadCustomerData);
      },
      showMessage: _showMessage,
    );
  }

  Future<void> _editAddress() async {
    final snapshot = await _customerDataFuture;
    if (!mounted) return;

    final addressData = snapshot?.data()?['address'];

    final address = addressData is Map
        ? Map<String, dynamic>.from(addressData)
        : <String, dynamic>{};

    await showEditAddressDialog(
      context: context,
      initialAddress: address,
      onSaved: () {
        setState(_loadCustomerData);
      },
      showMessage: _showMessage,
    );
  }

  @override
  void initState() {
    super.initState();

    _loadCustomerData();

    _customerDataFuture.then((snapshot) {
      if (!mounted || snapshot == null) return;

      final settings = snapshot.data()?['notificationSettings'];

      if (settings is Map<String, dynamic>) {
        setState(() {
          _emailEnabled = settings['email'] ?? true;
          _pushEnabled = settings['push'] ?? true;
          _smsEnabled = settings['sms'] ?? false;
        });
      }
    });
  }

  bool _emailEnabled = true;
  bool _pushEnabled = true;
  bool _smsEnabled = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      context.read<AuthBloc>().add(const LogoutRequested());
    }
  }

  Future<void> _saveNotificationSettings() async {
    try {
      await _repository.saveNotificationSettings(
        emailEnabled: _emailEnabled,
        pushEnabled: _pushEnabled,
        smsEnabled: _smsEnabled,
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage('Failed to save notification settings.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLogoutSuccess) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            RouteScreenName.loginScreen,
            (route) => false,
          );
        } else if (state is AuthFailure) {
          _showMessage(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: ColorsApp.background,

        appBar: AppBar(
          backgroundColor: ColorsApp.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_ios,
              color: ColorsApp.primaryColor,
            ),
          ),
          title: const Text(
            'Customer Settings',
            style: TextStyle(
              color: ColorsApp.primaryColor,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: false,
        ),

        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FutureBuilder<DocumentSnapshot<Map<String, dynamic>>?>(
              future: _customerDataFuture,
              builder: (context, snapshot) {
                final customerData = snapshot.data?.data();

                return SettingsProfileCard(
                  name: customerData?['name']?.toString() ?? 'Customer',
                  email: customerData?['email']?.toString() ?? '',
                  phone: customerData?['phone']?.toString() ?? '',
                  onEdit: _editPersonalInformation,
                );
              },
            ),

            const SizedBox(height: 28),

            AccountSection(
              onAccountTap: _editPersonalInformation,
              onAddressTap: _editAddress,
            ),

            const SizedBox(height: 24),

            NotificationsSection(
              emailEnabled: _emailEnabled,
              pushEnabled: _pushEnabled,
              smsEnabled: _smsEnabled,
              onEmailChanged: (value) {
                setState(() => _emailEnabled = value);
                _saveNotificationSettings();
              },
              onPushChanged: (value) {
                setState(() => _pushEnabled = value);
                _saveNotificationSettings();
              },
              onSmsChanged: (value) {
                setState(() => _smsEnabled = value);
                _saveNotificationSettings();
              },
            ),

            const SizedBox(height: 24),

            SecuritySection(
              onSecurityTap: () {
                showChangePasswordDialog(
                  context: context,
                  showMessage: _showMessage,
                );
              },
              onLogoutTap: () {
                _confirmLogout();
              },
            ),

            const SizedBox(height: 28),

            const Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(color: ColorsApp.greyColor, fontSize: 12),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
