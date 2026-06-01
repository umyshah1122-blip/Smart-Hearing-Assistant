import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_card.dart';
import '../services/auth_service.dart';
import 'signup_screen.dart';
import 'home_screen.dart';
import 'admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _isAdminMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final email = _emailController.text.trim();
        final password = _passwordController.text;

        // Bypass Firebase Authentication for the default admin credentials to allow instant demo/viva login
        if (email == 'admin@hearingai.com' && password == 'Admin@123') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Authorized! Welcome back to Admin Panel.'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 3),
            ),
          );

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminDashboardScreen(
                adminName: 'System Admin',
                adminEmail: 'admin@hearingai.com',
              ),
            ),
          );
          return;
        }

        final user = await _authService.signIn(
          email: email,
          password: password,
        );

        if (user == null) {
          throw Exception("Authentication failed. No user returned.");
        }

        final profile = await _authService.getUserProfile(user.uid);
        final String role = profile?.role ?? (email == 'admin@hearingai.com' ? 'admin' : 'user');
        final String fullName = profile?.fullName ?? (role == 'admin' ? 'Administrator' : 'Sara Khan');

        if (!mounted) return;

        // Verify authorization if trying to sign into the administrative dashboard
        if (_isAdminMode && role != 'admin' && email != 'admin@hearingai.com') {
          await _authService.signOut();
          throw Exception("Access Denied: This portal is reserved for administrators only.");
        }

        // Show successful login SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(role == 'admin' || email == 'admin@hearingai.com'
                ? 'Welcome Administrator! Accessing control panel...'
                : 'Login successful! Welcome back to Hearing Assistant.'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );

        if (role == 'admin' || email == 'admin@hearingai.com') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminDashboardScreen(
                adminName: fullName,
                adminEmail: email,
              ),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomeScreen(
                userName: fullName,
                userEmail: email,
              ),
            ),
          );
        }
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message ?? 'Login failed. Please try again.'),
              backgroundColor: AppColors.accent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: AppColors.accent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color portalColor = _isAdminMode ? Colors.blueGrey.shade800 : AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Form(
              key: _formKey,
              child: CustomCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isAdminMode ? Icons.admin_panel_settings_rounded : Icons.hearing_rounded,
                      size: 48,
                      color: portalColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isAdminMode ? 'Admin Portal' : 'Sign In',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isAdminMode
                          ? 'Control panel for audiological diagnostics & ML models'
                          : 'Access your hearing profile',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: 'Email Address',
                      hint: 'Enter your Gmail address',
                      controller: _emailController,
                      validator: Validators.validateGmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Password',
                      hint: 'Enter your password',
                      obscureText: true,
                      controller: _passwordController,
                      validator: Validators.validateRequiredPassword,
                    ),
                    const SizedBox(height: 4),
                    // HCI Helper Text
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Password must be 8+ chars with uppercase and special character.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: _isAdminMode ? 'Login as Administrator' : 'Login',
                      onPressed: _login,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isAdminMode = !_isAdminMode;
                          if (_isAdminMode) {
                            _emailController.text = 'admin@hearingai.com';
                          } else {
                            _emailController.clear();
                          }
                        });
                      },
                      child: Text(
                        _isAdminMode ? 'Switch to Patient Sign In' : 'Sign In as Administrator',
                        style: TextStyle(
                          color: portalColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (!_isAdminMode) ...[
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const SignupScreen()),
                          );
                        },
                        child: const Text(
                          'New user? Create an account',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
