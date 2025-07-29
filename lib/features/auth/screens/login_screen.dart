// lib/features/auth/screens/login_screen.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../../../utils/color_extensions.dart';
import '../../../theme/app_theme_fixed.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../services/socket_initializer.dart';  // Added socket initializer
import '../../../services/auth_firebase_adapter.dart'; // Import Firebase adapter
import 'dart:convert';  // For JSON encoding

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  
  // Animation controllers
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    AppLogger.enter('LoginScreen.initState', tag: 'Auth');
    
    // Initialize animation controller with staggered timing
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    
    // Waze-style animations with sequence of effects
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.1, 0.8, curve: Curves.easeOutCubic),
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.1, 0.9, curve: Curves.easeOutQuint),
    ));
    
    // Start the animation
    _animController.forward();
    AppLogger.debug('Login screen animations initialized', tag: 'Auth');
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return AppThemeFixed.inputDecoration(hint, icon);
  }

  @override
  void dispose() {
    _emailPhoneController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    AppLogger.enter('_login', tag: 'Auth');
    if (!_formKey.currentState!.validate()) {
      AppLogger.debug('Form validation failed', tag: 'Auth');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final email = _emailPhoneController.text.trim();
      AppLogger.info('Attempting to login with backend: $email', tag: 'Auth');
      
      // Use backend AuthService instead of Firebase adapter
      final authService = AuthService();
      final user = await authService.login(
        email,
        _passwordController.text,
      );

      if (user != null) {
        AppLogger.info('Login successful! User: ${jsonEncode(user)}', tag: 'Auth');
        _showSuccess('Login successful!');
        
        // Initialize socket connection with the user ID
        if (user['id'] != null) {
          AppLogger.info('Initializing socket after login: ${user['id']} (${user['role']})', tag: 'Auth');
          final socketInitializer = SocketInitializerService();
          socketInitializer.initializeSocket(user['id'], user['role']);
        }
        
        String route = user['role'] == 'driver'
            ? '/driver-dashboard'
            : '/rider-dashboard';
            
        AppLogger.debug('Navigating to route: $route', tag: 'Auth');
        Navigator.pushReplacementNamed(context, route);
        AppLogger.debug('Navigation complete', tag: 'Auth');
      } else {
        AppLogger.warning('Login returned null user', tag: 'Auth');
        _showError('Login failed. Please check your credentials.');
      }
    } catch (e, stackTrace) {
      String errorMessage = 'Login error occurred';
      if (e.toString().contains('Invalid credentials')) {
        errorMessage = 'Invalid email/phone or password. Please try again.';
        AppLogger.warning('Invalid credentials: ${_emailPhoneController.text.trim()}', tag: 'Auth');
      } else if (e.toString().contains('Login failed:')) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        AppLogger.error('Login failed: $errorMessage', tag: 'Auth', error: e, stackTrace: stackTrace);
      } else {
        AppLogger.error('Unexpected login error', tag: 'Auth', error: e, stackTrace: stackTrace);
      }
      _showError(errorMessage);
    } finally {
      setState(() => _isLoading = false);
      AppLogger.exit('_login', tag: 'Auth');
    }
  }
  
  void _forgotPassword() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          top: 24,
          left: 24, 
          right: 24
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const Text(
              'Reset Password',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Enter your email or phone number to receive a reset link',
              style: TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextFormField(
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Email or Phone', Icons.mail_outline),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password reset link has been sent!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('SEND RESET LINK', style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    AppLogger.debug('Showing error message: $message', tag: 'Auth');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppThemeFixed.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccess(String message) {
    AppLogger.debug('Showing success message: $message', tag: 'Auth');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppThemeFixed.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppLogger.debug('Building LoginScreen UI', tag: 'Auth');
    return Scaffold(
      backgroundColor: AppThemeFixed.darkBackground,
      body: SafeArea(
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // App logo with primary color
                      Icon(
                        Icons.local_taxi,
                        size: 70,
                        color: AppThemeFixed.primaryColor,
                      ),
                    
                    const SizedBox(height: 40),
                    
                    // Main form area with themed background
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: AppThemeFixed.cardDecoration,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Welcome Back',
                              style: TextStyle(
                                color: AppThemeFixed.primaryColor,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Login to continue your journey',
                              style: TextStyle(
                                color: AppThemeFixed.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 32),
                            
                            // Email/Phone field
                            TextFormField(
                              controller: _emailPhoneController,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputDecoration(
                                'Email or Phone', 
                                Icons.person
                              ),
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Please enter email or phone';
                                }
                                final trimmedValue = value!.trim();
                                if (trimmedValue.contains('@')) {
                                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                      .hasMatch(trimmedValue)) {
                                    return 'Please enter a valid email';
                                  }
                                } else {
                                  if (!RegExp(r'^\+?[0-9]{10,15}$')
                                      .hasMatch(trimmedValue)) {
                                    return 'Please enter a valid phone number';
                                  }
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Password field
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                                hintStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white10,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.white60,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isPasswordVisible = !_isPasswordVisible;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Please enter your password';
                                }
                                if ((value?.length ?? 0) < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: 10),
                            
                            // Forgot password
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _forgotPassword,
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppThemeFixed.accentColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 30),
                            
                            // Login button
                            ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: AppThemeFixed.primaryButtonStyle,
                              child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.black87,
                                    ),
                                  )
                                : const Text(
                                    'LOGIN',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Debug options (only visible in debug builds)
                            Visibility(
                              visible: true, // Set to false for production
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/firebase-debug');
                                },
                                child: const Text(
                                  'Firebase Debug Screen',
                                  style: TextStyle(color: Colors.amber),
                                ),
                              ),
                            ),
                            
                            // Register option
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Don't have an account? ",
                                  style: TextStyle(color: Colors.white70),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushReplacementNamed(context, '/register');
                                  },
                                  child: Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      color: AppThemeFixed.accentColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // App version and build info
                    const Text(
                      'Ahmed Taxi v1.0.0 (beta)',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Build platform indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 14,
                          color: Colors.white38,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'macOS',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreenFixed extends StatelessWidget {
  final String userType;
  
  const LoginScreenFixed({Key? key, required this.userType}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return LoginScreen();
  }
}
