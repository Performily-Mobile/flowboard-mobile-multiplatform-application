import 'package:flowboard/features/workspace/domain/valueobject/identity_document.dart';
import 'package:flowboard/features/workspace/domain/valueobject/identity_document_type.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the identity document of an employee, validated by its type.
void main() {
  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('IdentityDocument', () {
    test('accepts a DNI of exactly 8 digits', () {
      expect(IdentityDocument(IdentityDocumentType.dni, '12345678').number, '12345678');
    });

    test('rejects a DNI with another length or with letters', () {
      const String message = 'El DNI debe tener exactamente 8 dígitos.';
      expect(() => IdentityDocument(IdentityDocumentType.dni, '1234567'), throwsMessage(message));
      expect(() => IdentityDocument(IdentityDocumentType.dni, '123456789'), throwsMessage(message));
      expect(() => IdentityDocument(IdentityDocumentType.dni, '1234567A'), throwsMessage(message));
    });

    test('accepts a foreign resident card of 9 to 12 alphanumeric characters', () {
      expect(IdentityDocument(IdentityDocumentType.ce, 'AB1234567').number, 'AB1234567');
      expect(IdentityDocument(IdentityDocumentType.ce, 'AB1234567890').number, 'AB1234567890');
    });

    test('rejects a foreign resident card that is too short', () {
      expect(
        () => IdentityDocument(IdentityDocumentType.ce, 'AB12345'),
        throwsMessage('El carné de extranjería debe tener de 9 a 12 caracteres alfanuméricos.'),
      );
    });

    test('accepts a passport of 6 to 12 alphanumeric characters', () {
      expect(IdentityDocument(IdentityDocumentType.passport, 'P12345').number, 'P12345');
    });

    test('rejects a passport with symbols or too short', () {
      const String message = 'El pasaporte debe tener de 6 a 12 caracteres alfanuméricos.';
      expect(() => IdentityDocument(IdentityDocumentType.passport, 'P123'), throwsMessage(message));
      expect(() => IdentityDocument(IdentityDocumentType.passport, 'P-12345'), throwsMessage(message));
    });
  });
}
