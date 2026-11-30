@US38
Feature: Assign a benefit
  As HR staff
  I want to assign benefits to one employee or to a whole area
  So that I can record who is entitled to each incentive

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app @api
  Scenario: Assign a benefit to one employee
    Given an active employee and an active benefit type
    When the HR staff registers the assignment with its period
    Then the benefit is linked to the employee

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app @api
  Scenario: Assign a benefit to an area
    Given an area with active employees
    When the HR staff registers the assignment of the benefit to the area
    Then the benefit is linked to every active employee of the area
    And the employees that already had it in the period are skipped and reported

  @api
  Scenario: Reject a duplicated assignment in the same period
    Given an employee that already has the benefit assigned in the period
    When the HR staff tries to assign it again
    Then the operation is rejected

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app
  Scenario: Preview the employees of an area that will receive the benefit
    Given an area, a benefit type and a period
    When the HR staff chooses to assign the benefit to the area
    Then the number of employees that will receive it and the number that will be skipped are shown

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app
  Scenario: Reject an inactive benefit type
    Given an inactive benefit type
    When the HR staff tries to assign it
    Then the operation is rejected

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app
  Scenario: Reject an invalid quantity
    Given a quantity that is zero or negative, has more than 2 decimals or more than 10 integer digits
    When the HR staff tries to register the assignment
    Then the operation is rejected
    And the quantity field is flagged

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app
  Scenario: Reject decimals in a benefit measured in units
    Given a benefit type measured in units
    When the HR staff assigns a quantity with decimals
    Then the operation is rejected
    And a whole number is asked for

  # Covered by: test/features/benefits/application/assign_benefit_use_cases_test.dart
  @app
  Scenario: Reject a period that ends before it starts
    Given an end date before the start date
    When the HR staff tries to register the assignment
    Then the operation is rejected
