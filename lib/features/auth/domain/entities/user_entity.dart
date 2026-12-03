class UserEntity {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? specialization;
  final String? experience;
  final double? hourlyRate;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.specialization,
    this.experience,
    this.hourlyRate,
  });
}