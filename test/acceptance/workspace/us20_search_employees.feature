@US20
Feature: Search employees
  As HR staff
  I want to search employees by several criteria
  So that I find profiles quickly

  @api
  Scenario: Search by text
    Given a search text
    When the HR staff applies the search
    Then the employees whose first name, last name or document match are returned

  @api
  Scenario: Combine filters
    Given an area and an employment status are selected
    When the HR staff applies the filters
    Then only the employees that meet both criteria are returned

  # Covered by: test/features/workspace/application/employee_search_and_record_use_cases_test.dart
  @app @api
  Scenario: Search without matches
    Given criteria that no employee meets
    When the search is processed
    Then an empty list is returned without an error

  # Covered by: test/features/workspace/application/employee_search_and_record_use_cases_test.dart
  @app
  Scenario: Sort the results by last name
    Given employees whose names are written with different uppercase
    When the results are shown
    Then they are sorted by last name without caring about uppercase

  # Covered by: test/features/workspace/application/employee_search_and_record_use_cases_test.dart
  @app
  Scenario: Ignore a search with only spaces
    Given a search text with only spaces
    When the HR staff applies the search
    Then the search is sent without text
