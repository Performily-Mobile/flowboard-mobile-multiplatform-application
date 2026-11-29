@US17
Feature: Upload documents to the employee record
  As HR staff
  I want to attach documents to the record of an employee
  So that the digital record is complete

  # Covered by: test/features/workspace/application/employee_search_and_record_use_cases_test.dart
  @app
  Scenario: Upload a valid document
    Given a valid file with a document type of the catalog
    When the HR staff attaches it to the employee
    Then the document is registered and available

  @api
  Scenario: Reject a document type outside the catalog
    Given a document type that is not in the catalog
    When the HR staff tries the upload
    Then the operation is rejected

  # Covered by: test/features/workspace/domain/document_upload_test.dart
  @app
  Scenario: Reject a file larger than the limit
    Given a file larger than 5 MB
    When the HR staff tries the upload
    Then the operation is rejected
    And the current limit is reported

  # Covered by: test/features/workspace/application/employee_search_and_record_use_cases_test.dart
  @app
  Scenario: Do not register a document whose file was not stored
    Given the file of the document cannot be stored
    When the HR staff tries the upload
    Then the operation fails
    And no document is added to the record
