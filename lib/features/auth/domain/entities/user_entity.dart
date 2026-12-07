
class UserEntity {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;

  final String? specialization;
  final String? experience;
  final double? hourlyRate;

  // Location
  final String? governorate;
  final String? area;
  final String? streetAddress;
  final double? latitude;
  final double? longitude;
  final String? locationMethod;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.specialization,
    this.experience,
    this.hourlyRate,
    this.governorate,
    this.area,
    this.streetAddress,
    this.latitude,
    this.longitude,
    this.locationMethod,
  });
}
