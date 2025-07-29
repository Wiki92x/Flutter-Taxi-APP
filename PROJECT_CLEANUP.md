# Ahmed Taxi Clean

This is a cleaned-up version of the Ahmed Taxi app with consolidated files and consistent theming.

## Project Structure

- `lib/` - Main source code
  - `theme/` - Contains global theme definitions
    - `app_theme_fixed.dart` - The main theme file used throughout the app
  - `features/` - Feature-based modules
    - `auth/` - Authentication related code
    - `driver/` - Driver-specific features
    - `rider/` - Rider-specific features
  - `utils/` - Utility functions and helpers
  - `config/` - App configuration
  - `widgets/` - Shared widgets

## File Consolidation

The project has been cleaned up by consolidating duplicate files:

1. **Theme Files**: All theme definitions are now in `lib/theme/app_theme_fixed.dart`
2. **Dashboard Screens**: Consolidated into a single `driver_dashboard_screen.dart`
3. **Login Screens**: Consolidated into a single `login_screen.dart`
4. **Socket Services**: Consolidated into a single `ride_socket_service.dart`
5. **Ride State Services**: Consolidated into a single `ride_state_service.dart`

Original files have been backed up in the `backup/` directory.

## Scripts

Two scripts are provided to help with file consolidation:

1. `consolidate_files.sh` - Consolidates duplicate files and creates backups
2. `update_imports.sh` - Updates import statements throughout the project

To run these scripts:

```bash
# Make scripts executable
chmod +x consolidate_files.sh
chmod +x update_imports.sh

# Run scripts
./consolidate_files.sh
./update_imports.sh
```

## Main Entry Points

- `lib/main_driver.dart` - Entry point for the driver app
- `lib/main_rider.dart` - Entry point for the rider app
- `lib/main_driver_fixed.dart` - Updated entry point for the driver app

## Theme Usage

The theme system uses `AppThemeFixed` which provides:

- Color constants via static properties
- Color access via `colors` object
- Common UI elements like `inputDecoration`, `cardDecoration`, and `primaryButtonStyle`

Example usage:

```dart
// Using static color properties
color: AppThemeFixed.primaryColor,

// Using colors object
color: AppThemeFixed.colors.primary,

// Using theme utilities
decoration: AppThemeFixed.cardDecoration,
style: AppThemeFixed.primaryButtonStyle,
```

## Socket Communication

The ride request flow between driver and rider has been fixed by ensuring event names match on both ends:

1. **Rider App**: Emits the `request_ride` event when requesting a ride
2. **Driver App**: Listens for multiple event names to ensure compatibility:
   - `rideRequest` - Legacy event name
   - `requestRide` - Alternative event name
   - `new_ride_request` - Backend event name
   - `request_ride` - Rider app event name

## Debugging Tools

The driver dashboard includes debugging tools to help troubleshoot socket communication:

1. **Connection Status Indicator**: Shows if the socket is connected
2. **Check Socket Status**: Button to verify the socket instance is available
3. **Test Emit Ride Request**: Button to send a test ride request to verify handling

## Common Issues Fixed

1. **Alpha Color Values**: Replaced all instances of `withAlphaValue` with standard Flutter's `withOpacity`
2. **Socket Event Naming**: Made event names consistent between rider and driver apps
3. **Error Handling**: Added robust error logging and user feedback throughout the app

## Testing

To test the communication between driver and rider apps:

1. Run the driver app: `flutter run -t lib/main_driver.dart`
2. Run the rider app: `flutter run -t lib/main_rider.dart`
3. Log in to both apps
4. Request a ride from the rider app
5. Verify the driver receives the request
