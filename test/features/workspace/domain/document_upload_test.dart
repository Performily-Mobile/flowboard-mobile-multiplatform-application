import 'package:flowboard/features/workspace/domain/valueobject/document_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/document_upload.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the documents of the employee record (US17).
void main() {
  DocumentUpload upload({String contentType = 'application/pdf', int sizeInBytes = 1024 * 1024}) {
    return DocumentUpload(
      sourceUri: '/storage/emulated/0/Download/contrato.pdf',
      fileName: 'contrato.pdf',
      contentType: contentType,
      sizeInBytes: sizeInBytes,
    );
  }

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('DocumentUpload', () {
    test('accepts a PDF of up to 5 MB', () {
      expect(upload(sizeInBytes: DocumentUpload.maxSizeInBytes).fileName, 'contrato.pdf');
    });

    test('rejects a type that is not allowed', () {
      expect(() => upload(contentType: 'application/zip'), throwsMessage('Solo se aceptan archivos PDF, JPG o PNG.'));
    });

    test('rejects an empty file or one larger than 5 MB', () {
      expect(() => upload(sizeInBytes: 0), throwsMessage('El archivo está vacío.'));
      expect(() => upload(sizeInBytes: DocumentUpload.maxSizeInBytes + 1), throwsMessage('El archivo supera los 5 MB.'));
    });
  });

  group('DocumentType', () {
    test('each type belongs to its category of the record', () {
      expect(DocumentType.employmentContract.category, DocumentCategory.contract);
      expect(DocumentType.identityDocument.category, DocumentCategory.personal);
      expect(DocumentType.educationCertificate.category, DocumentCategory.certificate);
    });
  });
}
