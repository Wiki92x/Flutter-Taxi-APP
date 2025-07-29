import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationSearchWidget extends StatefulWidget {
  final Function(String, LatLng) onPickupSelected;
  final Function(String, LatLng) onDropoffSelected;
  final Function(LatLng, LatLng)? onRouteReady;

  const LocationSearchWidget({
    Key? key,
    required this.onPickupSelected,
    required this.onDropoffSelected,
    this.onRouteReady,
  }) : super(key: key);

  @override
  State<LocationSearchWidget> createState() => _LocationSearchWidgetState();
}

class _LocationSearchWidgetState extends State<LocationSearchWidget> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();
  final FocusNode _pickupFocus = FocusNode();
  final FocusNode _dropoffFocus = FocusNode();

  List<dynamic> _suggestions = [];
  Timer? _debounce;
  bool _isPickup = true;

  static const String _apiKey = 'AIzaSyCiq5y0Zwqa6qG83h05YIZ4qarCUC_DPqg';

  void _onTextChanged(String input) {
    print('⌨️ User typed: $input');
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (input.isNotEmpty) _fetchSuggestions(input);
    });
  }

  Future<void> _fetchSuggestions(String input) async {
    print('📤 Fetching suggestions for: $input');

    final response = await http.get(Uri.parse(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$_apiKey&components=country:iq',
    ));

    print('📥 Raw response: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ Suggestions: ${data['predictions']}');
      setState(() => _suggestions = data['predictions']);
    } else {
      print('❌ Failed to fetch suggestions: ${response.statusCode}');
    }
  }

  Future<void> _selectPlace(String placeId, String description) async {
    final detailUrl =
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$_apiKey';
    final response = await http.get(Uri.parse(detailUrl));

    if (response.statusCode == 200) {
      final detail = json.decode(response.body);
      final location = detail['result']['geometry']['location'];
      final latLng = LatLng(location['lat'], location['lng']);

      if (_isPickup) {
        _pickupController.text = description;
        widget.onPickupSelected(description, latLng);
      } else {
        _dropoffController.text = description;
        widget.onDropoffSelected(description, latLng);

        if (widget.onRouteReady != null) {
          final pickupLatLng = await _getLatLngFromText(_pickupController.text);
          if (pickupLatLng != null) {
            widget.onRouteReady!(pickupLatLng, latLng);
          }
        }
      }

      setState(() => _suggestions = []);
    }
  }

  Future<LatLng?> _getLatLngFromText(String address) async {
    final url =
        'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$_apiKey';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['results'].isNotEmpty) {
        final loc = data['results'][0]['geometry']['location'];
        return LatLng(loc['lat'], loc['lng']);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildInputField(
          controller: _pickupController,
          hint: 'Enter pickup location',
          focusNode: _pickupFocus,
          onChanged: (val) {
            _isPickup = true;
            _onTextChanged(val);
          },
        ),
        const SizedBox(height: 10),
        _buildInputField(
          controller: _dropoffController,
          hint: 'Enter drop-off location',
          focusNode: _dropoffFocus,
          onChanged: (val) {
            _isPickup = false;
            _onTextChanged(val);
          },
        ),
        if (_suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _suggestions.length,
              itemBuilder: (_, index) {
                final suggestion = _suggestions[index];
                return ListTile(
                  title: Text(suggestion['description']),
                  onTap: () => _selectPlace(
                    suggestion['place_id'],
                    suggestion['description'],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required FocusNode focusNode,
    required Function(String) onChanged,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    _pickupFocus.dispose();
    _dropoffFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }
}