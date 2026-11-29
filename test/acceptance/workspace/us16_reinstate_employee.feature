@US16
Feature: Reinstate an employee
  As HR staff
  I want to reinstate a terminated employee
  So that the return of the employee is managed

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app @api
  Scenario: Reinstate a terminated employee
    Given a terminated employee
    When the HR staff registers the reinstatement with a new area and position
    Then the status changes to active
    And the date of return is registered

  @api
  Scenario Outline: Reject reinstating an employee who is not terminated
    Given an employee in status <status>
    When the HR staff tries the reinstatement
    Then the operation is rejected

    Examples:
      | status    |
      | active    |
      | suspended |
