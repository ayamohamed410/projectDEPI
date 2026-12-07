
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    required super.role,
    super.specialization,
    super.experience,
    super.hourlyRate,
    super.governorate,
    super.area,
    super.streetAddress,
    super.latitude,
    super.longitude,
    super.locationMethod,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
      specialization: json['specialization'],
      experience: json['experience'] as String?,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble(),

      governorate: json['governorate'] as String?,
      area: json['area'] as String?,
      streetAddress: json['streetAddress'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationMethod: json['locationMethod'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'specialization': specialization,
      'experience': experience,
      'hourlyRate': hourlyRate,

      'governorate': governorate,
      'area': area,
      'streetAddress': streetAddress,
      'latitude': latitude,
      'longitude': longitude,
      'locationMethod': locationMethod,
    };
  }
}
