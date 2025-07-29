import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";

class DriverKycScreen extends StatefulWidget {
  const DriverKycScreen({super.key});

  @override
  State<DriverKycScreen> createState() => _DriverKycScreenState();
}

class _DriverKycScreenState extends State<DriverKycScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _vehicleNumberController = TextEditingController();

  void _submitKyc() {
    if (_formKey.currentState!.validate()) {
      final kycData = {
        'fullName': _fullNameController.text.trim(),
        'licenseNumber': _licenseNumberController.text.trim(),
        'vehicleNumber': _vehicleNumberController.text.trim(),
      };

      print('📤 Submitting KYC: $kycData');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ KYC submitted successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        title: const Text('KYC Verification'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInputCard('Full Name', _fullNameController),
              const SizedBox(height: 16),
              _buildInputCard('License Number', _licenseNumberController),
              const SizedBox(height: 16),
              _buildInputCard('Vehicle Number', _vehicleNumberController),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _submitKyc,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'SUBMIT KYC',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(String label, TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }
}