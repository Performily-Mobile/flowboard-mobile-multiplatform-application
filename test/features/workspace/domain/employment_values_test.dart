import 'package:flowboard/features/workspace/domain/valueobject/birth_date.dart';
import 'package:flowboard/features/workspace/domain/valueobject/contract_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_period.dart';
import 'package:flowboard/features/workspace/domain/valueobject/termination_details.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests of the dates of the employment: birth date, contract period and termination.
void main() {
  Matcher throwsMessage(String message) =>
      throwsA(isA<ArgumentError>().having((ArgumentError e) => e.message, 'message', message));

  group('BirthDate', () {
    test('accepts a past date and ignores the time of the day', () {
      expect(BirthDate(DateTime(1995, 5, 20, 14, 30)).value, DateTime(1995, 5, 20));
    });

    test('accepts today', () {
      expect(() => BirthDate(DateTime.now()), returnsNormally);
    });

    test('rejects a date in the future', () {
      expect(
        () => BirthDate(DateTime.now().add(const Duration(days: 1))),
        throwsMessage('La fecha de nacimiento no puede ser posterior a hoy.'),
      );
    });

    test('ageOn counts the whole years before and after the birthday', () {
      final BirthDate birthDate = BirthDate(DateTime(1995, 5, 20));

      expect(birthDate.ageOn(DateTime(2026, 5, 19)), 30);
      expect(birthDate.ageOn(DateTime(2026, 5, 20)), 31);
    });
  });

  group('EmploymentPeriod', () {
    test('an indefinite contract has no end date', () {
      final EmploymentPeriod period = EmploymentPeriod.of(ContractType.indefinite, DateTime(2024, 3, 1), null);

      expect(period.isOpenEnded, isTrue);
    });

    test('a fixed-term contract keeps its end date', () {
      final EmploymentPeriod period =
          EmploymentPeriod.of(ContractType.fixedTerm, DateTime(2026, 1, 1), DateTime(2026, 12, 31));

      expect(period.isOpenEnded, isFalse);
      expect(period.contractEndDate, DateTime(2026, 12, 31));
    });

    test('rejects a fixed-term contract without end date', () {
      expect(
        () => EmploymentPeriod.of(ContractType.fixedTerm, DateTime(2026, 1, 1), null),
        throwsMessage('Un contrato a plazo fijo requiere fecha de fin.'),
      );
    });

    test('rejects an end date before the hire date', () {
      expect(
        () => EmploymentPeriod(hireDate: DateTime(2026, 3, 1), contractEndDate: DateTime(2026, 2, 1)),
        throwsMessage('La fecha de fin de contrato no puede ser anterior a la fecha de ingreso.'),
      );
    });
  });

  group('TerminationDetails', () {
    test('keeps the reason and the date of the termination', () {
      final TerminationDetails details =
          TerminationDetails(reason: 'Renuncia voluntaria', terminationDate: DateTime(2026, 10, 31));

      expect(details.reason, 'Renuncia voluntaria');
      expect(details.terminationDate, DateTime(2026, 10, 31));
    });

    test('rejects a blank reason', () {
      expect(
        () => TerminationDetails(reason: '  ', terminationDate: DateTime(2026, 10, 31)),
        throwsMessage('El motivo de cese es obligatorio.'),
      );
    });

    test('rejects a reason longer than 500 characters', () {
      expect(
        () => TerminationDetails(reason: 'a' * 501, terminationDate: DateTime(2026, 10, 31)),
        throwsMessage('El motivo admite hasta 500 caracteres.'),
      );
    });
  });
}
