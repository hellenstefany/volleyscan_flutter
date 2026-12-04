import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Resultado de seleccionar y validar una foto de perfil (máx. 2 MB, JPG/PNG/WEBP).
class PickedProfilePhoto {
  final Uint8List bytes;
  final String filename;

  const PickedProfilePhoto({required this.bytes, required this.filename});
}

class ProfilePhotoValidationException implements Exception {
  final String message;
  const ProfilePhotoValidationException(this.message);
}

class ProfilePhotoPicker {
  static const _maxPhotoBytes = 2 * 1024 * 1024;
  static const _allowedExts = {'jpg', 'jpeg', 'png', 'webp'};
  static const _allowedMimes = {'image/jpeg', 'image/png', 'image/webp'};

  final ImagePicker _picker = ImagePicker();

  Future<PickedProfilePhoto?> pickFromGallery() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : '';
    final mime = (file.mimeType ?? '').toLowerCase();
    final validType = _allowedExts.contains(ext) ||
        (mime.isNotEmpty && _allowedMimes.contains(mime));
    if (!validType) {
      throw const ProfilePhotoValidationException(
        'Formato no permitido. Usa JPG, PNG o WEBP.',
      );
    }

    final bytes = await file.readAsBytes();
    if (bytes.length > _maxPhotoBytes) {
      throw const ProfilePhotoValidationException(
        'La imagen no puede superar 2 MB.',
      );
    }

    return PickedProfilePhoto(
      bytes: bytes,
      filename: file.name.isNotEmpty ? file.name : 'foto.jpg',
    );
  }
}
