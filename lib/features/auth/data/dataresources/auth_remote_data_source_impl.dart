import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'auth_remote_data_source.dart';
import 'package:google_sign_in/google_sign_in.dart';


class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  // Handle Firebase registration errors
  Future<UserCredential> _createFirebaseAccount({
    required String email,
    required String password,
  }) async {
    try {
      return await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message =
          'This email is already registered. Please use another email or log in.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'weak-password':
          message =
          'Your password is too weak. Please choose a stronger password.';
          break;

        case 'operation-not-allowed':
          message =
          'Email and password registration is currently disabled.';
          break;

        case 'network-request-failed':
          message =
          'Network error. Please check your internet connection.';
          break;

        default:
          message = 'Something went wrong. Please try again.';
      }

      throw Exception(message);
    }
  }


  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential =
      await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      final document =
      await firestore.collection('users').doc(uid).get();

      if (!document.exists) {
        throw Exception('User data not found');
      }

      return UserModel.fromJson({
        ...document.data()!,
        'id': uid,
      });

    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          message = 'Incorrect email or password. Please try again.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;

        case 'user-disabled':
          message = 'This account has been disabled.';
          break;

        default:
          message = 'Something went wrong. Please try again.';
      }

      throw Exception(message);
    }
  }



  @override

  @override
  Future<UserModel> signUpCustomer({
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
  }) async {
    final credential = await _createFirebaseAccount(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;

    final user = UserModel(
      id: uid,
      name: name,
      email: email,
      phone: phone,
      role: 'customer',
      governorate: governorate,
      area: area,
      streetAddress: streetAddress,
      latitude: latitude,
      longitude: longitude,
      locationMethod: locationMethod,
    );

    await firestore.collection('users').doc(uid).set(user.toJson());

    return user;
  }

  @override
  Future<UserModel> signUpTechnician({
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
  }) async {
    final credential = await _createFirebaseAccount(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;

    final user = UserModel(
      id: uid,
      name: name,
      email: email,
      phone: phone,
      role: 'technician',
      specialization: specialization,
      experience: experience,
      hourlyRate: hourlyRate,
      governorate: governorate,
      area: area,
      streetAddress: streetAddress,
      latitude: latitude,
      longitude: longitude,
      locationMethod: locationMethod,
    );

    await firestore.collection('users').doc(uid).set(user.toJson());


    try {
      await firestore
          .collection('technician_public_profiles')
          .doc(uid)
          .set({
        'name': name,
        'specialization': specialization,
        'experience': experience,
        // Only coarse public service-area data; never publish precise GPS/street.
        'governorate': governorate ?? '',
        'area': area ?? '',
      });
    } on FirebaseException catch (error) {
      debugPrint(
        'Could not publish technician public profile: ${error.code}',
      );
    }

    return user;
  }




  @override
  Future<UserModel> signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn.instance;

    await googleSignIn.initialize();

    final GoogleSignInAccount googleUser =
    await googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth =
        googleUser.authentication;

    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw Exception('Google authentication failed.');
    }

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
    );

    final userCredential =
    await firebaseAuth.signInWithCredential(credential);

    final uid = userCredential.user!.uid;

    final document =
    await firestore.collection('users').doc(uid).get();

    if (!document.exists) {
      await firebaseAuth.signOut();
      throw Exception('No account found. Please sign up first.');
    }

    return UserModel.fromJson({
      ...document.data()!,
      'id': uid,
    });
  }


  @override
  Future<void> logout() async {
    await firebaseAuth.signOut();
  }
}
