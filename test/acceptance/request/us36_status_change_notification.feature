@US36
Feature: Status change notification
  As an employee
  I want to be notified when the status of my request changes
  So that I know it without checking the platform

  @api
  Scenario Outline: Notify the requester when the request is resolved
    Given a request whose status changes to <status>
    When the change of status is registered
    Then a notification with the new status is sent to the requester

    Examples:
      | status       |
      | approved     |
      | rejected     |
      | under review |

  @api
  Scenario: Notify the approver of a new request
    Given a request sent by an employee
    When it is assigned to its approver
    Then a notification is sent to that approver
