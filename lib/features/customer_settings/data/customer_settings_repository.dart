import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CustomerSettingsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<DocumentSnapshot<Map<String, dynamic>>?> getCustomerData() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    return await _firestore.collection('users').doc(user.uid).get();
  }

  Future<void> saveNotificationSettings({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool smsEnabled,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'notificationSettings': {
        'email': emailEnabled,
        'push': pushEnabled,
        'sms': smsEnabled,
      },
    }, SetOptions(merge: true));
  }

  Future<void> updatePersonalInformation({
    required String name,
    required String phone,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _firestore.collection('users').doc(user.uid).update({
      'name': name,
      'phone': phone,
    });
  }

  Future<void> saveAddress({
    required String area,
    required String street,
    required String building,
    required String landmark,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'address': {
        'area': area,
        'street': street,
        'building': building,
        'landmark': landmark,
      },
    }, SetOptions(merge: true));
  }
}
