@US40
Feature: Check own benefits
  As an employee
  I want to see in one place the benefits I am entitled to
  So that I know what I have without asking

  # Covered by: test/features/benefits/application/employee_benefits_use_cases_test.dart
  @app @api
  Scenario: Employee with benefits
    Given an employee with assigned benefits
    When the employee opens their benefits
    Then their current benefits and the delivered ones are returned with their period
    And only the benefits of the signed-in employee are requested

  @api
  Scenario: Employee without benefits
    Given an employee without registered benefits
    When the employee opens their benefits
    Then an empty set is returned
