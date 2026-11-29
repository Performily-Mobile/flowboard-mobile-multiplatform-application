@US15
Feature: Terminate an employee
  As HR staff
  I want to register the termination of an employee with its reason
  So that the status shows the real situation of the employee

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app @api
  Scenario: Terminate an employee without direct reports
    Given an active employee without direct reports
    When the HR staff registers the termination with its reason and date
    Then the status changes to terminated
    And the event that disables its access account is published

  @api
  Scenario: Reject terminating a manager with direct reports
    Given an employee who is the direct manager of others
    When the HR staff tries to register the termination
    Then the operation is rejected
    And the direct reports are asked to be reassigned

  @api
  Scenario: Reject terminating an employee twice
    Given a terminated employee
    When the HR staff tries to register the termination again
    Then the operation is rejected

  # Covered by: test/features/workspace/domain/employment_values_test.dart
  @app
  Scenario: Reject a termination without reason
    Given an active employee
    When the HR staff registers the termination with a blank reason
    Then the operation is rejected
