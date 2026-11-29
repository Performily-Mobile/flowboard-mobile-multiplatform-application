@US31
Feature: Cancel own request
  As an employee
  I want to cancel a request that is not resolved yet
  So that I can correct a request sent by mistake

  # Covered by: test/features/request/application/requester_use_cases_test.dart
  @app
  Scenario: Cancel a request in progress
    Given the employee has an own request in progress
    When the employee cancels it
    Then the request status changes to cancelled
    And the change is registered in its history

  # Covered by: test/features/request/application/requester_use_cases_test.dart
  @app
  Scenario Outline: Reject the cancellation of a resolved request
    Given an own request in status <status>
    When the employee tries to cancel it
    Then the operation is rejected

    Examples:
      | status    |
      | approved  |
      | rejected  |
      | cancelled |
