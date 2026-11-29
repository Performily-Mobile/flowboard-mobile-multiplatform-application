import 'package:flowboard/features/workspace/domain/valueobject/person_name.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the first and last name of an employee.
void main() {
  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('PersonName', () {
    test('accepts names with accents, spaces, apostrophes and hyphens', () {
      expect(PersonName('José María', 'Pérez-Gómez').fullName, 'José María Pérez-Gómez');
      expect(PersonName('Liam', "O'Brien").lastName, "O'Brien");
      expect(PersonName('Ñusta', 'Quispe').firstName, 'Ñusta');
    });

    test('rejects a blank first or last name', () {
      expect(() => PersonName('  ', 'Torres'), throwsMessage('Los nombres son obligatorios.'));
      expect(() => PersonName('Ana', ''), throwsMessage('Los apellidos son obligatorios.'));
    });

    test('rejects names longer than the limit', () {
      expect(() => PersonName('a' * 51, 'Torres'), throwsMessage('Los nombres admiten hasta 50 caracteres.'));
      expect(() => PersonName('Ana', 'a' * 81), throwsMessage('Los apellidos admiten hasta 80 caracteres.'));
    });

    test('rejects numbers and symbols', () {
      expect(
        () => PersonName('Ana2', 'Torres'),
        throwsMessage('Los nombres solo admiten letras, espacios, apóstrofos y guiones.'),
      );
      expect(
        () => PersonName('Ana', 'Torres@'),
        throwsMessage('Los apellidos solo admiten letras, espacios, apóstrofos y guiones.'),
      );
    });

    test('builds the sortable name and the initials', () {
      final PersonName name = PersonName('ana', 'torres');

      expect(name.sortableName, 'torres, ana');
      expect(name.initials, 'AT');
      expect(PersonName('Élmer', 'Ñahui').initials, 'ÉÑ');
    });
  });
}
