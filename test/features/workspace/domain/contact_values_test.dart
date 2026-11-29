import 'package:flowboard/core/domain/email_address.dart';
import 'package:flowboard/features/workspace/domain/valueobject/address.dart';
import 'package:flowboard/features/workspace/domain/valueobject/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the contact data of an employee: phone, e-mail and address.
void main() {
  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('PhoneNumber', () {
    test('accepts a phone of 7 to 15 digits with an optional plus sign', () {
      expect(PhoneNumber('987654321').value, '987654321');
      expect(PhoneNumber('+51987654321').value, '+51987654321');
      expect(PhoneNumber('4221234').value, '4221234');
    });

    test('of removes the spaces and hyphens typed by the user', () {
      expect(PhoneNumber.of('987 654-321'), PhoneNumber('987654321'));
    });

    test('rejects a blank phone', () {
      expect(() => PhoneNumber(''), throwsMessage('Este campo es obligatorio.'));
    });

    test('rejects a phone that is too short, too long or has letters', () {
      const String message = 'Ingresa un teléfono de 7 a 15 dígitos.';
      expect(() => PhoneNumber('123456'), throwsMessage(message));
      expect(() => PhoneNumber('1234567890123456'), throwsMessage(message));
      expect(() => PhoneNumber('98765432a'), throwsMessage(message));
    });
  });

  group('EmailAddress', () {
    test('accepts a valid e-mail', () {
      expect(EmailAddress('ana.torres@flowboard.pe').value, 'ana.torres@flowboard.pe');
    });

    test('rejects a blank e-mail', () {
      expect(() => EmailAddress(' '), throwsMessage('Este campo es obligatorio.'));
    });

    test('rejects an e-mail without domain', () {
      expect(() => EmailAddress('ana.torres@'), throwsMessage('Ingresa un correo con formato válido.'));
      expect(() => EmailAddress('ana.torres.flowboard.pe'), throwsMessage('Ingresa un correo con formato válido.'));
    });
  });

  group('Address', () {
    test('an address without parts is empty', () {
      expect(const Address().isEmpty, isTrue);
      expect(const Address(street: ' ', district: '').isEmpty, isTrue);
    });

    test('formatted joins only the filled parts', () {
      const Address address = Address(street: 'Av. Arequipa 123', district: 'Miraflores', province: ' ', department: 'Lima');

      expect(address.isEmpty, isFalse);
      expect(address.formatted, 'Av. Arequipa 123, Miraflores, Lima');
    });
  });
}
