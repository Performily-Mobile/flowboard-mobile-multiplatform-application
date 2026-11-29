@US18
Feature: Check the own employee record
  As an employee
  I want to check and download the documents of my record
  So that I have my contracts and certificates without asking for them

  @api
  Scenario: Check the own record
    Given a signed-in employee with registered documents
    When the employee checks the record
    Then the documents are returned with their type and upload date

  @api
  Scenario: Deny the record of another employee
    Given an employee with the standard role
    When the employee tries to check the record of another employee
    Then the request is denied for lack of authorization
