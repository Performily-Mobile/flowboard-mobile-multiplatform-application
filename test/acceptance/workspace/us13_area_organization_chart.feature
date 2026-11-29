@US13
Feature: Organization chart of an area
  As a user of the system
  I want to see the organization chart of one area
  So that I understand how that unit is organized

  @api
  Scenario: Show the branch of the area
    Given an area with employees and a defined hierarchy
    When its organization chart is requested
    Then only the branch of that area is returned

  # Covered by: test/features/workspace/domain/workspace_entities_test.dart
  @app @api
  Scenario: Area without employees
    Given an area without employees
    When its organization chart is requested
    Then an empty structure is returned without an error
