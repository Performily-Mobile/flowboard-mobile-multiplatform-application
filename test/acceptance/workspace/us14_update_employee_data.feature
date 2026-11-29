@US14
Feature: Update the employee data
  As HR staff
  I want to update the personal and contact data of an employee
  So that the record stays up to date

  @api
  Scenario: Update the data of an employee
    Given an existing employee with valid data
    When the HR staff saves the new data
    Then the data is updated
    And the date of the change is registered

  # Covered by: test/features/workspace/domain/employment_values_test.dart and test/features/workspace/domain/contact_values_test.dart
  @app
  Scenario Outline: Reject data with a wrong format
    Given <invalid data>
    When the data is validated
    Then the operation is rejected
    And the validation error is reported

    Examples:
      | invalid data                     |
      | a birth date later than today    |
      | an e-mail without domain         |
      | a phone with less than 7 digits  |

  @api
  Scenario: Reject an employee that does not exist
    Given an employee identifier that is not registered
    When the HR staff tries to update the data
    Then the operation is rejected
