@US10
Feature: Assign area and position
  As HR staff
  I want to assign or update the area and position of an employee
  So that the profile reflects the responsibilities of the employee

  @api
  Scenario: Assign a new area and position
    Given an existing employee and a valid combination of area and position
    When the HR staff makes the new assignment
    Then the job profile is updated

  @api
  Scenario: Reject an area or position that does not exist
    Given an area or position identifier that is not registered
    When the HR staff tries the assignment
    Then the operation is rejected

  @api
  Scenario: Keep the history of the change
    Given an employee who already had a position
    When a new position is assigned
    Then the change is registered with its date

  # Covered by: test/features/workspace/application/areas_and_positions_use_cases_test.dart
  @app
  Scenario: Offer only the active positions of the area
    Given an area with active and inactive positions
    When the HR staff chooses a position for the employee
    Then only the active positions are offered, sorted by title
