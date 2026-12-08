import '../../../../home/data/service_area_matcher.dart';

import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../../core/constants/assets_app.dart';
import '../../../../../core/constants/egypt_governorates.dart';
import '../../../../../core/extensions/validate.dart';
import '../../../../../core/services/Custom_button_widget.dart';
import '../../../../../core/services/custom_loading_overlay.dart';
import '../../../../../core/services/custom_text_field.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../home/presentation/screens/customer_shell.dart';
import '../../bloc/auth_bloc.dart';
import '../../bloc/auth_event.dart';
import '../../bloc/auth_state.dart';
import '../login/login_screen.dart';



class SignupCustomerScreen extends StatefulWidget {
  const SignupCustomerScreen({super.key});

  @override
  State<SignupCustomerScreen> createState() =>
      _SignupCustomerScreenState();
}

class _SignupCustomerScreenState extends State<SignupCustomerScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _areaController = TextEditingController();
  final _streetAddressController = TextEditingController();
  final Geocoding _geocoding = Geocoding();

  String? _locationMethod;
  String? _governorate;
  String? _gpsGovernorate;
  String? _gpsArea;
  String? _currentAddress;

  double? _latitude;
  double? _longitude;

  bool _isGettingLocation = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _areaController.dispose();
    _streetAddressController.dispose();
    super.dispose();
  }

  // Reverse Geocoding: Convert coordinates into readable address
  Future<String?> _getAddressFromCoordinates(
      double latitude,
      double longitude,
      ) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) return null;

      final place = placemarks.first;

      final addressParts = [
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
        place.country,
      ];

      final uniqueParts = <String>[];

      for (final part in addressParts) {
        final value = part?.trim();

        if (value != null &&
            value.isNotEmpty &&
            !uniqueParts.contains(value)) {
          uniqueParts.add(value);
        }
      }

      if (uniqueParts.isEmpty) return null;

      return uniqueParts.join(', ');
    } catch (e) {
      debugPrint('Reverse geocoding error: $e');
      return null;
    }
  }

  // Get current GPS location
  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
    });

    try {
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Please enable location services on your device.',
        );
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is permanently denied. '
              'Please enable it from app settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Convert GPS coordinates into a readable address
      final address = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
      // Resolve a coarse public service area without publishing GPS coordinates.
      String? gpsGovernorate;
      String? gpsArea;
      try {
        final places = await _geocoding.placemarkFromCoordinates(
          position.latitude, position.longitude,
        );
        if (places.isNotEmpty) {
          final place = places.first;
          gpsGovernorate = ServiceAreaMatcher.governorate(place.administrativeArea)
              ?? ServiceAreaMatcher.governorate(place.subAdministrativeArea);
          gpsArea = (place.locality?.trim().isNotEmpty ?? false)
              ? place.locality!.trim()
              : place.subAdministrativeArea?.trim();
        }
      } catch (_) {
        // Reverse-geocoding can be unavailable; keep GPS private and continue.
      }

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _gpsGovernorate = gpsGovernorate;
        _gpsArea = gpsArea;
        _currentAddress = address;
        _locationMethod = 'gps';

        // Clear manual location when GPS is selected
        _governorate = null;
        _areaController.clear();
        _streetAddressController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your location has been detected successfully.',
          ),
          backgroundColor: Color(0xFF218838),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final message = e.toString().replaceFirst(
        RegExp(r'^(Exception:\s*)+'),
        '',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFB3261E),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  // Select manual location
  void _selectManualLocation() {
    setState(() {
      _locationMethod = 'manual';

      _latitude = null;
      _longitude = null;
      _currentAddress = null;
    });
  }

  // Create customer account
  void _createAccount() {
    FocusScope.of(context).unfocus();

    if (_isGettingLocation) return;

    if (_locationMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select or enter your location.',
          ),
          backgroundColor: Color(0xFFB3261E),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_locationMethod == 'gps' &&
        (_latitude == null || _longitude == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please detect your location using GPS first.',
          ),
          backgroundColor: Color(0xFFB3261E),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      SignUpCustomerRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,

        governorate: _locationMethod == 'manual'
            ? _governorate
            : _gpsGovernorate,

        area: _locationMethod == 'manual'
            ? _areaController.text.trim()
            : _gpsArea,

        streetAddress: _locationMethod == 'manual'
            ? _streetAddressController.text.trim()
            : null,

        latitude: _locationMethod == 'gps' ? _latitude : null,
        longitude: _locationMethod == 'gps' ? _longitude : null,
        locationMethod: _locationMethod,
      ),
    );
  }

  // Location section UI
  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('Location Details'),
        const SizedBox(height: 8),

        const Text(
          'Choose how you want to share your location.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: ColorsApp.greyColor,
          ),
        ),

        const SizedBox(height: 16),

        // GPS Card
        InkWell(
          onTap: _isGettingLocation
              ? null
              : _getCurrentLocation,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _locationMethod == 'gps'
                  ? ColorsApp.primaryColor.withOpacity(0.06)
                  : Colors.white,
              border: Border.all(
                color: _locationMethod == 'gps'
                    ? ColorsApp.primaryColor
                    : ColorsApp.greyColor.withOpacity(0.4),
                width: _locationMethod == 'gps' ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.my_location,
                  color: ColorsApp.primaryColor,
                  size: 28,
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Use Current Location',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: ColorsApp.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 5),

                      Text(
                        _locationMethod == 'gps'
                            ? (_currentAddress ??
                            'Address unavailable. Coordinates saved.')
                            : 'Automatically detect your location using GPS.',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: ColorsApp.greyColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                if (_isGettingLocation)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorsApp.primaryColor,
                    ),
                  )
                else
                  Icon(
                    _locationMethod == 'gps'
                        ? Icons.check_circle
                        : Icons.arrow_forward_ios,
                    size: 20,
                    color: ColorsApp.primaryColor,
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        // OR Divider
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'OR',
                style: TextStyle(
                  color: ColorsApp.greyColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(child: Divider()),
          ],
        ),

        const SizedBox(height: 18),

        // Manual Location Card
        InkWell(
          onTap: _selectManualLocation,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _locationMethod == 'manual'
                  ? ColorsApp.primaryColor.withOpacity(0.06)
                  : Colors.white,
              border: Border.all(
                color: _locationMethod == 'manual'
                    ? ColorsApp.primaryColor
                    : ColorsApp.greyColor.withOpacity(0.4),
                width: _locationMethod == 'manual' ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.edit_location_alt_outlined,
                  color: ColorsApp.primaryColor,
                  size: 28,
                ),
                const SizedBox(width: 12),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enter Location Manually',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: ColorsApp.primaryColor,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Enter your governorate and address.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: ColorsApp.greyColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Icon(
                  _locationMethod == 'manual'
                      ? Icons.check_circle
                      : Icons.arrow_forward_ios,
                  size: 20,
                  color: ColorsApp.primaryColor,
                ),
              ],
            ),
          ),
        ),

        // Manual fields
        if (_locationMethod == 'manual') ...[
          const SizedBox(height: 20),

          // Governorate
          DropdownButtonFormField<String>(
            value: _governorate,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Governorate',
              prefixIcon: const Icon(
                Icons.location_city,
                color: ColorsApp.greyColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: ColorsApp.greyColor.withOpacity(0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: ColorsApp.primaryColor,
                ),
              ),
            ),
            items: EgyptGovernorates.all.map((governorate) {
              return DropdownMenuItem<String>(
                value: governorate,
                child: Text(governorate),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _governorate = value;
              });
            },
            validator: (value) {
              if (_locationMethod == 'manual' && value == null) {
                return 'Please select your governorate';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Area / City
          TextFormField(
            controller: _areaController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Area / City',
              hintText: 'Enter your area or city',
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: ColorsApp.greyColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: ColorsApp.greyColor.withOpacity(0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: ColorsApp.primaryColor,
                ),
              ),
            ),
            validator: (value) {
              if (_locationMethod == 'manual' &&
                  (value == null || value.trim().isEmpty)) {
                return 'Please enter your area or city';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Street Address
          TextFormField(
            controller: _streetAddressController,
            textInputAction: TextInputAction.done,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Street Address',
              hintText: 'Enter your street address',
              prefixIcon: const Icon(
                Icons.home_outlined,
                color: ColorsApp.greyColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: ColorsApp.greyColor.withOpacity(0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: ColorsApp.primaryColor,
                ),
              ),
            ),
            validator: (value) {
              if (_locationMethod == 'manual' &&
                  (value == null || value.trim().isEmpty)) {
                return 'Please enter your street address';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess &&
            state.user.role == 'customer') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Account created successfully!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF218838),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              duration: const Duration(seconds: 2),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const CustomerShell(),
            ),
          );
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();

          final message = state.message.replaceFirst(
            RegExp(r'^(Exception:\s*)+'),
            '',
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFFB3261E),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return CustomLoadingOverlay(
            isLoading: isLoading,
            message: 'Creating your account...',
            child: Scaffold(
              backgroundColor: ColorsApp.whiteColor,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: ColorsApp.primaryColor,
                  ),
                ),
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: height * 0.015),

                        Center(
                          child: Image.asset(
                            AssetsApp.logoSplash,
                            height: height * 0.11,
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          '7elhaly',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: ColorsApp.primaryColor,
                          ),
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            color: ColorsApp.primaryColor,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Find the right expert for your home.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: ColorsApp.greyColor,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Full Name
                        _buildLabel('Full Name'),
                        const SizedBox(height: 8),

                        CustomTextField(
                          controller: _nameController,
                          hint: 'Enter your full name',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.person_outline,
                            color: ColorsApp.greyColor,
                          ),
                          onValidate: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your full name';
                            }

                            if (value.trim().length < 3) {
                              return 'Name must be at least 3 characters';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Email
                        _buildLabel('Email Address'),
                        const SizedBox(height: 8),

                        CustomTextField(
                          controller: _emailController,
                          hint: 'Enter your email address',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: ColorsApp.greyColor,
                          ),
                          onValidate: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your e-mail';
                            }

                            if (!Validations.validateEmail(
                              value.trim(),
                            )) {
                              return 'Please enter a valid e-mail';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Phone
                        _buildLabel('Phone Number'),
                        const SizedBox(height: 8),

                        CustomTextField(
                          controller: _phoneController,
                          hint: 'Enter your phone number',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.phone_outlined,
                            color: ColorsApp.greyColor,
                          ),
                          onValidate: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your phone number';
                            }

                            if (value.trim().length < 10) {
                              return 'Please enter a valid phone number';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Password
                        _buildLabel('Password'),
                        const SizedBox(height: 8),

                        CustomTextField(
                          controller: _passwordController,
                          hint: 'Create a password',
                          hintColor: ColorsApp.greyColor,
                          isPassword: true,
                          maxLines: 1,
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: ColorsApp.greyColor,
                          ),
                          onValidate: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }

                            if (!Validations.validatePassword(value)) {
                              return 'Please enter a valid password';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Confirm Password
                        _buildLabel('Confirm Password'),
                        const SizedBox(height: 8),

                        CustomTextField(
                          controller: _confirmPasswordController,
                          hint: 'Confirm your password',
                          hintColor: ColorsApp.greyColor,
                          isPassword: true,
                          maxLines: 1,
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: ColorsApp.greyColor,
                          ),
                          onValidate: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }

                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 28),

                        // Location
                        _buildLocationSection(),

                        const SizedBox(height: 28),

                        // Create Account Button
                        CustomButtonWidget(
                          buttonText: 'Create Account',
                          height: 54,
                          onPressed: (isLoading || _isGettingLocation)
                              ? null
                              : _createAccount,
                        ),

                        const SizedBox(height: 22),

                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              const Text(
                                'Already have an account? ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ColorsApp.primaryColor,
                                ),
                              ),
                              GestureDetector(
                                onTap: isLoading
                                    ? null
                                    : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const LoginScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Log In',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: ColorsApp.BlueColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ColorsApp.primaryColor,
      ),
    );
  }
}
