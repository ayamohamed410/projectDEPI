import 'package:final_depi/features/technician_home/technician_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';



import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/assets_app.dart';
import '../../../../../core/extensions/validate.dart';
import '../../../../../core/services/Custom_button_widget.dart';
import '../../../../../core/services/custom_loading_overlay.dart';
import '../../../../../core/services/custom_text_field.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../home/presentation/screens/customer_shell.dart';

import '../../../../home/presentation/screens/customer_shell.dart';
import '../../bloc/auth_bloc.dart';
import '../../bloc/auth_event.dart';
import '../forgetPassword/forget_password.dart';
import '../register/selection_screen.dart';
import '../../bloc/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  void _login() {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        LoginRequested(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
    }
  }
  @override
  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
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
                      'Login successful!',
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

          if (state.user.role == 'customer') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const CustomerShell(),
              ),
            );
          } else if (state.user.role == 'technician') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const TechnicianShell(),
              ),
            );
          }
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
            message: 'Logging in to your account...',
            child: Scaffold(
              backgroundColor: ColorsApp.whiteColor,
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: height * 0.025),

                        Center(
                          child: Image.asset(
                            AssetsApp.logoSplash,
                            height: height * 0.14,
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          '7elhaly',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: ColorsApp.primaryColor,
                            letterSpacing: 0.5,
                          ),
                        ),

                        const SizedBox(height: 30),

                        const Text(
                          'Welcome Back!',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            color: ColorsApp.primaryColor,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Log in to continue to your account.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: ColorsApp.greyColor,
                          ),
                        ),

                        const SizedBox(height: 28),

                        const Text(
                          'Email Address',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ColorsApp.primaryColor,
                          ),
                        ),

                        const SizedBox(height: 9),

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
                              return 'Please enter your e-mail';
                            }

                            if (!Validations.validateEmail(value.trim())) {
                              return 'Please enter a valid e-mail';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ColorsApp.primaryColor,
                          ),
                        ),

                        const SizedBox(height: 9),

                        CustomTextField(
                          controller: _passwordController,
                          isPassword: true,
                          maxLines: 1,
                          hint: 'Enter your password',
                          hintColor: ColorsApp.greyColor,
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF8296B0),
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

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: state is AuthLoading
                                ? null
                                : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const ForgetPasswordScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                              foregroundColor: ColorsApp.BlueColor,
                            ),
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        CustomButtonWidget(
                          onPressed: state is AuthLoading ? null : _login,
                          buttonText: 'Log In',
                          height: 54,
                        ),

                        const SizedBox(height: 24),

                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account? ",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ColorsApp.primaryColor,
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
                                      const SelectionScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Create Account',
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

                        const SizedBox(height: 25),

                        const Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Color(0xFFE0E5EC),
                                thickness: 1,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'OR',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: ColorsApp.greyColor,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Color(0xFFE0E5EC),
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        CustomButtonWidget(
                          buttonText: 'Continue with Google',
                          icon: AssetsApp.googleIcon,
                          height: 54,
                          backgroundColor: ColorsApp.whiteColor,
                          sideColor: const Color(0xFFD7DDE6),
                          textColor: ColorsApp.primaryColor,
                          onPressed: state is AuthLoading
                              ? null
                              : () {
                            context.read<AuthBloc>().add(
                              const GoogleLoginRequested(),
                            );
                          },
                        ),

                        const SizedBox(height: 16),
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
