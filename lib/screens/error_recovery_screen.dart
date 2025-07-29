import 'package:flutter/material.dart';
import '../config/app_config.dart';

/// A screen that is shown when the app encounters a critical initialization error
class ErrorRecoveryScreen extends StatelessWidget {
  final String errorMessage;
  final VoidCallback? onRetry;

  const ErrorRecoveryScreen({
    super.key, 
    this.errorMessage = 'The application encountered an error during initialization.',
    this.onRetry
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = true; // Since your app seems to use dark theme
    final String appType = AppConfig.isDriverApp 
        ? 'Driver' 
        : AppConfig.isRiderApp 
            ? 'Rider' 
            : 'Taxi';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: isDarkMode ? const Color(0xFF101010) : Colors.white,
        appBar: AppBar(
          backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.blue,
          title: Text('Ahmed $appType App'),
          elevation: 0,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: isDarkMode ? Colors.redAccent : Colors.red,
                ),
                const SizedBox(height: 24),
                Text(
                  'Initialization Error',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 32),
                if (onRetry != null)
                  ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode ? Colors.deepOrangeAccent : Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text('Retry'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
