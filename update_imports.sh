#!/bin/bash

# This script updates import statements throughout the project
# Created by GitHub Copilot

echo "Updating import statements..."

# 1. Update app theme imports
find lib -type f -name "*.dart" -exec sed -i '' 's|import.*app_theme_complete_fixed.dart|import "../../../theme/app_theme_fixed.dart"|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|import.*app_theme_complete.dart|import "../../../theme/app_theme_fixed.dart"|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|import.*utils/app_theme_fixed.dart|import "../../../theme/app_theme_fixed.dart"|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|import.*utils/app_theme.dart|import "../../../theme/app_theme_fixed.dart"|g' {} \;

# 2. Update class references
find lib -type f -name "*.dart" -exec sed -i '' 's/AppTheme /AppThemeFixed /g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's/AppTheme\./AppThemeFixed./g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's/DriverDashboardScreenFixed/DriverDashboardScreen/g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's/LoginScreenFixed/LoginScreen/g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's/RideSocketServiceFixed/RideSocketService/g' {} \;

# 3. Fix imports for files that moved
find lib -type f -name "*.dart" -exec sed -i '' 's|driver_dashboard_screen_fixed|driver_dashboard_screen|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|driver_dashboard_screen_diagnostic|driver_dashboard_screen|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|driver_dashboard_screen_final|driver_dashboard_screen|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|login_screen_fixed|login_screen|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|ride_socket_service_fixed|ride_socket_service|g' {} \;
find lib -type f -name "*.dart" -exec sed -i '' 's|ride_state_service_fixed_complete|ride_state_service|g' {} \;

echo "Import statements updated!"
