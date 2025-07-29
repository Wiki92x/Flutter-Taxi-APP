#!/bin/bash

# Exit script if any command fails
set -e

echo "----------------------------------------------------"
echo "🔍 Starting Ahmed Taxi Driver Socket Diagnostic Test"
echo "----------------------------------------------------"

# Navigate to the project directory
cd "$( cd "$(dirname "$0")" ; pwd -P )"

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed or not in the PATH"
    exit 1
fi

# Clean the project
echo "🧹 Cleaning project..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Run the Driver app with fixed main file
echo "🚀 Running the fixed driver app..."
flutter run -t lib/main_driver.dart

echo "✅ Driver app test completed"
