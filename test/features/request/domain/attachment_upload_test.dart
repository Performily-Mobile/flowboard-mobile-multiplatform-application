import 'package:flowboard/features/request/domain/valueobject/attachment_upload.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the file chosen to support a request.
void main() {
  AttachmentUpload upload({
    String sourceUri = '/storage/emulated/0/Download/certificado.pdf',
    String fileName = 'certificado.pdf',
    String contentType = 'application/pdf',
    int sizeInBytes = 1024 * 1024,
  }) {
    return AttachmentUpload(
      sourceUri: sourceUri,
      fileName: fileName,
      contentType: contentType,
      sizeInBytes: sizeInBytes,
    );
  }

  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('AttachmentUpload', () {
    test('accepts a PDF, a JPG and a PNG file', () {
      expect(upload().fileName, 'certificado.pdf');
      expect(upload(fileName: 'foto.jpg', contentType: 'image/jpeg').contentType, 'image/jpeg');
      expect(upload(fileName: 'foto.png', contentType: 'image/png').contentType, 'image/png');
    });

    test('accepts a file of exactly 5 MB', () {
      expect(upload(sizeInBytes: AttachmentUpload.maxSizeInBytes).sizeInBytes, AttachmentUpload.maxSizeInBytes);
    });

    test('rejects a file without source', () {
      expect(() => upload(sourceUri: ' '), throwsMessage('Selecciona un archivo.'));
    });

    test('rejects a file without name', () {
      expect(() => upload(fileName: ''), throwsMessage('El archivo debe tener nombre.'));
    });

    test('rejects a type that is not allowed', () {
      expect(
        () => upload(
          fileName: 'informe.docx',
          contentType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        ),
        throwsMessage('Solo se aceptan archivos PDF, JPG o PNG.'),
      );
    });

    test('rejects an empty file', () {
      expect(() => upload(sizeInBytes: 0), throwsMessage('El archivo está vacío.'));
    });

    test('rejects a file larger than 5 MB', () {
      expect(
        () => upload(sizeInBytes: AttachmentUpload.maxSizeInBytes + 1),
        throwsMessage('El archivo supera los 5 MB.'),
      );
    });
  });
}
