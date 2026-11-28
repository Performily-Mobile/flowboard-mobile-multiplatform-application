import 'package:flowboard/core/domain/file_reference.dart';
import 'package:flowboard/features/attendance/domain/repository/justification_evidence_storage.dart';
import 'package:flowboard/features/request/application/usecase/store_attachment_use_case.dart';

/// Anti-corruption layer that keeps the justification file with the attachment storage of the
/// Request context, so both flows accept the same files (PDF, JPG or PNG up to 5 MB).
class RequestJustificationEvidenceStorage implements JustificationEvidenceStorage {
  /// Creates the storage.
  const RequestJustificationEvidenceStorage({required this.storeAttachment});

  final StoreAttachmentUseCase storeAttachment;

  @override
  Future<String> store({
    required String sourceUri,
    required String fileName,
    required String contentType,
    required int sizeInBytes,
  }) async {
    final FileReference file = await storeAttachment.execute(
      sourceUri: sourceUri,
      fileName: fileName,
      contentType: contentType,
      sizeInBytes: sizeInBytes,
    );
    return file.storageUrl;
  }
}
