# Acceptance criteria (Gherkin)

This folder keeps the acceptance criteria of the User Stories of the Request, Workspace and Benefits
bounded contexts, written in Gherkin (Given-When-Then). There is one `.feature` file per User Story. The
scenarios are the ones of section 2.4.1 of the project report, plus a few rules that the app checks
before calling the API (for example, the 500 characters limit of a rejection reason).

## Tags

- `@USxx`: User Story that the scenario belongs to.
- `@app`: the rule is checked by the app and a unit test covers it. The file of that test is written
  in a comment above the scenario (for example `test/features/request/application/...`).
- `@api`: the rule is checked by the RESTful API (`flowboard-mobile-service`), because the app does
  not have the data to decide it (for example, a duplicated name or a request assigned to another
  approver).
- `@app @api`: the app checks part of the rule and the API checks the rest (for example, the app
  sends the termination and the API publishes the event that disables the account).

## How they are used

The files are the specification of the acceptance tests. They are not run with a Gherkin runner:
the `@app` scenarios are checked by the unit tests of `test/features`, which run with:

```bash
flutter test
```
