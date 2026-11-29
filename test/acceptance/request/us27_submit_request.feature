@US27
Feature: Submit a request
  As an employee
  I want to send a request choosing its type
  So that I can process vacations, leaves or permissions without informal channels

  # Covered by: test/features/request/application/submit_request_use_case_test.dart
  @app
  Scenario: Submit a request with every required field
    Given a request type is selected
    And every required field of the type is filled
    When the employee sends the request
    Then the request is registered in progress
    And it is assigned to the corresponding approver

  # Covered by: test/features/request/application/submit_request_use_case_test.dart
  @app
  Scenario: Reject a request with missing required fields
    Given a request type with required fields
    And one of those fields is left blank
    When the employee tries to send the request
    Then the operation is rejected
    And the missing field is reported

  # Covered by: test/features/request/application/submit_request_use_case_test.dart
  @app
  Scenario: Reject a request without the required attachment
    Given a request type that needs a supporting document
    When the employee sends the request without an attachment
    Then the operation is rejected
