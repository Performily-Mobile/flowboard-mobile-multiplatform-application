@US08
Feature: Register a new employee
  As HR staff
  I want to register the complete profile of an employee
  So that the employee starts its life cycle in the organization

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app @api
  Scenario: Register an employee with valid data
    Given the valid personal data of an employee with a unique identity document
    When the HR staff registers the employee
    Then the employee is created with the active status
    And the event that creates its access credentials is published

  # Covered by: test/features/workspace/domain/person_name_test.dart and test/features/workspace/domain/contact_values_test.dart
  @app
  Scenario: Reject a registration with missing required fields
    Given a registration with blank required fields
    When the data is validated
    Then the operation is rejected
    And the missing fields are reported

  @api
  Scenario: Reject a duplicated identity document
    Given an identity document that belongs to an active employee
    When the HR staff tries to register a new profile with it
    Then the operation is rejected
    And the duplication is reported

  # Covered by: test/features/workspace/domain/identity_document_test.dart
  @app
  Scenario Outline: Reject an identity document with a wrong format
    Given an identity document of type <type> with number "<number>"
    When the data is validated
    Then the operation is rejected

    Examples:
      | type     | number    |
      | DNI      | 1234567   |
      | CE       | AB12345   |
      | passport | P-12345   |

  # Covered by: test/features/workspace/domain/employment_values_test.dart
  @app
  Scenario: Reject a fixed-term contract without end date
    Given a fixed-term contract without an end date
    When the data is validated
    Then the operation is rejected
