@US12
Feature: Organization chart
  As a user of the system
  I want to see the complete organization chart
  So that I understand the hierarchy of the organization

  @api
  Scenario: Build the hierarchy tree
    Given active employees with their reporting lines
    When the general organization chart is requested
    Then a hierarchy that starts from the employees without a direct manager is returned

  @api
  Scenario: Show the employees whose manager was terminated
    Given an active employee whose direct manager was terminated
    When the organization chart is built
    Then the employee appears under the pending reassignment group

  @api
  Scenario: Organization without hierarchy
    Given no employee has a direct manager
    When the organization chart is requested
    Then a flat structure with every employee in the first level is returned

  # Covered by: test/features/workspace/domain/workspace_entities_test.dart
  @app
  Scenario: Keep the direct reports of each node
    Given a manager with direct reports
    When the organization chart is shown
    Then the node of the manager contains its direct reports
