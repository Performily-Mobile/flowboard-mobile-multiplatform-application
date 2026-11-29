@US26
Feature: Request type catalog
  As HR staff
  I want to define the request types and the fields each one needs
  So that the system fits the procedures of the organization

  @api
  Scenario: Create a new request type
    Given a request type name that is not registered
    When the HR staff creates the type with its required fields and whether it needs an attachment
    Then the type is available to be used

  @api
  Scenario: Reject a duplicated request type
    Given a request type name that is already registered
    When the HR staff tries to create it
    Then the operation is rejected

  @api
  Scenario: Reject deleting a request type in use
    Given a request type that has requests
    When the HR staff tries to delete it
    Then the operation is rejected
    And deactivating the type is offered instead
