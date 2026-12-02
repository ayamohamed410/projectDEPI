import 'package:cloud_firestore/cloud_firestore.dart';

class TechnicianStatusInfo {
  final String id;
  final String name;
  final String specialization;
  final String experience;

  const TechnicianStatusInfo({
    required this.id,
    required this.name,
    required this.specialization,
    required this.experience,
  });

  factory TechnicianStatusInfo.fromMap(String id, Map<String, dynamic> data) {
    return TechnicianStatusInfo(
      id: id,
      name: (data['name'] ?? 'Technician').toString(),
      specialization: (data['specialization'] ?? '').toString(),
      experience: (data['experience'] ?? '').toString(),
    );
  }
}

class TechnicianStatusRepository {
  final FirebaseFirestore _firestore;

  TechnicianStatusRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Read the same public profile collection shown on the booking screen.
  /// Customer accounts cannot normally read another user's private users/{uid}.
  Future<TechnicianStatusInfo?> fetchTechnicianById(String technicianId) async {
    if (technicianId.trim().isEmpty) return null;
    final document = await _firestore
        .collection('technician_public_profiles')
        .doc(technicianId)
        .get();

    if (!document.exists) return null;

    final data = document.data();

    if (data == null) {
      return null;
    }

    return TechnicianStatusInfo.fromMap(document.id, data);
  }
}
