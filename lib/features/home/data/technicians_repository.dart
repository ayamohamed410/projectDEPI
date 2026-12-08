import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'service_category.dart';
import 'service_area_matcher.dart';

class TechnicianInfo {
  final String id;
  final String name;
  final String specialization;
  final String experience;
  final String? governorate;
  final String? area;
  final bool sameCustomerArea;

  const TechnicianInfo({
    required this.id,
    required this.name,
    required this.specialization,
    required this.experience,
    this.governorate,
    this.area,
    this.sameCustomerArea = false,
  });

  factory TechnicianInfo.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return TechnicianInfo(
      id: doc.id,
      name: (data['name'] ?? 'Technician').toString(),
      specialization: (data['specialization'] ?? '').toString(),
      experience: (data['experience'] ?? '').toString(),
      governorate: data['governorate'] is String
          ? data['governorate'] as String
          : null,
      area: data['area'] is String ? data['area'] as String : null,
    );
  }

  TechnicianInfo withAreaMatch(bool matches) => TechnicianInfo(
    id: id,
    name: name,
    specialization: specialization,
    experience: experience,
    governorate: governorate,
    area: area,
    sameCustomerArea: matches,
  );
}

abstract class TechniciansRepository {
  Future<List<TechnicianInfo>> fetchForCategory(String category);
}

class FirestoreTechniciansRepository implements TechniciansRepository {
  FirestoreTechniciansRepository(
    this.firestore, {
    FirebaseAuth? auth,
    this.serviceLocation = '',
  }) : auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final String serviceLocation;

  @override
  Future<List<TechnicianInfo>> fetchForCategory(String category) async {
    final wanted = serviceCategoryFromAi(category, category);
    if (wanted == null) return <TechnicianInfo>[];

    // Customers can read their own users/{uid} only. Never read other users.
    final user = auth.currentUser;
    if (user == null) throw StateError('Sign in to view technicians.');
    final customerDoc = await firestore.collection('users').doc(user.uid).get();
    final customerData = customerDoc.data();
    // Prefer the address entered for THIS request over the profile address.
    final enteredAddress = serviceLocation.trim();
    final String? customerGovernorate;
    if (enteredAddress.isNotEmpty) {
      customerGovernorate = ServiceAreaMatcher.governorateFromServiceAddress(
        enteredAddress,
      );
      if (customerGovernorate == null) {
        throw StateError(
          'Could not identify a governorate from the service address. '
          'Include the governorate or city (e.g. Hurghada, Red Sea) '
          'and retry.',
        );
      }
    } else {
      customerGovernorate = ServiceAreaMatcher.governorate(
        customerData?['governorate']?.toString(),
      );
      if (customerGovernorate == null) {
        throw StateError(
          'Your service location is missing. Please enter a governorate '
          'or city in Describe Issue, or complete your profile location.',
        );
      }
    }
    final String customerArea = enteredAddress.isNotEmpty
        ? enteredAddress
        : (customerData?['area']?.toString() ?? '');

    final snapshot = await firestore
        .collection('technician_public_profiles')
        .get();
    var technicians = snapshot.docs
        .map(TechnicianInfo.fromDoc)
        .where(
          (tech) =>
              serviceCategoryFromAi(tech.specialization, tech.specialization) ==
              wanted,
        );

    // Strict location matching: never show technicians with missing or
    // different public governorate as if they were local matches.
    technicians = technicians.where(
      (tech) =>
          ServiceAreaMatcher.governorate(tech.governorate) ==
          customerGovernorate,
    );

    final result = technicians
        .map(
          (tech) => tech.withAreaMatch(
            ServiceAreaMatcher.sameArea(customerArea, tech.area),
          ),
        )
        .toList();
    result.sort((a, b) {
      if (a.sameCustomerArea != b.sameCustomerArea) {
        return a.sameCustomerArea ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return result;
  }
}
