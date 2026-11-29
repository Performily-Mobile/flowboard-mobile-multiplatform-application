@US30
Feature: Track own requests
  As an employee
  I want to check the status of my requests
  So that I know where they are without asking anyone

  @api
  Scenario: List the requests of the employee
    Given an employee with registered requests
    When the employee checks the list
    Then the requests are returned with their type, date, status and approver

  @api
  Scenario: Filter the requests by status
    Given an employee with requests in several statuses
    When the employee filters by one status
    Then only the requests in that status are returned

  @api
  Scenario: List the requests of an employee without requests
    Given an employee without registered requests
    When the employee checks the list
    Then an empty list is returned

  # Covered by: test/features/request/application/request_people_resolver_test.dart
  @app
  Scenario: Show the names of the people of each request
    Given a list of requests with the identifiers of the requester and the approver
    When the list is shown to the employee
    Then each request shows the name of its requester and its approver
    And the default names are kept when the employee directory is not available
