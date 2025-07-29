import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import "../../../utils/color_extensions.dart";
import '../widgets/driver_drawer.dart';

class DocumentManagementScreen extends StatefulWidget {
  const DocumentManagementScreen({super.key});

  @override
  State<DocumentManagementScreen> createState() => _DocumentManagementScreenState();
}

class _DocumentManagementScreenState extends State<DocumentManagementScreen> {
  // Mock document data
  final List<Map<String, dynamic>> _documents = [
    {
      'id': 'license',
      'title': 'Driving License',
      'status': 'verified',
      'expiryDate': '2026-12-15',
      'uploadDate': '2024-01-15',
      'required': true,
      'icon': Icons.credit_card,
    },
    {
      'id': 'insurance',
      'title': 'Vehicle Insurance',
      'status': 'verified',
      'expiryDate': '2025-08-20',
      'uploadDate': '2024-02-20',
      'required': true,
      'icon': Icons.security,
    },
    {
      'id': 'registration',
      'title': 'Vehicle Registration',
      'status': 'verified',
      'expiryDate': '2025-11-10',
      'uploadDate': '2024-01-10',
      'required': true,
      'icon': Icons.description,
    },
    {
      'id': 'permit',
      'title': 'Taxi Permit',
      'status': 'pending',
      'expiryDate': '2025-09-30',
      'uploadDate': null,
      'required': true,
      'icon': Icons.local_taxi,
    },
    {
      'id': 'medical',
      'title': 'Medical Certificate',
      'status': 'expired',
      'expiryDate': '2024-06-15',
      'uploadDate': '2023-06-15',
      'required': false,
      'icon': Icons.local_hospital,
    },
    {
      'id': 'background',
      'title': 'Background Check',
      'status': 'verified',
      'expiryDate': '2025-01-15',
      'uploadDate': '2024-01-15',
      'required': true,
      'icon': Icons.verified_user,
    },
  ];

  void _handleLogout(BuildContext context) {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: const CustomAppBar(
        title: 'Document Management',
      ),
      drawer: DriverDrawer(onLogout: () => _handleLogout(context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Status Overview
            _buildStatusOverview(),
            
            const SizedBox(height: 20),
            
            // Document List
            _buildDocumentList(),
            
            const SizedBox(height: 20),
            
            // Upload New Document Button
            _buildUploadButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusOverview() {
    final verified = _documents.where((doc) => doc['status'] == 'verified').length;
    final pending = _documents.where((doc) => doc['status'] == 'pending').length;
    final expired = _documents.where((doc) => doc['status'] == 'expired').length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withAlphaValue(0.1),
            Colors.grey.withAlphaValue(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlphaValue(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Document Status Overview',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatusCard(
                  'Verified',
                  '$verified',
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusCard(
                  'Pending',
                  '$pending',
                  Colors.orange,
                  Icons.pending,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusCard(
                  'Expired',
                  '$expired',
                  Colors.red,
                  Icons.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String title, String count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlphaValue(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlphaValue(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentList() {
    return Column(
      children: _documents.map((document) => _buildDocumentCard(document)).toList(),
    );
  }

  Widget _buildDocumentCard(Map<String, dynamic> document) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (document['status']) {
      case 'verified':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'Verified';
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        statusText = 'Pending Review';
        break;
      case 'expired':
        statusColor = Colors.red;
        statusIcon = Icons.error;
        statusText = 'Expired';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
        statusText = 'Unknown';
    }

    final isExpiringSoon = document['expiryDate'] != null &&
        DateTime.parse(document['expiryDate']).difference(DateTime.now()).inDays <= 30;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpiringSoon && document['status'] == 'verified' 
            ? Colors.orange.withAlphaValue(0.5)
            : Colors.white12,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withAlphaValue(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  document['icon'] as IconData,
                  color: Colors.white70,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          document['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (document['required']) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withAlphaValue(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Required',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(statusIcon, color: statusColor, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 14,
                            color: statusColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showDocumentDetails(document),
                icon: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white70,
                  size: 16,
                ),
              ),
            ],
          ),
          if (document['expiryDate'] != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isExpiringSoon 
                  ? Colors.orange.withAlphaValue(0.1)
                  : Colors.white.withAlphaValue(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule,
                    color: isExpiringSoon ? Colors.orange : Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Expires: ${_formatDate(document['expiryDate'])}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isExpiringSoon ? Colors.orange : Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isExpiringSoon) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlphaValue(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Renew Soon',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.cloud_upload,
            color: Colors.white70,
            size: 48,
          ),
          const SizedBox(height: 12),
          const Text(
            'Upload New Document',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Take a photo or select from gallery',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _uploadDocument,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withAlphaValue(0.1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
                side: BorderSide(color: Colors.white.withAlphaValue(0.3)),
              ),
            ),
            child: const Text('Upload Document'),
          ),
        ],
      ),
    );
  }

  void _showDocumentDetails(Map<String, dynamic> document) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black87, Colors.grey.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                document['icon'] as IconData,
                color: Colors.white70,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                document['title'],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              if (document['uploadDate'] != null) ...[
                _buildDetailRow('Uploaded', _formatDate(document['uploadDate'])),
                const SizedBox(height: 8),
              ],
              if (document['expiryDate'] != null) ...[
                _buildDetailRow('Expires', _formatDate(document['expiryDate'])),
                const SizedBox(height: 8),
              ],
              _buildDetailRow('Status', document['status']),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Close',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _uploadDocument();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withAlphaValue(0.1),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Update'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _uploadDocument() {
    // Show upload options
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Upload Document',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            _buildUploadOption(
              Icons.camera_alt,
              'Take Photo',
              'Use camera to capture document',
              () => Navigator.pop(context),
            ),
            const SizedBox(height: 12),
            _buildUploadOption(
              Icons.photo_library,
              'Choose from Gallery',
              'Select from your photo library',
              () => Navigator.pop(context),
            ),
            const SizedBox(height: 12),
            _buildUploadOption(
              Icons.folder,
              'Browse Files',
              'Choose from file manager',
              () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadOption(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withAlphaValue(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white70,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    return '${date.day}/${date.month}/${date.year}';
  }
}
