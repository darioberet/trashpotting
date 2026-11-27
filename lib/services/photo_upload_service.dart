import 'package:firebase_storage/firebase_storage.dart';

import 'image_processing_service.dart';

class PhotoUploadService {
  PhotoUploadService({
    FirebaseStorage? storage,
    ImageProcessingService? imageProcessingService,
  }) : _storage = storage ?? FirebaseStorage.instance,
       _imageProcessingService = imageProcessingService;

  final FirebaseStorage _storage;
  final ImageProcessingService? _imageProcessingService;

  /// Foto di una nuova segnalazione: finché l'admin non la approva sta in
  /// `pending_photos/`, leggibile solo dall'autore e dagli admin. Restituisce
  /// il percorso, non il link: un link con token funzionerebbe per chiunque
  /// lo legga dal documento. Quello pubblico lo crea il server all'approvazione.
  Future<String> uploadPendingReportPhoto({
    required String localPath,
    required String ownerId,
  }) async {
    final ref = await _upload(
      localPath: localPath,
      ownerId: ownerId,
      folder: 'pending_photos',
    );
    return ref.fullPath;
  }

  /// Link per mostrare una foto in attesa: Storage lo concede solo
  /// all'autore e agli admin.
  Future<String> pendingPhotoUrl(String path) =>
      _storage.ref(path).getDownloadURL();

  Future<String> uploadProfilePhoto({
    required String localPath,
    required String ownerId,
  }) async {
    return _uploadPhoto(
      localPath: localPath,
      ownerId: ownerId,
      folder: 'profile_photos',
    );
  }

  Future<String> uploadCleanupPhoto({
    required String localPath,
    required String ownerId,
    required String reportId,
  }) async {
    return _uploadPhoto(
      localPath: localPath,
      ownerId: ownerId,
      folder: 'cleanup_photos/$reportId',
    );
  }

  Future<String> _uploadPhoto({
    required String localPath,
    required String ownerId,
    required String folder,
  }) async {
    final ref = await _upload(
      localPath: localPath,
      ownerId: ownerId,
      folder: folder,
    );
    return ref.getDownloadURL();
  }

  /// Comprime in memoria e carica i byte (`putData`): niente file
  /// temporanei, così funziona uguale su Android e sul web.
  Future<Reference> _upload({
    required String localPath,
    required String ownerId,
    required String folder,
  }) async {
    final bytes =
        await (_imageProcessingService ?? const ImageProcessingService())
            .resizeAndCompress(localPath);

    final now = DateTime.now().millisecondsSinceEpoch;
    final task = await _storage
        .ref('$folder/$ownerId/$now.jpg')
        .putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return task.ref;
  }
}
