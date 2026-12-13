/-!
# Civil Code § 1788.208

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** (a) A person may bring a cause of action against a creditor, private education lender, or private education loan collector for a violation of any provision of this title in order to recover or obtain any of the following:

**P02** (1) Damages in an amount equal to the sum of the following:

**P03** (A) Any actual damages sustained by that person as a result of the violation.

**P04** (B) Statutory damages in an amount as the court may allow, which shall not be less than five hundred dollars ($500) per violation.

**P05** (2) Damages pursuant to Section 3294.

**P06** (3) An order vacating any default judgment entered against that person.

**P07** (4) Restitution of all moneys taken from or paid by that person after a default judgment was entered in favor of the private education lender or private education loan collector.

**P08** (5) An order directing the private education lender or private education loan collector to do one or more of the following:

**P09** (A) Request that a consumer reporting agency correct a consumer report that it issues.

**P10** (B) Request that a consumer reporting agency remove derogatory information furnished to it after
default.

**P11** (C) Furnish correct information to a consumer reporting agency.

**P12** (6) Any other relief that the court deems proper.

**P13** (b) In the case of a class action, a defendant that violates any provision of this title shall be liable for any statutory damages for each named plaintiff as provided in subparagraph (B) of paragraph (1) of subdivision (a).

**P14** If the court finds that the defendant engaged in a pattern and practice of violating any provision of this title, the court may award additional damages to the class in an amount not to exceed the lesser of five hundred thousand dollars ($500,000) or 1 percent of the net worth of the defendant.

**P15** (c) (1) In the case of any successful cause of action under this section, the court shall award costs of the action, together with reasonable attorney’s fees as determined by the court.

**P16** (2) Reasonable attorney’s fees may be awarded to a prevailing defendant upon a finding by the court that the plaintiff’s prosecution of the cause of action was not in good faith.

**P17** (d) A private education lender or private education loan collector shall have no civil liability for damages under this section if the private education lender or private education loan collector shows by a preponderance of evidence that the violation was not intentional and resulted from a bona fide error, and occurred notwithstanding the maintenance of procedures reasonably adopted to avoid any error.

**P18** (e) A cause of action to enforce any liability created by this title shall be brought within one year from the date of the discovery by the plaintiff of the last violation, or, in the event a default judgment is entered against the debtor, one year from the date the borrower first receives a writ, notice, or order under Division 1 (commencing with Section 680.010) or Division 2 (commencing with Section 695.010) of Title 9 of Part 2 of the Code of Civil Procedure, whichever is later.
-/

/-!
## Choices made where the text is open

- P17 bona fide error defense: it is stated for a lender or collector only, so a plain "creditor" defendant gets no defense in the rule. Confirm.
- P17 says "no civil liability for damages under this section": the rule zeroes only the statutory-damages minimum (as the header says). It may also bar actual, punitive and P14 pattern-and-practice damages; the pattern-practice rule does not apply the defense.
- P13/P04: statutory damages in a class action are read as 50000 cents x violations x named plaintiffs (per-plaintiff violation count). Whether the multiplier is per violation per plaintiff is a reading.
- P14: "1 percent of net worth" is rounded down to whole cents; the section does not say how to round.
- P14: the lesser-of is applied to the cap only; the court "may" award, so this is a ceiling not an entitlement.
- P18: "whichever is later" is applied only when a default judgment was entered. "Same month and day, next year" leaves 29 February discoveries undefined.
- P18: the header's fact `firstWritNoticeOrOrder` is a single date for "the borrower"; the section says "the debtor" in one place and "the borrower" in another, assumed the same person.
- P12 and P16 (other relief; fees to a prevailing defendant for bad faith) are left to the court and not modelled.
- Whether the bona fide error defense (P17, "no civil liability for damages under this section") also wipes out the additional pattern-and-practice class damages (P14) for a lender or collector.
- How to round 1 percent of a net worth that is not a whole multiple of 100 cents (P14).
- Deadline when the discovery or writ date is February 29 (P18: "one year from the date").
- Whether namedPlaintiffs greater than 1 matters in a non-class action (P13 speaks only of class actions).
-/

/-!
## Points a checker marked as unclear or missing

- P14 '1 percent of the net worth' is computed as netWorthCents / 100 rounded down. This can be up to 1 cent below the exact amount, which is a fair integer reading.
- filingDeadline adds one calendar year to the same month and day. A Feb 29 start gives Feb 29 of a non-leap year, which is not a real date. The statute does not say how to count a year from Feb 29.
- The facts cannot express actual damages, Section 3294 damages, vacatur, restitution, credit-report orders, other relief, or costs and fees (P03, P05-P12, P15-P16). minStatutoryDamagesCents covers only the P04/P13 statutory floor.
- The P17 defense ends 'civil liability for damages'. The model handles this only in statutory damages. Non-damage remedies are not modeled, so the facts cannot test that P17 leaves them available.
-/

namespace CaliforniaLaw.CIV.S1788_208

/-- Calendar date. -/
structure Date where
  year : Nat := 2000
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who the defendant is (P01). -/
inductive DefendantKind where
  | creditor
  | privateEducationLender
  | privateEducationLoanCollector
  deriving DecidableEq, Repr

/-- Facts about one civil action under this section. -/
structure Case where
  /-- Kind of defendant (P01, P17). -/
  defendant : DefendantKind := DefendantKind.creditor
  /-- Number of violations of this title found against the defendant for each
      plaintiff (P04). -/
  violationCount : Nat := 0
  /-- The action is a class action (P13). -/
  isClassAction : Bool := false
  /-- Number of named plaintiffs in a class action (P13). Use 1 for an ordinary action. -/
  namedPlaintiffs : Nat := 1
  /-- The court found the defendant engaged in a pattern and practice of violating this
      title (P14). -/
  patternAndPractice : Bool := false
  /-- The defendant's net worth, in cents (P14). -/
  defendantNetWorthCents : Nat := 0
  /-- The defendant (lender or collector) showed by a preponderance of evidence that the
      violation was not intentional, resulted from a bona fide error, and occurred despite
      procedures reasonably adopted to avoid error. One yes/no (P17). -/
  bonaFideErrorShown : Bool := false
  /-- Date the plaintiff discovered the last violation (P18). -/
  lastViolationDiscovered : Date := {}
  /-- A default judgment was entered against the debtor (P18). -/
  defaultJudgmentEntered : Bool := false
  /-- Date the borrower first received a writ, notice or order under Division 1 or 2 of
      Title 9 of Part 2 of the Code of Civil Procedure; meaningful only if a default
      judgment was entered (P18). -/
  firstWritNoticeOrOrder : Date := {}
  deriving DecidableEq, Repr

/-- a is strictly earlier than b. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) ||
      (a.month == b.month && decide (a.day < b.day))))

/-- Smallest statutory damages, in cents, the court must allow under (a)(1)(B): 50000
    cents times violations, times named plaintiffs if a class action (P04, P13); 0 if
    the bona fide error defense bars damages for a lender or collector (P17). Excludes
    actual, punitive, and additional class damages, costs and fees. -/
-- (a)(1)(B) "Statutory damages in an amount as the court may allow, which shall not be
-- less than five hundred dollars ($500) per violation."
-- (b) "In the case of a class action, a defendant that violates any provision of this
-- title shall be liable for any statutory damages for each named plaintiff ..."
-- (d) "A private education lender or private education loan collector shall have no
-- civil liability for damages under this section if [it] shows by a preponderance of
-- evidence that the violation was not intentional and resulted from a bona fide error,
-- and occurred notwithstanding the maintenance of procedures reasonably adopted to
-- avoid any error." The defense is available only to a lender or collector, not to a
-- plain "creditor".
def minStatutoryDamagesCents (c : Case) : Nat :=
  let defenseAvailable := c.defendant != DefendantKind.creditor
  if defenseAvailable && c.bonaFideErrorShown then 0
  else 50000 * c.violationCount * (if c.isClassAction then c.namedPlaintiffs else 1)

/-- Largest additional class damages, in cents, the court may award for a pattern and
    practice: the lesser of 50000000 cents or 1 percent of net worth (P14). 0 if not a
    class action or no pattern and practice. -/
-- "the court may award additional damages to the class in an amount not to exceed the
-- lesser of five hundred thousand dollars ($500,000) or 1 percent of the net worth of
-- the defendant."  1 percent is taken as net worth / 100, rounded down to whole cents.
def maxPatternPracticeDamagesCents (c : Case) : Nat :=
  if c.isClassAction && c.patternAndPractice then
    Nat.min 50000000 (c.defendantNetWorthCents / 100)
  else 0

/-- The last date a suit may be brought: one year from discovery of the last violation,
    or, if a default judgment was entered, one year from the first writ/notice/order if
    that is later (P18). Same month and day, next year. -/
-- "(e) A cause of action ... shall be brought within one year from the date of the
-- discovery by the plaintiff of the last violation, or, in the event a default
-- judgment is entered against the debtor, one year from the date the borrower first
-- receives a writ, notice, or order ..., whichever is later."
def filingDeadline (c : Case) : Date :=
  let a : Date := { c.lastViolationDiscovered with year := c.lastViolationDiscovered.year + 1 }
  if c.defaultJudgmentEntered then
    let b : Date := { c.firstWritNoticeOrOrder with year := c.firstWritNoticeOrOrder.year + 1 }
    if dateLt a b then b else a
  else a

#guard minStatutoryDamagesCents { violationCount := 1 } = 50000
#guard minStatutoryDamagesCents { violationCount := 3 } = 150000
#guard minStatutoryDamagesCents { violationCount := 0 } = 0
#guard minStatutoryDamagesCents { isClassAction := true, namedPlaintiffs := 4, violationCount := 2 } = 400000
#guard minStatutoryDamagesCents { defendant := DefendantKind.privateEducationLender, bonaFideErrorShown := true, violationCount := 2 } = 0
#guard minStatutoryDamagesCents { defendant := DefendantKind.creditor, bonaFideErrorShown := true, violationCount := 2 } = 100000
#guard minStatutoryDamagesCents { defendant := DefendantKind.privateEducationLoanCollector, violationCount := 2 } = 100000
#guard maxPatternPracticeDamagesCents { isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 1000000000 } = 10000000
#guard maxPatternPracticeDamagesCents { isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 5000000000 } = 50000000
#guard maxPatternPracticeDamagesCents { isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 10000000000 } = 50000000
#guard maxPatternPracticeDamagesCents { isClassAction := false, patternAndPractice := true, defendantNetWorthCents := 10000000000 } = 0
#guard maxPatternPracticeDamagesCents { isClassAction := true, patternAndPractice := false, defendantNetWorthCents := 10000000000 } = 0
#guard filingDeadline { lastViolationDiscovered := { year := 2023, month := 3, day := 10 } } = ({ year := 2024, month := 3, day := 10 } : Date)
#guard filingDeadline { lastViolationDiscovered := { year := 2023, month := 3, day := 10 }, defaultJudgmentEntered := true, firstWritNoticeOrOrder := { year := 2023, month := 6, day := 1 } } = ({ year := 2024, month := 6, day := 1 } : Date)
#guard filingDeadline { lastViolationDiscovered := { year := 2023, month := 3, day := 10 }, defaultJudgmentEntered := true, firstWritNoticeOrOrder := { year := 2023, month := 1, day := 1 } } = ({ year := 2024, month := 3, day := 10 } : Date)
#guard filingDeadline { lastViolationDiscovered := { year := 2023, month := 3, day := 10 }, defaultJudgmentEntered := false, firstWritNoticeOrOrder := { year := 2023, month := 6, day := 1 } } = ({ year := 2024, month := 3, day := 10 } : Date)
#guard filingDeadline { lastViolationDiscovered := { year := 2023, month := 3, day := 10 }, defaultJudgmentEntered := true, firstWritNoticeOrOrder := { year := 2023, month := 3, day := 10 } } = ({ year := 2024, month := 3, day := 10 } : Date)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- creditor, one violation (P01 P04): not less than $500 per violation
#guard (minStatutoryDamagesCents {violationCount := 1} == 50000)

-- creditor, three violations (P04): 3 x $500 = $1,500
#guard (minStatutoryDamagesCents {violationCount := 3} == 150000)

-- no violations (P04): 0 x $500
#guard (minStatutoryDamagesCents {violationCount := 0} == 0)

-- lender shows bona fide error (P17): lender has no civil liability for damages
#guard (minStatutoryDamagesCents {defendant := DefendantKind.privateEducationLender, violationCount := 2, bonaFideErrorShown := true} == 0)

-- collector shows bona fide error (P17): collector has no civil liability for damages
#guard (minStatutoryDamagesCents {defendant := DefendantKind.privateEducationLoanCollector, violationCount := 1, bonaFideErrorShown := true} == 0)

-- creditor cannot use bona fide error defense (P04 P17): defense covers only lenders and collectors; 2 x $500
#guard (minStatutoryDamagesCents {defendant := DefendantKind.creditor, violationCount := 2, bonaFideErrorShown := true} == 100000)

-- lender without the defense, two violations (P04 P17): 2 x $500
#guard (minStatutoryDamagesCents {defendant := DefendantKind.privateEducationLender, violationCount := 2} == 100000)

-- class action, 3 named plaintiffs, 2 violations (P04 P13): $500 x 2 violations x 3 named plaintiffs = $3,000
#guard (minStatutoryDamagesCents {violationCount := 2, isClassAction := true, namedPlaintiffs := 3} == 300000)

-- class action, lender with bona fide error (P13 P17): no civil liability for damages
#guard (minStatutoryDamagesCents {defendant := DefendantKind.privateEducationLender, violationCount := 2, isClassAction := true, namedPlaintiffs := 3, bonaFideErrorShown := true} == 0)

-- pattern, 1% of net worth is lower (P14): 1% of $10,000,000 = $100,000 < $500,000
#guard (maxPatternPracticeDamagesCents {isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 1000000000} == 10000000)

-- pattern, 1% equals cap (P14): 1% of $50,000,000 = $500,000
#guard (maxPatternPracticeDamagesCents {isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 5000000000} == 50000000)

-- pattern, 1% one cent over cap (P14): lesser of $500,000 and $500,000.01
#guard (maxPatternPracticeDamagesCents {isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 5000000100} == 50000000)

-- pattern, 1% one cent under cap (P14): 1% of $49,999,999 = $499,999.99
#guard (maxPatternPracticeDamagesCents {isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 4999999900} == 49999999)

-- pattern, huge net worth (P14): capped at $500,000
#guard (maxPatternPracticeDamagesCents {isClassAction := true, patternAndPractice := true, defendantNetWorthCents := 100000000000} == 50000000)

-- pattern but not class action (P13 P14): additional damages are to the class
#guard (maxPatternPracticeDamagesCents {isClassAction := false, patternAndPractice := true, defendantNetWorthCents := 1000000000} == 0)

-- class action without pattern finding (P14): requires a pattern and practice finding
#guard (maxPatternPracticeDamagesCents {isClassAction := true, patternAndPractice := false, defendantNetWorthCents := 1000000000} == 0)

-- deadline, no default judgment (P18): one year from discovery
#guard (filingDeadline {lastViolationDiscovered := {year := 2023, month := 3, day := 10}} == ({year := 2024, month := 3, day := 10} : Date))

-- deadline, default judgment, writ later (P18): whichever is later: one year from writ
#guard (filingDeadline {lastViolationDiscovered := {year := 2023, month := 3, day := 10}, defaultJudgmentEntered := true, firstWritNoticeOrOrder := {year := 2023, month := 6, day := 1}} == ({year := 2024, month := 6, day := 1} : Date))

-- deadline, default judgment, writ earlier (P18): whichever is later: discovery
#guard (filingDeadline {lastViolationDiscovered := {year := 2023, month := 3, day := 10}, defaultJudgmentEntered := true, firstWritNoticeOrOrder := {year := 2022, month := 12, day := 1}} == ({year := 2024, month := 3, day := 10} : Date))

-- deadline, writ date but no default judgment (P18): writ alternative only if default judgment entered
#guard (filingDeadline {lastViolationDiscovered := {year := 2023, month := 3, day := 10}, defaultJudgmentEntered := false, firstWritNoticeOrOrder := {year := 2023, month := 6, day := 1}} == ({year := 2024, month := 3, day := 10} : Date))

-- deadline, writ one day after discovery (P18): later by one day
#guard (filingDeadline {lastViolationDiscovered := {year := 2023, month := 5, day := 20}, defaultJudgmentEntered := true, firstWritNoticeOrOrder := {year := 2023, month := 5, day := 21}} == ({year := 2024, month := 5, day := 21} : Date))

-- deadline, writ in later year (P18): writ is later; one year after it
#guard (filingDeadline {lastViolationDiscovered := {year := 2023, month := 11, day := 30}, defaultJudgmentEntered := true, firstWritNoticeOrOrder := {year := 2024, month := 1, day := 15}} == ({year := 2025, month := 1, day := 15} : Date))

end CaliforniaLaw.CIV.S1788_208
