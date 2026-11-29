@US19
Feature: Own job profile
  As an employee
  I want to see my personal, job and hierarchy data
  So that I can verify that my data is correct

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app
  Scenario: Read the own profile
    Given a signed-in employee
    When the employee asks for the profile
    Then the personal data, area, position and direct manager are returned

  # Covered by: test/features/workspace/domain/workspace_entities_test.dart
  @app
  Scenario: Profile of an employee without direct manager
    Given an employee without a reporting line
    When the employee asks for the profile
    Then the profile is returned
    And the direct manager is shown as not assigned

  # Covered by: test/features/workspace/application/employee_lifecycle_use_cases_test.dart
  @app
  Scenario: Reject reading the profile without a session
    Given nobody is signed in
    When the profile is requested
    Then the operation fails
