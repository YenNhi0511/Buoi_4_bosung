import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryConfig {
  static bool get useCloudinary => dotenv.env['USE_CLOUDINARY'] == null
      ? true
      : dotenv.env['USE_CLOUDINARY']!.toLowerCase() == 'true';
  static String get cloudName =>
      dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? 'dcpfzg46o';
  static String get uploadPreset =>
      dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '<your-unsigned-preset>';
  // If you want to use signed uploads, configure backend and remove unsigned preset usage here.
}
