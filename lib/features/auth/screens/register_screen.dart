// register_screen.dart
import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'dart:ui';
import '../services/auth_service.dart';
import '../../../services/auth_firebase_adapter.dart'; // Import Firebase adapter
import '../../../config/app_config.dart';
import '../../../theme/app_theme_fixed.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../services/socket_initializer.dart';  // Added socket initializer

class RegisterScreen extends StatefulWidget {
  final String userType;

  const RegisterScreen({super.key, required this.userType});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  late String _selectedRole;
  
  // Animation controllers
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    AppLogger.enter('RegisterScreen.initState', tag: 'Auth');
    
    // Set default role based on app flavor
    if (AppConfig.isDriverApp) {
      _selectedRole = 'driver';
      AppLogger.debug('Setting default role: driver (from app flavor)', tag: 'Auth');
    } else {
      _selectedRole = 'rider'; // Default to rider for other cases
    }
    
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
    AppLogger.debug('Register screen animations initialized', tag: 'Auth');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return AppThemeFixed.inputDecoration(hint, icon);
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

  Future<void> _register() async {
    AppLogger.enter('_register', tag: 'Auth');
    
    if (!_formKey.currentState!.validate()) {
      AppLogger.debug('Form validation failed', tag: 'Auth');
      return;
    }
    
    // Check if passwords match
    if (_passwordController.text != _confirmPasswordController.text) {
      AppLogger.warning('Passwords do not match', tag: 'Auth');
      _showError('Passwords do not match');
      return;
    }
    
    setState(() => _isLoading = true);

    try {
      AppLogger.info('Attempting to register user with backend: ${_emailController.text.trim()}', tag: 'Auth');
      AppLogger.debug('Registration details: name=${_nameController.text.trim()}, role=${_selectedRole}', tag: 'Auth');
      
      // Use backend AuthService instead of Firebase adapter
      final authService = AuthService();
      final user = await authService.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: _selectedRole, // Use the selected role (rider/driver)
      );

      if (user != null) {
        AppLogger.info('Registration successful: ${user['id']} (${user['role']})', tag: 'Auth');
        _showSuccess('Registration successful!');
        
        // Initialize socket connection with the user ID
        if (user['id'] != null) {
          AppLogger.info('Initializing socket for newly registered user: ${user['id']}', tag: 'Auth');
          final socketInitializer = SocketInitializerService();
          socketInitializer.initializeSocket(user['id'], user['role']);
        }
        
        // Navigate to the appropriate dashboard based on user role
        String route = user['role'] == 'driver'
            ? '/driver-dashboard'
            : '/rider-dashboard';
            
        AppLogger.debug('Navigating to route: $route after successful registration', tag: 'Auth');
        Navigator.pushReplacementNamed(context, route);
      } else {
        AppLogger.warning('Registration returned null user', tag: 'Auth');
        _showError('Registration failed.');
      }
    } catch (e, stackTrace) {
      // Extract meaningful error message from exception
      String errorMessage;
      String errorString = e.toString();
      
      // Clean up the error message
      if (errorString.contains('Exception:')) {
        errorMessage = errorString.split('Exception:')[1].trim();
      } else {
        errorMessage = errorString;
      }
      
      // Provide more user-friendly messages for common errors
      if (errorMessage.contains('already exists') || errorMessage.contains('already registered')) {
        errorMessage = 'Email or phone is already registered.';
      } else if (errorMessage.contains('phone')) {
        errorMessage = 'Invalid phone number. Please use international format with country code (e.g. +12345678901).';
      } else if (errorMessage.contains('email')) {
        errorMessage = 'Invalid email format or email is already registered.';
      } else if (errorMessage.contains('network')) {
        errorMessage = 'Network error. Please check your internet connection and try again.';
      } else if (errorMessage.contains('server')) {
        errorMessage = 'Server error. Please try again later.';
      } else if (errorMessage.contains('timeout')) {
        errorMessage = 'Request timed out. Please try again.';
      } else if (!errorMessage.contains('Please') && errorMessage.length < 15) {
        // If it's a short generic error without guidance, make it more helpful
        errorMessage = 'Registration failed: $errorMessage. Please try again or contact support.';
      }
      
      AppLogger.error('Registration error: $errorMessage', tag: 'Auth', error: e, stackTrace: stackTrace);
      _showError(errorMessage);
    } finally {
      setState(() => _isLoading = false);
      AppLogger.exit('_register', tag: 'Auth');
    }
  }
  
  Widget _buildRoleOption(String role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: isSelected ? Colors.greenAccent.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.greenAccent : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.greenAccent : Colors.white,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.greenAccent : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to determine the available role options based on app flavor
  List<String> _getAvailableRoles() {
    if (AppConfig.isDriverApp) {
      return ['driver'];
    } else if (AppConfig.isRiderApp) {
      return ['rider', 'driver']; // In rider app, both options are available
    } else {
      return ['rider', 'driver'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back button
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        iconSize: 20,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Header
                      const Text(
                        'Create Account',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign up to start your journey',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Main form area with slightly darker background
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121212),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Full Name
                              TextFormField(
                                controller: _nameController,
                                style: const TextStyle(color: Colors.white),
                                decoration: _inputDecoration('Full Name', Icons.person),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your name';
                                  } else if (value.trim().length < 3) {
                                    return 'Name must be at least 3 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              
                              // Email
                              TextFormField(
                                controller: _emailController,
                                style: const TextStyle(color: Colors.white),
                                keyboardType: TextInputType.emailAddress,
                                decoration: _inputDecoration('Email Address', Icons.email),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter email address';
                                  } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              
                              // Phone
                              TextFormField(
                                controller: _phoneController,
                                style: const TextStyle(color: Colors.white),
                                keyboardType: TextInputType.phone,
                                decoration: _inputDecoration('Phone Number (e.g. +12345678901)', Icons.phone)
                                  .copyWith(
                                    prefixText: _phoneController.text.startsWith('+') ? null : '+',
                                    prefixStyle: TextStyle(color: Colors.white70),
                                    helperText: 'Include country code (e.g. +1 for US)',
                                    helperStyle: TextStyle(color: Colors.white60, fontSize: 12),
                                  ),
                                onChanged: (value) {
                                  // Ensure the phone number always has a + prefix
                                  if (value.isNotEmpty && !value.startsWith('+')) {
                                    _phoneController.text = '+' + value;
                                    _phoneController.selection = TextSelection.fromPosition(
                                      TextPosition(offset: _phoneController.text.length)
                                    );
                                  }
                                },
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter phone number';
                                  } 
                                  
                                  // Clean the phone number for validation (remove spaces, dashes, etc.)
                                  final cleanedPhone = value.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
                                  
                                  // Must start with + and have at least 10 digits after the country code
                                  if (!cleanedPhone.startsWith('+')) {
                                    return 'Phone number must start with + and country code';
                                  } else if (!RegExp(r'^\+\d{10,15}$').hasMatch(cleanedPhone)) {
                                    return 'Please enter a valid phone number with country code';
                                  }
                                  return null;
                                },
                              ),
                              // Phone number format help text
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0, left: 8.0),
                                child: Text(
                                  'Use international format with country code (e.g., +12345678901)',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              // Password
                              TextFormField(
                                controller: _passwordController,
                                style: const TextStyle(color: Colors.white),
                                decoration: _inputDecoration('Password', Icons.lock)
                                  .copyWith(
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                        color: Colors.white70,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                  ),
                                obscureText: !_isPasswordVisible,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter password';
                                  } else if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              
                              // Confirm Password
                              TextFormField(
                                controller: _confirmPasswordController,
                                style: const TextStyle(color: Colors.white),
                                decoration: _inputDecoration('Confirm Password', Icons.lock)
                                  .copyWith(
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                        color: Colors.white70,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                        });
                                      },
                                    ),
                                  ),
                                obscureText: !_isConfirmPasswordVisible,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please confirm your password';
                                  } else if (value != _passwordController.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              
                              // Role Selection
                              if (!AppConfig.isDriverApp) ...[
                                const Text(
                                  'I want to register as:',
                                  style: TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildRoleOption('rider', 'Rider', Icons.person),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildRoleOption('driver', 'Driver', Icons.drive_eta),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                // For driver app, only show driver role
                                const Text(
                                  'Registering as a Driver',
                                  style: TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: _buildRoleOption('driver', 'Driver', Icons.drive_eta),
                                ),
                              ],
                              const SizedBox(height: 32),
                              
                              // Register Button - clean and simple
                              SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _register,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.greenAccent,
                                    foregroundColor: Colors.black,
                                    disabledBackgroundColor: Colors.greenAccent.withOpacity(0.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: _isLoading
                                    ? const SizedBox(
                                        width: 24, 
                                        height: 24, 
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.black54)
                                        ),
                                      )
                                    : const Text(
                                        'CREATE ACCOUNT',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              // Already have account
                              Center(
                                child: TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: RichText(
                                    text: const TextSpan(
                                      text: "Already have an account? ",
                                      style: TextStyle(color: Colors.white70, fontSize: 14),
                                      children: [
                                        TextSpan(
                                          text: 'Sign In',
                                          style: TextStyle(
                                            color: Colors.greenAccent,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
