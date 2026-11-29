@US09
Feature: Area catalog
  As HR staff
  I want to create and update the areas of the organization
  So that the system reflects its structure

  # Covered by: test/features/workspace/application/areas_and_positions_use_cases_test.dart
  @app
  Scenario: Create an area
    Given an area name that does not exist
    When the HR staff registers the area
    Then the area is available to assign employees

  @api
  Scenario: Reject a duplicated area name
    Given an area name that is already registered
    When the HR staff tries to create the area
    Then the operation is rejected

  # Covered by: test/features/workspace/application/areas_and_positions_use_cases_test.dart
  @app
  Scenario: Reject deactivating an area with active employees
    Given an area with at least one active employee
    When the HR staff tries to deactivate it
    Then the operation is rejected
    And the employees are asked to be reassigned first

  # Covered by: test/features/workspace/application/areas_and_positions_use_cases_test.dart
  @app
  Scenario: Reject deactivating an area that is already inactive
    Given an inactive area
    When the HR staff tries to deactivate it
    Then the operation is rejected
