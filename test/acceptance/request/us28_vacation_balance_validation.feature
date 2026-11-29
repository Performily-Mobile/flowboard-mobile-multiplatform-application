@US28
Feature: Vacation balance validation
  As HR staff
  I want the requests that discount a balance to check it before they are registered
  So that no employee gets days they do not have

  @api
  Scenario: Accept a request covered by the balance
    Given an employee whose vacation balance is equal to or greater than the requested days
    When the employee sends the request
    Then the request is registered

  @api
  Scenario: Reject a request larger than the balance
    Given an employee whose vacation balance is lower than the requested days
    When the employee tries to send the request
    Then the operation is rejected
    And the available balance is reported

  # Covered by: test/features/request/application/submit_request_use_case_test.dart
  @app
  Scenario: Reject an hourly period for a type that discounts balance
    Given a request type that discounts vacation days
    When the employee sends the request for a range of hours
    Then the operation is rejected
    And a period of whole days is asked for
