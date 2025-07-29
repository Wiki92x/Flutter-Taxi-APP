// lib/utils/car_icon_provider.dart
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../utils/app_logger_fixed.dart';

/// A utility class that handles the creation and caching of car icons for the map
class CarIconProvider {
  // Singleton pattern
  static final CarIconProvider _instance = CarIconProvider._internal();
  factory CarIconProvider() => _instance;
  CarIconProvider._internal() {
    // Preload all car icons on initialization
    _preloadCarIcons();
  }

  // Cache for BitmapDescriptors
  final Map<String, BitmapDescriptor> _iconCache = {};
  
  // Default car icon size
  static const double kDefaultIconSize = 80.0;
  
  // List of available car types
  static const List<String> carTypes = ['economy', 'comfort', 'premium', 'family', 'accessible'];
  
  // Preload all car icons
  Future<void> _preloadCarIcons() async {
    AppLogger.info('Preloading car icons', tag: 'CarIconProvider');
    for (final carType in carTypes) {
      try {
        await getCarIcon(carType);
        AppLogger.info('Preloaded icon for $carType', tag: 'CarIconProvider');
      } catch (e) {
        AppLogger.warning('Failed to preload icon for $carType: $e', tag: 'CarIconProvider');
      }
    }
  }

  /// Get a car icon BitmapDescriptor by car type
  /// Returns a cached icon if available, otherwise creates a new one
  Future<BitmapDescriptor> getCarIcon(String carType) async {
    // Normalize car type name (remove spaces, lowercase)
    final normalizedCarType = carType.toLowerCase().replaceAll(' ', '_');
    
    // Check if we already have this icon cached
    if (_iconCache.containsKey(normalizedCarType)) {
      AppLogger.debug('Returning cached icon for $normalizedCarType', tag: 'CarIconProvider');
      return _iconCache[normalizedCarType]!;
    }

    // Try to load from assets
    try {
      AppLogger.debug('Loading icon for $normalizedCarType', tag: 'CarIconProvider');
      final icon = await _createIconFromAsset('assets/icons/${normalizedCarType}_car.png');
      _iconCache[normalizedCarType] = icon;
      return icon;
    } catch (e) {
      AppLogger.error('Error loading car icon for $normalizedCarType: $e', tag: 'CarIconProvider');
      
      // Try each fallback in order
      for (final fallbackType in carTypes) {
        if (fallbackType != normalizedCarType) {
          try {
            AppLogger.warning('Trying fallback icon: $fallbackType for $normalizedCarType', tag: 'CarIconProvider');
            final fallbackIcon = await _createIconFromAsset('assets/icons/${fallbackType}_car.png');
            _iconCache[normalizedCarType] = fallbackIcon;
            return fallbackIcon;
          } catch (e2) {
            AppLogger.debug('Fallback icon $fallbackType failed: $e2', tag: 'CarIconProvider');
            // Continue to next fallback
          }
        }
      }
      
      // If all else fails, create a colored circle as the icon
      AppLogger.warning('⚠️ Using default marker as last resort for $normalizedCarType', tag: 'CarIconProvider');
      final defaultIcon = await _createColoredCircleIcon(getColorForCarType(normalizedCarType));
      _iconCache[normalizedCarType] = defaultIcon;
      return defaultIcon;
    }
  }

  /// Create a BitmapDescriptor from an asset image
  Future<BitmapDescriptor> _createIconFromAsset(String assetPath, {double size = kDefaultIconSize}) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      
      // Use targetWidth to resize the image if needed
      final ui.Codec codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: size.toInt(),
      );
      final ui.FrameInfo fi = await codec.getNextFrame();
      final ByteData? byteData = await fi.image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) {
        throw Exception('Failed to convert image to PNG format');
      }
      
      return BitmapDescriptor.fromBytes(byteData.buffer.asUint8List());
    } catch (e) {
      AppLogger.error('Error in _createIconFromAsset for $assetPath: $e', tag: 'CarIconProvider');
      throw Exception('Invalid image data: $e');
    }
  }
  
  /// Create a colored circle icon as a fallback
  Future<BitmapDescriptor> _createColoredCircleIcon(Color color) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..color = color;
    
    // Draw a circle
    canvas.drawCircle(
      const Offset(kDefaultIconSize / 2, kDefaultIconSize / 2),
      kDefaultIconSize / 2,
      paint,
    );
    
    // Add car icon if possible
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '🚕',
        style: TextStyle(
          fontSize: kDefaultIconSize * 0.7,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (kDefaultIconSize - textPainter.width) / 2,
        (kDefaultIconSize - textPainter.height) / 2,
      ),
    );
    
    final img = await pictureRecorder.endRecording().toImage(
      kDefaultIconSize.toInt(),
      kDefaultIconSize.toInt(),
    );
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw Exception('Failed to create circle icon');
    
    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  }
  
  /// Get a color for a car type
  Color getColorForCarType(String carType) {
    switch (carType.toLowerCase()) {
      case 'economy':
        return Colors.green;
      case 'comfort':
        return Colors.blue;
      case 'premium':
        return Colors.amber;
      case 'family':
        return Colors.orange;
      case 'accessible':
        return Colors.purple;
      default:
        return Colors.red;
    }
  }
}

// We're removing the duplicate ColorExtensions from this file
// The main ColorExtensions class is now in lib/utils/color_extensions.dart
