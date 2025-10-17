import 'package:flutter/material.dart';
import '../services/cloudinary_storage_service.dart';
import '../config/cloudinary_config.dart';

class CloudinaryTestPage extends StatefulWidget {
  const CloudinaryTestPage({super.key});

  @override
  State<CloudinaryTestPage> createState() => _CloudinaryTestPageState();
}

class _CloudinaryTestPageState extends State<CloudinaryTestPage> {
  String _statusMessage = 'Ready to test Cloudinary connection';
  bool _isLoading = false;

  void _testConnection() {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Testing Cloudinary configuration...';
    });

    // Check if configuration is complete
    if (CloudinaryConfig.cloudName == 'your-cloud-name') {
      setState(() {
        _isLoading = false;
        _statusMessage =
            '❌ Please update your Cloud Name in cloudinary_config.dart';
      });
      return;
    }

    // Test basic configuration
    try {
      // Initialize service to test configuration
      CloudinaryStorageService();
      setState(() {
        _isLoading = false;
        _statusMessage = '''✅ Configuration looks good!
        
Cloud Name: ${CloudinaryConfig.cloudName}
Upload Preset: ${CloudinaryConfig.unsignedUploadPreset}
API Key: ${CloudinaryConfig.apiKey}

Next steps:
1. Make sure you created the upload preset '${CloudinaryConfig.unsignedUploadPreset}' in your Cloudinary console
2. Set it to 'Unsigned' mode
3. Try uploading an image in the app!''';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = '❌ Configuration error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloudinary Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Cloudinary Connection Test',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Configuration:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Cloud Name: ${CloudinaryConfig.cloudName}'),
                    Text('API Key: ${CloudinaryConfig.apiKey}'),
                    Text(
                      'Upload Preset: ${CloudinaryConfig.unsignedUploadPreset}',
                    ),
                    const Text('API Secret: [Hidden for security]'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _testConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child:
                  _isLoading
                      ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('Testing...'),
                        ],
                      )
                      : const Text(
                        'Test Configuration',
                        style: TextStyle(fontSize: 16),
                      ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            _statusMessage,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
