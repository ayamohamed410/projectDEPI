import 'package:final_depi/features/technician_home/technician_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/extensions/validate.dart';
import '../../../../../core/services/Custom_button_widget.dart';
import '../../../../../core/services/custom_loading_overlay.dart';
import '../../../../../core/services/custom_text_field.dart';
import '../../../../../core/theme/app_colors.dart';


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
  State<SignupTechnicianScreen> createState() => _SignupTechnicianScreenState();
}

class _SignupTechnicianScreenState extends State<SignupTechnicianScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  String? _selectedSpecialization;
  String? _selectedExperience;

  String? _specializationError;
  String? _experienceError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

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

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    context.read<AuthBloc>().add(
      SignUpTechnicianRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        hourlyRate: double.parse(_hourlyRateController.text.trim()),
        password: _passwordController.text,
        specialization: _selectedSpecialization!,
        experience: _selectedExperience!,
      ),
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(

      listener: (context, state) {
        if (state is AuthSuccess && state.user.role == 'technician') {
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
              builder: (context) => const TechnicianHome(),
            ),
          );


        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const TechnicianHome(),
          ),
        );
      }
        else if (state is AuthFailure) {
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
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your full name';
                            }
                            return null;
                          },
                        ),

                        const SignupSectionLabel(title: 'Email Address'),
                        CustomTextField(
                          controller: _emailController,
                          hint: 'Enter your email address',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.mail_outline,
                            color: Color(0xFF8296B0),
                          ),
                          onValidate: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!Validations.validateEmail(value.trim())) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),

                        const SignupSectionLabel(title: 'Phone Number'),
                        CustomTextField(
                          controller: _phoneController,
                          hint: 'Enter your phone number',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.phone_outlined,
                            color: Color(0xFF8296B0),
                          ),
                          onValidate: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your phone number';
                            }
                            if (value.trim().length < 10) {
                              return 'Please enter a valid phone number';
                            }
                            return null;
                          },
                        ),

                        const SignupSectionLabel(title: 'Specialization'),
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

                        const SignupSectionLabel(title: 'Years of Experience'),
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
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your hourly rate';
                            }

                            final rate = double.tryParse(value.trim());

                            if (rate == null || rate <= 0) {
                              return 'Please enter a valid rate greater than 0';
                            }

                            return null;
                          },
                        ),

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

                        const SignupSectionLabel(title: 'Confirm Password'),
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
