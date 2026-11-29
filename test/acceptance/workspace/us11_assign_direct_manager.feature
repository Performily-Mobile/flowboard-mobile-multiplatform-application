@US11
Feature: Assign the direct manager
  As HR staff
  I want to assign a direct manager to each employee
  So that the reporting lines and the approval routing are defined

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app
  Scenario: Assign a direct manager
    Given two different active employees
    When the HR staff sets the reporting line
    Then the profile of the employee refers to its direct manager

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app
  Scenario: Reject an employee as its own manager
    Given an active employee
    When the HR staff tries to assign the employee as its own manager
    Then the operation is rejected

  @api
  Scenario: Reject a cycle in the hierarchy
    Given an employee who is already the direct or indirect manager of the chosen person
    When the HR staff tries to set the inverse relation
    Then the operation is rejected
    And it is reported that it would create a cycle

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app
  Scenario: Remove the direct manager
    Given an employee with a direct manager
    When the HR staff removes the reporting line
    Then the employee has no direct manager
