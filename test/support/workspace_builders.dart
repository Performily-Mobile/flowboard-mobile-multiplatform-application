import 'package:flowboard/core/domain/email_address.dart';
import 'package:flowboard/core/domain/employee_id.dart';
import 'package:flowboard/features/workspace/domain/entity/area.dart';
import 'package:flowboard/features/workspace/domain/entity/employee.dart';
import 'package:flowboard/features/workspace/domain/valueobject/address.dart';
import 'package:flowboard/features/workspace/domain/valueobject/birth_date.dart';
import 'package:flowboard/features/workspace/domain/valueobject/contract_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_period.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_status.dart';
import 'package:flowboard/features/workspace/domain/valueobject/identity_document.dart';
import 'package:flowboard/features/workspace/domain/valueobject/identity_document_type.dart';
import 'package:flowboard/features/workspace/domain/valueobject/person_name.dart';
import 'package:flowboard/features/workspace/domain/valueobject/phone_number.dart';
import 'package:flowboard/features/workspace/domain/valueobject/termination_details.dart';

/// Employee with default data, used as input of the tests.
Employee buildEmployee({
  int id = 10,
  String firstName = 'Ana',
  String lastName = 'Torres',
  EmploymentStatus status = EmploymentStatus.active,
  int? directManagerId = 20,
  String areaName = 'Finanzas',
  String positionTitle = 'Analista',
}) {
  return Employee(
    id: EmployeeId(id),
    name: PersonName(firstName, lastName),
    identityDocument: IdentityDocument(IdentityDocumentType.dni, '12345678'),
    birthDate: BirthDate(DateTime(1995, 5, 20)),
    email: EmailAddress('colaborador@flowboard.pe'),
    phoneNumber: PhoneNumber('987654321'),
    address: const Address(district: 'Miraflores', department: 'Lima'),
    contractType: ContractType.indefinite,
    employmentPeriod: EmploymentPeriod(hireDate: DateTime(2024, 3, 1)),
    status: status,
    termination: status == EmploymentStatus.terminated
        ? TerminationDetails(reason: 'Renuncia voluntaria', terminationDate: DateTime(2026, 10, 31))
        : null,
    areaId: 1,
    areaName: areaName,
    positionId: 4,
    positionTitle: positionTitle,
    directManagerId: directManagerId == null ? null : EmployeeId(directManagerId),
    updatedAt: null,
  );
}

/// Area with default data, used as input of the tests.
Area buildArea({int id = 1, String name = 'Finanzas', bool active = true, int activeEmployees = 0}) {
  return Area(id: id, name: name, description: null, active: active, activeEmployees: activeEmployees);
}
