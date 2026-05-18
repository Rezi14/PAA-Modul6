import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageUploadService {
  static final ImagePicker _picker = ImagePicker();

  // Open the gallery, pick an image, and upload to Catbox.moe anonymously
  static Future<String?> pickAndUploadImage({
    required Function(bool isLoading) onLoadingStateChanged,
    required Function(String error) onError,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Compress to 80% for faster uploads
      );

      if (image == null) return null;

      onLoadingStateChanged(true);

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://catbox.moe/user/api.php'),
      );

      request.fields['reqtype'] = 'fileupload';
      request.files.add(await http.MultipartFile.fromPath(
        'fileToUpload',
        image.path,
      ));

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final trimmedUrl = responseBody.trim();
        onLoadingStateChanged(false);
        if (trimmedUrl.startsWith('http')) {
          return trimmedUrl;
        } else {
          onError('Respon server tidak valid: $trimmedUrl');
          return null;
        }
      } else {
        onLoadingStateChanged(false);
        onError('Gagal mengunggah foto (Status: ${response.statusCode})');
        return null;
      }
    } catch (e) {
      onLoadingStateChanged(false);
      onError('Terjadi kesalahan saat memilih/mengunggah foto: $e');
      return null;
    }
  }
}
