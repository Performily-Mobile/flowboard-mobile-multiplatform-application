@US33
Feature: Approve a request
  As the person in charge of approving some requests
  I want to approve a request
  So that the procedure of the employee is authorized

  # Covered by: test/features/request/application/resolve_request_use_cases_test.dart
  @app
  Scenario: Approve a request in progress
    Given a request in progress assigned to the approver
    When the approver approves it
    Then the request status changes to approved
    And the change is registered with its author and date

  @api
  Scenario: Reject approving a resolved request
    Given a request that is already approved or rejected
    When the approver tries to approve it
    Then the operation is rejected

  @api
  Scenario: Reject an approver who is not assigned
    Given a request assigned to another approver
    When the approver tries to resolve it
    Then the operation is rejected for lack of authorization
