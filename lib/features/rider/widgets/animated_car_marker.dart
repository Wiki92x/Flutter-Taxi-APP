import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math' as math;

class AnimatedCarMarker extends StatefulWidget {
  final List<LatLng> routePoints;
  final BitmapDescriptor carIcon;
  final Function(int) onPositionChanged;
  final Function() onRouteCompleted;
  final Duration animationDuration;
  
  const AnimatedCarMarker({
    super.key,
    required this.routePoints,
    required this.carIcon,
    required this.onPositionChanged,
    required this.onRouteCompleted,
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  State<AnimatedCarMarker> createState() => _AnimatedCarMarkerState();
}

class _AnimatedCarMarkerState extends State<AnimatedCarMarker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentIndex = 0;
  Marker? _carMarker;
  
  @override
  void initState() {
    super.initState();
    _setupAnimation();
  }
  
  void _setupAnimation() {
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear)
    )..addListener(() {
      _updateCarPosition();
    })..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _moveToNextPoint();
      }
    });
    
    // Initial marker position
    if (widget.routePoints.isNotEmpty) {
      _updateCarMarker(widget.routePoints.first, 0);
      _controller.forward();
    }
  }
  
  void _updateCarPosition() {
    if (_currentIndex >= widget.routePoints.length - 1) return;
    
    final startPoint = widget.routePoints[_currentIndex];
    final endPoint = widget.routePoints[_currentIndex + 1];
    
    // Interpolate between the current point and the next point
    final lat = startPoint.latitude + (endPoint.latitude - startPoint.latitude) * _animation.value;
    final lng = startPoint.longitude + (endPoint.longitude - startPoint.longitude) * _animation.value;
    
    // Calculate heading angle for car rotation
    final bearing = _calculateBearing(startPoint, endPoint);
    
    _updateCarMarker(LatLng(lat, lng), bearing);
  }
  
  void _updateCarMarker(LatLng position, double rotation) {
    setState(() {
      _carMarker = Marker(
        markerId: const MarkerId('car'),
        position: position,
        icon: widget.carIcon,
        rotation: rotation,
        anchor: const Offset(0.5, 0.5),
      );
    });
  }
  
  void _moveToNextPoint() {
    _currentIndex++;
    widget.onPositionChanged(_currentIndex);
    
    if (_currentIndex < widget.routePoints.length - 1) {
      _controller.reset();
      _controller.forward();
    } else {
      widget.onRouteCompleted();
    }
  }
  
  double _calculateBearing(LatLng start, LatLng end) {
    final dLon = (end.longitude - start.longitude);
    final y = math.sin(dLon) * math.cos(end.latitude);
    final x = math.cos(start.latitude) * math.sin(end.latitude) -
        math.sin(start.latitude) * math.cos(end.latitude) * math.cos(dLon);
    final bearing = math.atan2(y, x);
    
    // Convert to degrees
    return ((bearing * 180 / math.pi) + 360) % 360;
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Markers are rendered by the GoogleMap widget, not directly
    // This Widget is just a controller for the marker animation
    return const SizedBox.shrink();
  }
}

// No duplicate import needed
