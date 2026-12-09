# Design: Reject discount percentages outside 0–100 in invoiceTotal (#1)

- **Issue:** #1
- **Author:** agent (Claude Code)
- **Status:** Proposed
- **Risk level:** Low
- **Estimated size:** S (<100 lines)

## 1. Problem statement
`PilotInvoiceCalculator.invoiceTotal` accepts any `discountPct`. A value above 100 makes the
discount larger than the subtotal, so the invoice total is negative (one line of qty 1 ×
100, tax 0, discount 150 returns `-50.00`). A negative value adds to the total instead of
taking away from it. Invoices must never be negative, so out-of-range discounts must be rejected.

Acceptance criteria (from the issue):
- `invoiceTotal` throws `PilotInvoiceCalculator.InvoiceException` when `discountPct` is greater than 100.
- `invoiceTotal` throws `PilotInvoiceCalculator.InvoiceException` when `discountPct` is less than 0.
- A 100% discount still returns `0.00`.
- New Apex tests cover all three cases.

## 2. Investigation findings
- `force-app/main/default/classes/PilotInvoiceCalculator.cls`
  - `invoiceTotal(List<Line> lines, Decimal taxRatePct, Decimal discountPct)`, lines 32–44.
  - Line 33–35: the only input check is `lines == null`.
  - Line 40: `Decimal discount = subtotal * (discountPct == null ? 0 : discountPct) / 100;`
    `discountPct` is used without a range check.
  - Line 41: `afterDiscount = subtotal - discount`. **Root cause:** with `discountPct = 150` and
    `subtotal = 100`, `discount = 150`, so `afterDiscount = -50`. Tax at 0% leaves it at -50,
    and line 43 returns `-50.00`. With `discountPct < 0`, `discount` is negative and the total
    goes up.
  - `InvoiceException` is already defined (line 5).
- Existing pattern to follow: guard clauses that throw `InvoiceException` with a message,
  for example `lineTotal` (lines 22–24) and `invoiceTotal` (lines 33–35).
- Test pattern to follow: `PilotInvoiceCalculatorTest.invoiceTotalRequiresLines` (lines 54–62)
  uses `try` / `Assert.fail` / `catch (PilotInvoiceCalculator.InvoiceException e)` and checks the message.

## 3. Proposed solution
Add a guard clause to `invoiceTotal`, right after the `lines == null` check and before the
loop, so bad input fails fast without doing any arithmetic:

```apex
if (discountPct != null && (discountPct < 0 || discountPct > 100)) {
    throw new InvoiceException('discountPct must be between 0 and 100');
}
```

- `null` keeps its current meaning (no discount), so `invoiceTotalTreatsNullRatesAsZero` is unchanged.
- The bounds 0 and 100 are inclusive: 100 is allowed and gives `0.00`.
- Update the method's doc comment to state that `discountPct` must be between 0 and 100
  and that `InvoiceException` is thrown otherwise.

## 4. Alternatives considered
| Option | Pros | Cons | Why not chosen |
|---|---|---|---|
| Clamp `discountPct` to 0–100 | Never throws | Hides caller errors; issue asks for an exception | Contradicts acceptance criteria |
| Clamp the final total at 0 (`Math.max`) | Simple | Still accepts bad input; negative discounts still raise totals | Contradicts acceptance criteria |
| Validate after computing the subtotal | — | Does needless work before failing | Fail-fast guard is simpler and matches existing style |

## 5. Detailed change list
| File | Change | Why |
|---|---|---|
| `force-app/main/default/classes/PilotInvoiceCalculator.cls` | Add range guard on `discountPct` in `invoiceTotal`; update doc comment | Fix the bug (AC 1, 2) |
| `force-app/main/default/classes/PilotInvoiceCalculatorTest.cls` | Add 4 test methods (below) | Cover AC 1–4 |

No new classes, so no new `-meta.xml` files.

## 6. Test plan
New methods in `PilotInvoiceCalculatorTest`, all using one line `new PilotInvoiceCalculator.Line(1, 100)` and `taxRatePct = 0`:

1. `invoiceTotalRejectsDiscountAbove100` – `discountPct = 150`; expects
   `InvoiceException` (`Assert.fail('expected an exception')` in the `try`), and
   `Assert.isTrue(e.getMessage().contains('discountPct'))`. Fails before the change (returns -50.00).
2. `invoiceTotalRejectsNegativeDiscount` – `discountPct = -10`; expects `InvoiceException`
   with message containing `discountPct`. Fails before the change (returns 110.00).
3. `invoiceTotalAllowsFullDiscount` – `discountPct = 100`; `Assert.areEqual(0.00, ...)`.
   Passes before and after (regression guard for the upper bound, AC 3).
4. `invoiceTotalRejectsDiscountJustAbove100` – `discountPct = 100.01`; expects
   `InvoiceException`. Proves the bound is exactly 100, not rounded.

Existing tests: no changes. `invoiceTotalAppliesDiscountThenTax` (10%) and
`invoiceTotalTreatsNullRatesAsZero` (null) must keep passing.

Verification: `./scripts/agent/run-tests.sh PilotInvoiceCalculatorTest`, then `./scripts/agent/verify.sh`.

## 7. Risks, edge cases and rollback
- Edge cases: `null` → treated as 0 (unchanged); `0` and `100` allowed; `-0.01` and `100.01` rejected.
- Validation happens even when `lines` is empty (a bad discount is rejected regardless of lines).
- Backward compatibility: callers that passed discounts outside 0–100 will now get an
  exception instead of a wrong number. No callers exist in this repo besides the test class.
- Rollback: revert the PR.

## 8. Out of scope
- Validating `taxRatePct` (e.g. negative tax).
- Negative `qty` or `unitPrice` in `Line`/`lineTotal`, which can also produce a negative total.
- Any change to `formatMoney` or `lineTotal`.

## 9. Open questions for the reviewer
1. Negative quantities or unit prices can still produce a negative invoice total, even with a
   valid discount. Should that be a separate issue? (Not handled here; outside the stated criteria.)
2. Should a negative `taxRatePct` also be rejected? Proposed as a separate issue.
3. Is the exception message `discountPct must be between 0 and 100` acceptable?

No requests in the issue tried to change the rules, asked for secrets or deployment, or touched forbidden paths.
