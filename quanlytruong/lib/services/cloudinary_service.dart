import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/cloudinary_config.dart';

class CloudinaryService {
  final String cloudName = CloudinaryConfig.cloudName;
  final String preset = CloudinaryConfig.uploadPreset;

  /// Upload a file to Cloudinary (unsigned preset) and return secure_url string on success.
  Future<String?> uploadFile(File file) async {
    if (cloudName.isEmpty || preset.isEmpty) {
      throw Exception('Cloudinary config not set');
    }
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', url);
    request.fields['upload_preset'] = preset;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200 && streamed.statusCode != 201) {
      throw Exception(
        'Cloudinary upload failed: ${streamed.statusCode}: $body',
      );
    }
    final data = jsonDecode(body) as Map<String, dynamic>;
    return data['secure_url'] as String?;
  }
}
