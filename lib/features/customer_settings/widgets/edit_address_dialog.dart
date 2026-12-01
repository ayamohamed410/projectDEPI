import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Future<void> showEditAddressDialog({
  required BuildContext context,
  required Map<String, dynamic> initialAddress,
  required VoidCallback onSaved,
  required void Function(String) showMessage,
}) async {
  final areaController = TextEditingController(
    text: initialAddress['area']?.toString() ?? '',
  );
  final streetController = TextEditingController(
    text: initialAddress['street']?.toString() ?? '',
  );
  final buildingController = TextEditingController(
    text: initialAddress['building']?.toString() ?? '',
  );
  final landmarkController = TextEditingController(
    text: initialAddress['landmark']?.toString() ?? '',
  );

  try {
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: areaController,
                decoration: const InputDecoration(labelText: 'Area'),
              ),
              TextField(
                controller: streetController,
                decoration: const InputDecoration(labelText: 'Street'),
              ),
              TextField(
                controller: buildingController,
                decoration: const InputDecoration(
                  labelText: 'Building & Apartment',
                ),
              ),
              TextField(
                controller: landmarkController,
                decoration: const InputDecoration(labelText: 'Nearby Landmark'),
              ),
            ],
          ),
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

    final area = areaController.text.trim();
    final street = streetController.text.trim();

    if (area.isEmpty || street.isEmpty) {
      showMessage('Area and street are required.');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        showMessage('Unable to identify your account.');
        return;
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'address': {
          'area': area,
          'street': street,
          'building': buildingController.text.trim(),
          'landmark': landmarkController.text.trim(),
        },
      }, SetOptions(merge: true));

      if (!context.mounted) return;

      onSaved();
      showMessage('Address saved successfully.');
    } catch (e) {
      if (!context.mounted) return;
      showMessage('Failed to save address.');
    }
  } finally {
    areaController.dispose();
    streetController.dispose();
    buildingController.dispose();
    landmarkController.dispose();
  }
}
