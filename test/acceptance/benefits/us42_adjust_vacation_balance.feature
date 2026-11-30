@US42
Feature: Manual adjustment of the vacation balance
  As HR staff
  I want to adjust the vacation balance of an employee recording the reason
  So that I can correct cases the automatic calculation does not cover

  # Covered by: test/features/benefits/application/adjust_vacation_balance_use_case_test.dart
  @app @api
  Scenario: Adjust the balance
    Given an employee with a registered vacation balance and a reason for the adjustment
    When the HR staff registers the adjustment
    Then the balance changes
    And the movement is kept in the history with its author and its reason

  # Covered by: test/features/benefits/application/adjust_vacation_balance_use_case_test.dart
  @app
  Scenario: Reject an adjustment without a reason
    Given an adjustment without a reason
    When the HR staff tries to register it
    Then the operation is rejected
    And the reason is asked for

  # Covered by: test/features/benefits/application/adjust_vacation_balance_use_case_test.dart
  @app
  Scenario: Reject a reason longer than 250 characters
    Given an adjustment whose reason is longer than 250 characters
    When the HR staff tries to register it
    Then the operation is rejected

  # Covered by: test/features/benefits/application/adjust_vacation_balance_use_case_test.dart
  @app
  Scenario: Reject an invalid number of days
    Given a number of days that is zero or negative, has more than 2 decimals or more than 4 integer digits
    When the HR staff tries to register the adjustment
    Then the operation is rejected
    And the days field is flagged

  # Covered by: test/features/benefits/application/adjust_vacation_balance_use_case_test.dart
  @app @api
  Scenario: Reject a deduction larger than the available days
    Given an employee with a number of available days
    When the HR staff tries to deduct more days than the available ones
    Then the operation is rejected
    And the balance never becomes negative
