@US37
Feature: Benefit catalog
  As HR staff
  I want to define the benefit types the organization grants
  So that I can manage them in a uniform way

  # Covered by: test/features/benefits/application/benefit_catalog_use_cases_test.dart
  @app @api
  Scenario: Create a benefit type
    Given a benefit name that is not registered
    When the HR staff creates the type saying whether it tracks a balance and its unit
    Then the type is available to be assigned

  @api
  Scenario: Reject a duplicated benefit name
    Given a benefit name that is already registered
    When the HR staff tries to create it
    Then the operation is rejected

  # Covered by: test/features/benefits/application/benefit_catalog_use_cases_test.dart
  @app
  Scenario: Reject a benefit type without a name
    Given a benefit type whose name is left blank
    When the HR staff tries to create it
    Then the operation is rejected
    And the name is asked for

  # Covered by: test/features/benefits/application/benefit_catalog_use_cases_test.dart
  @app
  Scenario: Reject a name longer than 80 characters
    Given a benefit name longer than 80 characters
    When the HR staff tries to create the type
    Then the operation is rejected

  # Covered by: test/features/benefits/application/benefit_catalog_use_cases_test.dart
  @app
  Scenario: Activate or deactivate a benefit type
    Given a benefit type of the catalog
    When the HR staff changes its status
    Then an active type becomes inactive and an inactive type becomes active
    And an inactive type stays in the catalog but can no longer be assigned
