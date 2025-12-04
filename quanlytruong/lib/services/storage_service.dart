import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../config/cloudinary_config.dart';
import 'cloudinary_service.dart';

class StorageService {
  final CloudinaryService _cloudinary = CloudinaryService();

  /// Upload avatar. Chooses Cloudinary (if configured) else local storage.
  Future<String> uploadAvatar(File image, String userId) async {
    if (CloudinaryConfig.useCloudinary) {
      final url = await _cloudinary.uploadFile(image);
      if (url == null) throw Exception('Cloudinary upload returned null');
      return url;
    }

    // Save to local storage
    final appDir = await getApplicationDocumentsDirectory();
    final avatarsDir = Directory('${appDir.path}/avatars');
    if (!await avatarsDir.exists()) {
      await avatarsDir.create(recursive: true);
    }

    final ext = path.extension(image.path).isEmpty
        ? '.jpg'
        : path.extension(image.path);
    final newPath = '${avatarsDir.path}/$userId$ext';
    final savedFile = await image.copy(newPath);
    return savedFile.path;
  }

  /// Get avatar file path for user
  Future<String?> getAvatarPath(String userId) async {
    final appDir = await getApplicationDocumentsDirectory();
    final avatarsDir = Directory('${appDir.path}/avatars');

    // Check for common extensions
    for (final ext in ['.jpg', '.jpeg', '.png']) {
      final file = File('${avatarsDir.path}/$userId$ext');
      if (await file.exists()) {
        return file.path;
      }
    }
    return null;
  }

  /// Delete avatar for user
  Future<void> deleteAvatar(String userId) async {
    final avatarPath = await getAvatarPath(userId);
    if (avatarPath != null) {
      final file = File(avatarPath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
