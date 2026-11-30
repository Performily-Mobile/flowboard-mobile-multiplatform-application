@US41
Feature: Vacation balance
  As HR staff
  I want to keep the vacation balance of each employee up to date
  So that manual calculations and discrepancies disappear

  # Covered by: test/features/benefits/application/employee_benefits_use_cases_test.dart
  @app @api
  Scenario: Check the balance
    Given an active employee with a registered seniority
    When their vacation balance is requested
    Then their accrued days, used days and available days are returned

  @api
  Scenario: Discount when a request is approved
    Given a vacation request that changes to approved
    When the change is processed
    Then the days of the request are added to the used days of the employee

  @api
  Scenario: Reversal when a request is cancelled
    Given an approved vacation request that is cancelled afterwards
    When the cancellation is processed
    Then the days are removed from the used days

  # Covered by: test/features/benefits/infrastructure/vacation_balance_repository_test.dart
  @app
  Scenario: Save the balance to check it without connection
    Given the employee opens their vacation balance with connection
    When the balance is received
    Then a copy is saved on the phone with the time it was synced in Lima

  # Covered by: test/features/benefits/infrastructure/vacation_balance_repository_test.dart
  @app
  Scenario: Show the saved balance without connection
    Given a saved copy of the vacation balance of the employee
    When the employee opens their balance and the server cannot be reached
    Then the saved copy is shown
    And the time it was synced is reported

  # Covered by: test/features/benefits/infrastructure/vacation_balance_repository_test.dart
  @app
  Scenario: Report a server error instead of showing old data
    Given a saved copy of the vacation balance of the employee
    When the employee opens their balance and the server answers with an error
    Then the error is reported
    And the saved copy is neither shown nor replaced
