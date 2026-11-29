@US29
Feature: Route the request to its approver
  As HR staff
  I want each request to go automatically to the person who must resolve it
  So that no request is left without someone in charge

  @api
  Scenario: Route the request to the direct manager
    Given an employee with a direct manager
    When the employee creates a request
    Then the request is assigned to that direct manager

  @api
  Scenario: Route the request of an employee without direct manager to HR
    Given an employee without a reporting line
    When the employee creates a request
    Then the request is assigned to the Human Resources area
