#!/bin/bash

# This script consolidates duplicated files in the project
# Created by GitHub Copilot

echo "Starting project file consolidation..."

# 1. Create backups
echo "Creating backup folders..."
mkdir -p backup/utils
mkdir -p backup/features/auth/screens
mkdir -p backup/features/driver/screens
mkdir -p backup/features/driver/services

# 2. Theme files consolidation
echo "Consolidating theme files..."
cp -p lib/theme/app_theme_fixed.dart backup/
if [ -f lib/utils/app_theme.dart ]; then
    mv lib/utils/app_theme.dart backup/utils/
fi
if [ -f lib/utils/app_theme_fixed.dart ]; then
    mv lib/utils/app_theme_fixed.dart backup/utils/
fi
if [ -f lib/utils/app_theme_complete.dart ]; then
    mv lib/utils/app_theme_complete.dart backup/utils/
fi
if [ -f lib/utils/app_theme_complete_fixed.dart ]; then
    mv lib/utils/app_theme_complete_fixed.dart backup/utils/
fi

# 3. Dashboard screen consolidation
echo "Consolidating dashboard screens..."
cp -p lib/features/driver/screens/driver_dashboard_screen_fixed.dart lib/features/driver/screens/driver_dashboard_screen.dart
cp -p lib/features/driver/screens/driver_dashboard_screen.dart backup/features/driver/screens/

if [ -f lib/features/driver/screens/driver_dashboard_screen_diagnostic.dart ]; then
    mv lib/features/driver/screens/driver_dashboard_screen_diagnostic.dart backup/features/driver/screens/
fi
if [ -f lib/features/driver/screens/driver_dashboard_screen_final.dart ]; then
    mv lib/features/driver/screens/driver_dashboard_screen_final.dart backup/features/driver/screens/
fi

# 4. Login screen consolidation
echo "Consolidating login screens..."
cp -p lib/features/auth/screens/login_screen_fixed.dart lib/features/auth/screens/login_screen.dart
cp -p lib/features/auth/screens/login_screen.dart backup/features/auth/screens/

# 5. Socket service consolidation
echo "Consolidating socket services..."
cp -p lib/features/driver/services/ride_socket_service_fixed.dart lib/features/driver/services/ride_socket_service.dart
cp -p lib/features/driver/services/ride_socket_service.dart backup/features/driver/services/

# 6. Ride state service consolidation
echo "Consolidating ride state services..."
if [ -f lib/features/driver/services/ride_state_service_fixed.dart ]; then
    cp -p lib/features/driver/services/ride_state_service_fixed_complete.dart lib/features/driver/services/ride_state_service.dart
    mv lib/features/driver/services/ride_state_service_fixed.dart backup/features/driver/services/
fi

echo "Consolidation complete! Backup files have been created in the backup directory."
echo "You can now update imports as needed."
