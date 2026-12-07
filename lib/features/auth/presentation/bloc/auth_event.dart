
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// Login
class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

// Customer Sign Up
class SignUpCustomerRequested extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final String password;

  // Location
  final String? governorate;
  final String? area;
  final String? streetAddress;
  final double? latitude;
  final double? longitude;
  final String? locationMethod;

  const SignUpCustomerRequested({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    this.governorate,
    this.area,
    this.streetAddress,
    this.latitude,
    this.longitude,
    this.locationMethod,
  });

  @override
  List<Object?> get props => [
    name,
    email,
    phone,
    password,
    governorate,
    area,
    streetAddress,
    latitude,
    longitude,
    locationMethod,
  ];
}

// Technician Sign Up
class SignUpTechnicianRequested extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final String password;
  final String specialization;
  final String experience;
  final double hourlyRate;

  // Location
  final String? governorate;
  final String? area;
  final String? streetAddress;
  final double? latitude;
  final double? longitude;
  final String? locationMethod;

  const SignUpTechnicianRequested({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.specialization,
    required this.experience,
    required this.hourlyRate,
    this.governorate,
    this.area,
    this.streetAddress,
    this.latitude,
    this.longitude,
    this.locationMethod,
  });

  @override
  List<Object?> get props => [
    name,
    email,
    phone,
    password,
    specialization,
    experience,
    hourlyRate,
    governorate,
    area,
    streetAddress,
    latitude,
    longitude,
    locationMethod,
  ];
}

// Google Login
class GoogleLoginRequested extends AuthEvent {
  const GoogleLoginRequested();
}

// Logout
class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
