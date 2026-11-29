@US34
Feature: Reject a request with a mandatory reason
  As the person in charge of approving some requests
  I want to reject a request with its reason
  So that the employee understands the decision

  # Covered by: test/features/request/application/resolve_request_use_cases_test.dart
  @app
  Scenario: Reject a request with a reason
    Given a request in progress
    And a rejection reason
    When the approver rejects the request
    Then the request status changes to rejected
    And the reason is saved and visible to the requester

  # Covered by: test/features/request/application/resolve_request_use_cases_test.dart
  @app
  Scenario: Reject a rejection without reason
    Given a request in progress
    When the approver tries to reject it without a reason
    Then the operation is rejected
    And the reason is reported as mandatory

  # Covered by: test/features/request/application/resolve_request_use_cases_test.dart
  @app
  Scenario: Reject a reason longer than 500 characters
    Given a request in progress
    When the approver rejects it with a reason of 501 characters
    Then the operation is rejected
