@US32
Feature: Approver inbox
  As the person in charge of approving some requests
  I want to see the requests I have to resolve
  So that I can prioritize my work

  @api
  Scenario: List the pending requests with filters
    Given an approver with assigned requests
    When the approver checks the inbox filtering by type or by age
    Then the pending requests that match the filters are returned

  @api
  Scenario: Empty inbox
    Given an approver without pending requests
    When the approver checks the inbox
    Then an empty list is returned
