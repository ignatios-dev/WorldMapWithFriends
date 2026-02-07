import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/firebase_collections.dart';
import '../../core/exceptions/app_exceptions.dart';

class StorageService {
  final FirebaseStorage _storage;
  final ImagePicker _imagePicker;
  final Uuid _uuid;

  StorageService({
    FirebaseStorage? storage,
    ImagePicker? imagePicker,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _imagePicker = imagePicker ?? ImagePicker(),
        _uuid = const Uuid();

  Future<XFile?> pickImage({
    ImageSource source = ImageSource.gallery,
    int maxWidth = 1920,
    int maxHeight = 1920,
    int quality = 85,
  }) async {
    return await _imagePicker.pickImage(
      source: source,
      maxWidth: maxWidth.toDouble(),
      maxHeight: maxHeight.toDouble(),
      imageQuality: quality,
    );
  }

  Future<List<XFile>> pickMultipleImages({
    int maxWidth = 1920,
    int maxHeight = 1920,
    int quality = 85,
    int? limit,
  }) async {
    final images = await _imagePicker.pickMultiImage(
      maxWidth: maxWidth.toDouble(),
      maxHeight: maxHeight.toDouble(),
      imageQuality: quality,
      limit: limit,
    );
    return images;
  }

  Future<String> uploadMarkerPhoto({
    required String lobbyId,
    required String markerId,
    required XFile file,
  }) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child(
            '${FirebaseCollections.markerPhotos}/$lobbyId/$markerId/$fileName',
          );

      final bytes = await file.readAsBytes();
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException.fromFirebase(e);
    }
  }

  Future<String> uploadUserAvatar({
    required String userId,
    required XFile file,
  }) async {
    try {
      final ref = _storage.ref().child(
            '${FirebaseCollections.userAvatars}/$userId/avatar.jpg',
          );

      final bytes = await file.readAsBytes();
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException.fromFirebase(e);
    }
  }

  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw StorageException.fromFirebase(e);
    }
  }

  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String contentType = 'application/octet-stream',
  }) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException.fromFirebase(e);
    }
  }
}
