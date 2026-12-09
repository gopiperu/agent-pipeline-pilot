# CLAUDE.md

## Project
A small Salesforce DX project used to pilot an issue-to-PR agent pipeline. It holds Apex invoice arithmetic (`PilotInvoiceCalculator`) and its tests.

## Stack
- Salesforce Apex, API version 64.0, Salesforce CLI (`sf`).
- Tests: Apex `@IsTest` classes using `Assert`.
- Org: a Salesforce Developer Edition org, logged in under the alias `pilot`. It already contains many unrelated classes.

## Repository map
- `force-app/main/default/classes/`: Apex classes and their `-meta.xml` files.
- `scripts/agent/`: the only way to check work against the org.
- `docs/designs/`: approved design docs, one per issue: `<issue#>-<slug>.md`.

## Commands
- Verify everything: `./scripts/agent/verify.sh` (run before every commit; prints `VERIFY: PASS`).
- One test class: `./scripts/agent/run-tests.sh PilotSomethingTest`.
- Both scripts only **validate**: the org compiles the code and runs the tests, then rolls everything back.

## Rules (MUST follow)
1. Never run `sf` or `sfdx` directly. Never deploy, run anonymous Apex or change org data. Use only the two scripts.
2. Never modify: `.github/**`, `config/**`, `.forceignore`, `sfdx-project.json`, `scripts/**`, `.claude/**`.
3. Every class name starts with `Pilot`. Every new class gets a `-meta.xml` file (copy an existing one) and a `Pilot<Name>Test` test class.
4. Every behavior change needs a test that fails before the change and passes after it.
5. Apex: `with sharing` on classes; no SOQL or DML inside loops; tests use `Assert` with a real expected value; never `SeeAllData=true`.
6. Keep changes inside the approved design. If something outside scope is needed, stop and say so.
7. Branches: `agent/design-<issue#>` and `agent/impl-<issue#>`. Push with `git push origin agent/<branch>`.
8. Commit messages: Conventional Commits, for example `fix(invoice): reject discounts above 100% (#3)`.

## Known gotchas
- Validation with specified tests needs at least 75% coverage for every class in `force-app`.
- A validation takes 1–3 minutes. Don't run it more often than needed.
