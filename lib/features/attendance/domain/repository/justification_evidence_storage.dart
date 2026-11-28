/// Port that keeps the file attached to a justification (medical certificate, permission).
abstract class JustificationEvidenceStorage {
  /// Stores the file at [sourceUri] and returns the address saved with the justification.
  ///
  /// Throws [ArgumentError] with a message for the person when the file is not a PDF, JPG or PNG,
  /// is empty or weighs more than 5 MB.
  Future<String> store({
    required String sourceUri,
    required String fileName,
    required String contentType,
    required int sizeInBytes,
  });
}
