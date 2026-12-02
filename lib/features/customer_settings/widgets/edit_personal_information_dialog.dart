import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:final_depi/features/customer_settings/data/customer_settings_repository.dart';

Future<void> showEditPersonalInformationDialog({
  required BuildContext context,
  required String initialName,
  required String initialPhone,
  required VoidCallback onSaved,
  required void Function(String) showMessage,
}) async {
  final nameController = TextEditingController(text: initialName);
  final phoneController = TextEditingController(text: initialPhone);

  try {
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Personal Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (shouldSave != true || !context.mounted) return;

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      showMessage('Name and phone number are required.');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        showMessage('Unable to identify your account.');
        return;
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'name': name, 'phone': phone},
      );

      if (!context.mounted) return;

      onSaved();
      showMessage('Personal information updated successfully.');
    } catch (e) {
      if (!context.mounted) return;
      showMessage('Failed to update personal information.');
    }
  } finally {
    nameController.dispose();
    phoneController.dispose();
  }
}
