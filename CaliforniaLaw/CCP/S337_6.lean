/-!
# Code of Civil Procedure § 337.6

Status: **passed**

## The law

Stats. 1957, Ch. 719. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** Notwithstanding the provisions of Section 337.5 of this code actions may be brought on bonds or coupons as set forth in subsection 2 of said section, against which the statute of limitations ran on or after August 27, 1937; provided, such actions are brought on or before June 30, 1959.

**P02** Upon presentation for payment they shall be registered and payment shall not be made thereon until the next fiscal year following presentation unless available funds are sufficient to first pay obligations which are due or will become due from the same fund during the fiscal year of presentation and during the next succeeding six months.

**P03** Interest shall not be paid on bonds or coupons
registered for the purpose of this section.
-/

/-!
## Choices made where the text is open

- For a bond that is not registered under this section, I return mayPayNow = true and interest = the accrued interest, because the section only restricts registered ones. Should unregistered ones return false or something else?
- "On or after August 27, 1937" and "on or before June 30, 1959" are both taken as inclusive, as worded.
- Does the 1959-06-30 deadline also require that the action not have been already time-barred in some other way? Not modelled.
- The effective date of this section is only known to the range 1957-1959; not modelled.
- mayPayNow when the bond or coupon is not registered under this section: P02 says it shall be registered on presentation, but does not say what happens if it is not.
- interestPayableCents for a bond or coupon not registered under this section: P03 only addresses registered ones.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says bonds 'shall be registered' on presentation, and the payment delay is not worded as depending on registration. mayPayNow returns true for any bond that is not registered. The Case has no 'presented for payment' fact, so a bond under this section that was presented but wrongly left unregistered cannot be told apart from one never presented.
- P01's date limits are applied inclusively at both ends (on or after 1937-08-27; on or before 1959-06-30), as the text says.
-/

namespace CaliforniaLaw.CCP.S337_6

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 0
  day : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one action on a bond or coupon and its payment. Money in cents. -/
structure Case where
  /-- True if the claim is on bonds or coupons as set forth in subsection 2 of Section 337.5 (P01). A yes/no decided by that section. -/
  isBondOrCouponUnder337_5 : Bool := false
  /-- Date the statute of limitations ran on the claim (P01). -/
  limitationRanOn : Date := {}
  /-- Date the action is (or was) brought (P01). -/
  actionBroughtOn : Date := {}
  /-- True if the bond or coupon was presented for payment and registered under this section (P02, P03). -/
  registeredUnderThisSection : Bool := false
  /-- True if the current fiscal year is the one following the fiscal year of presentation or later (P02). -/
  nextFiscalYearReached : Bool := false
  /-- True if available funds are enough to first pay obligations due or becoming due from the same fund during the fiscal year of presentation and the next succeeding six months (P02). -/
  fundsSufficientForOtherObligations : Bool := false
  /-- Cents of interest that would otherwise have accrued on the registered bond or coupon (P03). -/
  accruedInterestCents : Nat := 0
  deriving DecidableEq, Repr

/-- Date as a comparable number (year, month, day). -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- True if this section lets the action be brought despite Section 337.5: it is a 337.5(2) bond or coupon, the limitation ran on or after 1937-08-27, and the action is brought on or before 1959-06-30 (P01). Does NOT cover other defenses. -/
-- "actions may be brought on bonds or coupons as set forth in subsection 2 of said section, against which the
--   statute of limitations ran on or after August 27, 1937; provided, such actions are brought on or before June 30, 1959."
def mayBringAction (c : Case) : Bool :=
  c.isBondOrCouponUnder337_5
    && decide (dateNum c.limitationRanOn ≥ 19370827)
    && decide (dateNum c.actionBroughtOn ≤ 19590630)

/-- True if payment on a registered bond or coupon may be made now (P02). Does NOT cover amount. -/
-- "Upon presentation for payment they shall be registered and payment shall not be made thereon until the next
--   fiscal year following presentation unless available funds are sufficient to first pay obligations which are
--   due or will become due from the same fund during the fiscal year of presentation and during the next
--   succeeding six months."
-- Reading: the delay applies only to registered bonds; an unregistered one is not held back by this section
-- (see the open points above).
def mayPayNow (c : Case) : Bool :=
  !c.registeredUnderThisSection || c.nextFiscalYearReached || c.fundsSufficientForOtherObligations

/-- Cents of interest payable on the registered bond or coupon (P03). -/
-- "Interest shall not be paid on bonds or coupons registered for the purpose of this section."
def interestPayableCents (c : Case) : Nat :=
  if c.registeredUnderThisSection then 0 else c.accruedInterestCents

-- Tests
def bondCase : Case :=
  { isBondOrCouponUnder337_5 := true,
    limitationRanOn := { year := 1937, month := 8, day := 27 },
    actionBroughtOn := { year := 1959, month := 6, day := 30 } }

#guard mayBringAction bondCase = true
#guard mayBringAction { bondCase with limitationRanOn := { year := 1937, month := 8, day := 26 } } = false
#guard mayBringAction { bondCase with limitationRanOn := { year := 1937, month := 8, day := 28 } } = true
#guard mayBringAction { bondCase with actionBroughtOn := { year := 1959, month := 7, day := 1 } } = false
#guard mayBringAction { bondCase with actionBroughtOn := { year := 1959, month := 6, day := 29 } } = true
#guard mayBringAction { bondCase with isBondOrCouponUnder337_5 := false } = false
#guard mayPayNow { registeredUnderThisSection := true } = false
#guard mayPayNow { registeredUnderThisSection := true, nextFiscalYearReached := true } = true
#guard mayPayNow { registeredUnderThisSection := true, fundsSufficientForOtherObligations := true } = true
#guard mayPayNow { registeredUnderThisSection := false } = true
#guard interestPayableCents { registeredUnderThisSection := true, accruedInterestCents := 500 } = 0
#guard interestPayableCents { registeredUnderThisSection := false, accruedInterestCents := 500 } = 500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ran exactly 1937-08-27, brought exactly 1959-06-30 (P01): on or after / on or before both inclusive
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1937, 8, 27⟩, actionBroughtOn := ⟨1959, 6, 30⟩} == true)

-- ran 1937-08-26 (P01): one day before August 27, 1937
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1937, 8, 26⟩, actionBroughtOn := ⟨1950, 1, 1⟩} == false)

-- ran 1937-08-28 (P01): after August 27, 1937
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1937, 8, 28⟩, actionBroughtOn := ⟨1950, 1, 1⟩} == true)

-- ran 1936-12-31 (P01): earlier year with later month/day
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1936, 12, 31⟩, actionBroughtOn := ⟨1950, 1, 1⟩} == false)

-- ran 1937-09-01 (P01): later month, earlier day
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1937, 9, 1⟩, actionBroughtOn := ⟨1950, 1, 1⟩} == true)

-- brought 1959-07-01 (P01): one day after June 30, 1959
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1940, 1, 1⟩, actionBroughtOn := ⟨1959, 7, 1⟩} == false)

-- brought 1959-06-29 (P01): before deadline
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1940, 1, 1⟩, actionBroughtOn := ⟨1959, 6, 29⟩} == true)

-- brought 1958-12-31 (P01): earlier year, later month
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1940, 1, 1⟩, actionBroughtOn := ⟨1958, 12, 31⟩} == true)

-- brought 1960-01-01 (P01): later year
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1940, 1, 1⟩, actionBroughtOn := ⟨1960, 1, 1⟩} == false)

-- not a 337.5(2) bond (P01): only bonds or coupons under subsection 2
#guard (mayBringAction {isBondOrCouponUnder337_5 := false, limitationRanOn := ⟨1940, 1, 1⟩, actionBroughtOn := ⟨1950, 1, 1⟩} == false)

-- ran too early and brought too late (P01): both conditions fail
#guard (mayBringAction {isBondOrCouponUnder337_5 := true, limitationRanOn := ⟨1930, 1, 1⟩, actionBroughtOn := ⟨1961, 1, 1⟩} == false)

-- registered, same fiscal year, funds insufficient (P02): payment waits until next fiscal year
#guard (mayPayNow {registeredUnderThisSection := true, nextFiscalYearReached := false, fundsSufficientForOtherObligations := false} == false)

-- registered, next fiscal year reached (P02): next fiscal year following presentation
#guard (mayPayNow {registeredUnderThisSection := true, nextFiscalYearReached := true, fundsSufficientForOtherObligations := false} == true)

-- registered, same year, funds sufficient (P02): unless available funds are sufficient
#guard (mayPayNow {registeredUnderThisSection := true, nextFiscalYearReached := false, fundsSufficientForOtherObligations := true} == true)

-- registered, both conditions (P02): either suffices
#guard (mayPayNow {registeredUnderThisSection := true, nextFiscalYearReached := true, fundsSufficientForOtherObligations := true} == true)

-- registered, no interest (P03): interest shall not be paid on registered bonds
#guard (interestPayableCents {registeredUnderThisSection := true, accruedInterestCents := 12345} == 0)

-- registered, zero accrued (P03): no interest
#guard (interestPayableCents {registeredUnderThisSection := true, accruedInterestCents := 0} == 0)

end CaliforniaLaw.CCP.S337_6
