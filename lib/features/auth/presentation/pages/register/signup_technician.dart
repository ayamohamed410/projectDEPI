import '../../../../home/data/service_area_matcher.dart';

import 'package:final_depi/features/technician_home/technician_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../../core/constants/egypt_governorates.dart';
import '../../../../../core/extensions/validate.dart';
import '../../../../../core/services/Custom_button_widget.dart';
import '../../../../../core/services/custom_loading_overlay.dart';
import '../../../../../core/services/custom_text_field.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:geocoding/geocoding.dart';


import '../../widgets/register/signup_section_label.dart';
import '../../widgets/register/technician_signup_header.dart';
import '../../widgets/register/technician_specialization_field.dart';
import '../../widgets/register/technician_experience_field.dart';
import '../login/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth_bloc.dart';
import '../../bloc/auth_event.dart';
import '../../bloc/auth_state.dart';





class SignupTechnicianScreen extends StatefulWidget {
  const SignupTechnicianScreen({super.key});

  @override
  State<SignupTechnicianScreen> createState() =>
      _SignupTechnicianScreenState();
}

class _SignupTechnicianScreenState extends State<SignupTechnicianScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  final _areaController = TextEditingController();
  final _streetAddressController = TextEditingController();
  final Geocoding _geocoding = Geocoding();

  String? _selectedSpecialization;
  String? _selectedExperience;

  String? _specializationError;
  String? _experienceError;

  String? _locationMethod;
  String? _governorate;
  String? _gpsGovernorate;
  String? _gpsArea;

  double? _latitude;
  double? _longitude;

  // Readable address returned from reverse geocoding.
  String? _currentAddress;

  bool _isGettingLocation = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _hourlyRateController.dispose();
    _areaController.dispose();
    _streetAddressController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? const Color(0xFFB3261E)
            : const Color(0xFF218838),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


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

  // Get current GPS location.
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
    });

    try {
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage(
          'Please enable location services on your device.',
        );
        return;
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Location permission was denied.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission is permanently denied. '
              'Please enable it from app settings.',
        );
        return;
      }

      // Get current position.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      // Convert coordinates into a readable address.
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
        _locationMethod = 'gps';

        // Keep coordinates for Firebase.
        _latitude = position.latitude;
        _longitude = position.longitude;
        _gpsGovernorate = gpsGovernorate;
        _gpsArea = gpsArea;

        // Save readable address for UI.
        _currentAddress = address;

        // Clear manual location.
        _governorate = null;
        _areaController.clear();
        _streetAddressController.clear();
      });

      if (address != null) {
        _showMessage(
          'Your location has been detected successfully.',
          isError: false,
        );
      } else {
        _showMessage(
          'Location detected, but the address could not be determined. '
              'Your coordinates are saved.',
          isError: false,
        );
      }
    } catch (e) {
      debugPrint('Location error: $e');

      if (mounted) {
        _showMessage(
          'Unable to get your location. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  // Select manual location.
  void _selectManualLocation() {
    setState(() {
      _locationMethod = 'manual';

      // Clear GPS data.
      _latitude = null;
      _longitude = null;
      _currentAddress = null;
    });
  }

  // Create technician account.
  void _createAccount() {
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState!.validate();

    setState(() {
      _specializationError = _selectedSpecialization == null
          ? 'Please select your specialization'
          : null;

      _experienceError = _selectedExperience == null
          ? 'Please select your experience level'
          : null;
    });

    if (!isFormValid ||
        _selectedSpecialization == null ||
        _selectedExperience == null) {
      return;
    }

    if (_locationMethod == null) {
      _showMessage('Please select your location method.');
      return;
    }

    if (_locationMethod == 'gps' &&
        (_latitude == null || _longitude == null)) {
      _showMessage('Please detect your current location first.');
      return;
    }

    if (_locationMethod == 'manual' &&
        (_governorate == null ||
            _areaController.text.trim().isEmpty ||
            _streetAddressController.text.trim().isEmpty)) {
      _showMessage('Please complete your location details.');
      return;
    }

    if (_passwordController.text !=
        _confirmPasswordController.text) {
      _showMessage('Passwords do not match.');
      return;
    }

    final hourlyRate =
    double.tryParse(_hourlyRateController.text.trim());

    if (hourlyRate == null || hourlyRate <= 0) {
      _showMessage('Please enter a valid hourly rate.');
      return;
    }

    context.read<AuthBloc>().add(
      SignUpTechnicianRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        specialization: _selectedSpecialization!,
        experience: _selectedExperience!,
        hourlyRate: hourlyRate,

        // Location data.
        locationMethod: _locationMethod,
        governorate:
        _locationMethod == 'manual' ? _governorate : _gpsGovernorate,
        area: _locationMethod == 'manual'
            ? _areaController.text.trim()
            : _gpsArea,
        streetAddress: _locationMethod == 'manual'
            ? _streetAddressController.text.trim()
            : null,

        // Coordinates are still sent to Firebase.
        latitude: _latitude,
        longitude: _longitude,
      ),
    );
  }

  // Location section.
  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignupSectionLabel(title: 'Your Location'),

        // GPS option.
        InkWell(
          onTap: _isGettingLocation ? null : _getCurrentLocation,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _locationMethod == 'gps'
                    ? ColorsApp.primaryColor
                    : const Color(0xFFDCE3EC),
                width: _locationMethod == 'gps' ? 1.8 : 1,
              ),
              color: _locationMethod == 'gps'
                  ? ColorsApp.primaryColor.withOpacity(0.05)
                  : Colors.white,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.my_location,
                  color: ColorsApp.primaryColor,
                  size: 26,
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Use Current Location',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),

                      Text(
                        _locationMethod == 'gps'
                            ? (_currentAddress ??
                            'Address unavailable. Coordinates saved.')
                            : 'Detect your location using GPS',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                if (_isGettingLocation)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                else if (_locationMethod == 'gps')
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  )
                else
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey,
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        const Center(
          child: Text(
            'OR',
            style: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Manual location option.
        InkWell(
          onTap: _selectManualLocation,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _locationMethod == 'manual'
                    ? ColorsApp.primaryColor
                    : const Color(0xFFDCE3EC),
                width: _locationMethod == 'manual' ? 1.8 : 1,
              ),
              color: _locationMethod == 'manual'
                  ? ColorsApp.primaryColor.withOpacity(0.05)
                  : Colors.white,
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.edit_location_alt_outlined,
                  color: ColorsApp.primaryColor,
                  size: 26,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enter Location Manually',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Enter your address details',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),

        // Manual location fields.
        if (_locationMethod == 'manual') ...[
          const SizedBox(height: 20),

          const Text(
            'Governorate',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: _governorate,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Select your governorate',
              prefixIcon: const Icon(
                Icons.location_city,
                color: Color(0xFF8296B0),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFDCE3EC),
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

          const Text(
            'Area / City',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),

          TextFormField(
            controller: _areaController,
            decoration: InputDecoration(
              hintText: 'Enter your area or city',
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: Color(0xFF8296B0),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFDCE3EC),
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

          const Text(
            'Street Address',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),

          TextFormField(
            controller: _streetAddressController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Enter your street and building details',
              prefixIcon: const Icon(
                Icons.home_outlined,
                color: Color(0xFF8296B0),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFDCE3EC),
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
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess &&
            state.user.role == 'technician') {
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
              builder: (context) => const TechnicianShell(),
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
          return CustomLoadingOverlay(
            isLoading: state is AuthLoading,
            message: 'Creating your technician account...',
            child: Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: ColorsApp.primaryColor,
                  ),
                ),
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TechnicianSignupHeader(),

                        const SignupSectionLabel(title: 'Full Name'),
                        CustomTextField(
                          controller: _nameController,
                          hint: 'Enter your full name',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.person_outline,
                            color: Color(0xFF8296B0),
                          ),
                          onValidate: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your full name';
                            }
                            return null;
                          },
                        ),

                        const SignupSectionLabel(
                          title: 'Email Address',
                        ),
                        CustomTextField(
                          controller: _emailController,
                          hint: 'Enter your email address',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.mail_outline,
                            color: Color(0xFF8296B0),
                          ),
                          onValidate: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!Validations.validateEmail(
                              value.trim(),
                            )) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),

                        const SignupSectionLabel(
                          title: 'Phone Number',
                        ),
                        CustomTextField(
                          controller: _phoneController,
                          hint: 'Enter your phone number',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.phone_outlined,
                            color: Color(0xFF8296B0),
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

                        const SignupSectionLabel(
                          title: 'Specialization',
                        ),
                        TechnicianSpecializationField(
                          selectedValue: _selectedSpecialization,
                          errorText: _specializationError,
                          onChanged: (value) {
                            setState(() {
                              _selectedSpecialization = value;
                              _specializationError = null;
                            });
                          },
                        ),

                        const SignupSectionLabel(
                          title: 'Years of Experience',
                        ),
                        TechnicianExperienceField(
                          selectedValue: _selectedExperience,
                          errorText: _experienceError,
                          onChanged: (value) {
                            setState(() {
                              _selectedExperience = value;
                              _experienceError = null;
                            });
                          },
                        ),

                        const SignupSectionLabel(title: 'Hourly Rate'),
                        CustomTextField(
                          controller: _hourlyRateController,
                          hint: 'e.g. 150 EGP / hour',
                          hintColor: ColorsApp.greyColor,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*'),
                            ),
                          ],
                          prefixIcon: const Icon(
                            Icons.payments_outlined,
                            color: Color(0xFF8296B0),
                          ),
                          onValidate: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your hourly rate';
                            }

                            final rate =
                            double.tryParse(value.trim());

                            if (rate == null || rate <= 0) {
                              return 'Please enter a valid rate greater than 0';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        _buildLocationSection(),

                        const SizedBox(height: 20),

                        const SignupSectionLabel(title: 'Password'),
                        CustomTextField(
                          controller: _passwordController,
                          hint: 'Create a password',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF8296B0),
                          ),
                          isPassword: true,
                          onValidate: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a password';
                            }
                            if (!Validations.validatePassword(value)) {
                              return 'Please enter a valid password';
                            }
                            return null;
                          },
                        ),

                        const SignupSectionLabel(
                          title: 'Confirm Password',
                        ),
                        CustomTextField(
                          controller: _confirmPasswordController,
                          hint: 'Confirm your password',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF8296B0),
                          ),
                          isPassword: true,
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

                        SizedBox(
                          width: double.infinity,
                          child: CustomButtonWidget(
                            buttonText: 'Create Technician Account',
                            onPressed: state is AuthLoading
                                ? () {}
                                : _createAccount,
                            backgroundColor: ColorsApp.primaryColor,
                            textColor: Colors.white,
                            height: 54,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              const Text(
                                'Already have an account? ',
                                style: TextStyle(
                                  color: ColorsApp.greyColor,
                                ),
                              ),
                              GestureDetector(
                                onTap: state is AuthLoading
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
                                    color: ColorsApp.BlueColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
}
