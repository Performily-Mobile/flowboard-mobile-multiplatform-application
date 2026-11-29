@US35
Feature: Return a request for review
  As an approver
  I want to return a request to the employee asking for more information
  So that I can resolve it with enough support

  # Covered by: test/features/request/application/resolve_request_use_cases_test.dart
  @app
  Scenario: Return a request with a comment
    Given a request in progress
    And a comment of the approver
    When the approver returns the request
    Then the request status changes to under review
    And the comment is visible to the requester

  # Covered by: test/features/request/application/resolve_request_use_cases_test.dart
  @app
  Scenario: Reject a return without comment
    Given a request in progress
    When the approver tries to return it without a comment
    Then the operation is rejected

  # Covered by: test/features/request/application/requester_use_cases_test.dart
  @app
  Scenario: Resubmit a returned request
    Given a request under review
    When the requester attaches the requested information and sends it again
    Then the request status goes back to in progress
    And the request returns to the inbox of the approver

  # Covered by: test/features/request/application/requester_use_cases_test.dart
  @app
  Scenario: Reject resubmitting a request that was not returned
    Given a request in progress
    When the requester tries to send it again
    Then the operation is rejected
