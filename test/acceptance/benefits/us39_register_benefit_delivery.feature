@US39
Feature: Register the delivery of a benefit
  As HR staff
  I want to register the actual delivery of a benefit
  So that I keep track of what was already granted

  # Covered by: test/features/benefits/application/register_delivery_use_case_test.dart
  @app @api
  Scenario: Register the delivery of an assigned benefit
    Given a benefit that is assigned and not delivered yet
    When the HR staff registers the delivery with its date
    Then the benefit is marked as delivered
    And the HR staff that registered it is recorded

  # Covered by: test/features/benefits/application/register_delivery_use_case_test.dart
  @app @api
  Scenario: Reject a benefit that was already delivered
    Given a benefit whose delivery is already registered
    When the HR staff tries to register it again
    Then the operation is rejected

  # Covered by: test/features/benefits/application/register_delivery_use_case_test.dart
  @app
  Scenario: Reject a cancelled assignment
    Given a cancelled benefit assignment
    When the HR staff tries to register its delivery
    Then the operation is rejected

  # Covered by: test/features/benefits/application/register_delivery_use_case_test.dart
  @app
  Scenario: Reject a delivery date in the future
    Given today is a day in Lima time
    When the HR staff registers the delivery with a later date
    Then the operation is rejected

  # Covered by: test/features/benefits/application/register_delivery_use_case_test.dart
  @app
  Scenario: Reject a delivery date before the validity starts
    Given an assigned benefit with its validity period
    When the HR staff registers the delivery with a date before the start of the validity
    Then the operation is rejected
