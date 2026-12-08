
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> signUpCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? governorate,
    String? area,
    String? streetAddress,
    double? latitude,
    double? longitude,
    String? locationMethod,
  });

  Future<UserEntity> signUpTechnician({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String specialization,
    required String experience,
    required double hourlyRate,
    String? governorate,
    String? area,
    String? streetAddress,
    double? latitude,
    double? longitude,
    String? locationMethod,
  });

  Future<UserEntity> signInWithGoogle();

  Future<void> logout();
}
