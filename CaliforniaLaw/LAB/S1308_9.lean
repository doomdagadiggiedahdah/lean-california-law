/-!
# Labor Code § 1308.9

Status: **passed**

## The law

Stats. 2003, Ch. 667, Sec. 4 (SB 210, 2003-04 session). In force from 2004-01-01.

**P01** (a) If the Labor Commissioner provides written consent pursuant to Section 1308.5 for the employment of a minor under a contract described in Section 6750 of the Family Code, that consent shall be void after the expiration of 10 business days from the date written consent was granted, unless it is attached to a true and correct copy of the trustee’s statement evidencing the establishment on behalf of the minor of a “Coogan Trust Account” pursuant to Chapter 3 (commencing with Section 6750) of Part 3 of Division 11 of the Family Code.

**P02** If the written consent is attached to a true and correct copy of that trustee’s statement, the written consent shall be valid for a six-month period.

**P03** (b) A person may not apply for the written consent of the Labor Commissioner to employ the same minor under a contract described in Section 6750 of the Family Code more than once in any six-month period.

**P04** If written consent is issued by the Labor Commissioner for the employment of the same minor more than once within any six-month period, the earliest dated written consent shall be valid and any other written consent issued during that six-month period shall be void.
-/

/-!
## Choices made where the text is open

- Does "valid for a six-month period" run through the same calendar day six months later (read that way, inclusive) or end the day before? Same question for "within any six-month period" in P03/P04.
- When two consents for the same minor have the same date, "earliest dated" does not pick one. Read as neither voids the other.
- Chains: consents in January, April and August. April is void under P04. Is August void because of April (any six-month period) or valid because April is void? Read as void whenever any earlier consent is within six months, whether or not that one is void.
- For a consent with no attached statement, the text says it is void "after the expiration of 10 business days". Read as valid through business day 10 and void from day 11. The Case gives business days directly, so how to count business days (holidays) is left to the caller.
- P01 says the statement is attached to the consent without a deadline; the header supplies "within 10 business days". If attached later (after day 10), is the consent revived? Read as not.
- P03 (applying more than once) is a prohibition on the applicant with no stated consequence; not modelled.
- Exactly 10 business days after the grant with no trustee's statement: whether "after the expiration of 10 business days" makes the consent void on the 10th business day itself or only from the 11th.
- Attached consent on the exact six-month anniversary of the grant (e.g. granted 2024-01-15, asked about 2024-07-15): whether the six-month period includes that day.
- Two consents for the same minor with the same grant date: which one is "the earliest dated".
- An earlier consent that is itself void under P01 (no trustee's statement after 10 business days): whether it still makes a later consent within six months void under P04, given P04 says the earliest "shall be valid".
- Whether the six-month window in P04 is measured strictly backward from this consent's grant date (sliding window) or in some fixed period, when consents are spaced near exactly six months apart.
-/

/-!
## Points a checker marked as unclear or missing

- P01 sets no deadline for attaching the trustee's statement. The code requires attachment within 10 business days, which is a fair reading of 'void after the expiration of 10 business days ... unless it is attached'.
- Take a chain of consents A (Jan 1), B (May 1) and C (Sep 1). The code voids C because B is less than six months before it, even though B is itself void because of A. 'Any six-month period' supports this reading.
- Two consents with the same date do not void each other in the code. P04's 'earliest dated' does not settle a tie.
- The code counts an end date exactly six months later as inside the six-month period. The words allow this reading.
- The P03 bar on applying more than once in six months is not modelled as a separate result.
-/

namespace CaliforniaLaw.LAB.S1308_9

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one written consent of the Labor Commissioner to employ a minor under a Family Code 6750 contract (P01-P04). -/
structure Case where
  /-- Date this consent was granted (P01). -/
  grantedOn : Date := {}
  /-- The date on which validity is asked about. -/
  asOf : Date := {}
  /-- Business days elapsed from the grant date to the asOf date (P01). -/
  businessDaysSinceGrant : Nat := 0
  /-- A true and correct copy of the trustee's statement evidencing a Coogan Trust Account for the minor was attached to the consent within 10 business days of the grant (P01). -/
  attachedWithinTenBusinessDays : Bool := false
  /-- Grant dates of other written consents issued for the same minor under such a contract (P03, P04). -/
  otherConsentDatesSameMinor : List Date := []
  deriving DecidableEq, Repr

/-- Number of days in a month of a year (helper). -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then
    (if (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

-- P02/P04 "six-month period": the same day of the month six months later, clamped to the
-- end of a shorter month. The period is read as running through that day, inclusive.
/-- Date six months after d (helper). -/
def addSixMonths (d : Date) : Date :=
  let m := d.month + 6
  let y := if m > 12 then d.year + 1 else d.year
  let m' := if m > 12 then m - 12 else m
  { year := y, month := m', day := Nat.min d.day (daysInMonth y m') }

/-- a is on or before b (helper). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day))))

/-- a is strictly before b (helper). -/
def dateLt (a b : Date) : Bool := !dateLe b a

/-- True if the consent is valid on the asOf date: not void for lack of the attached trustee's statement after 10 business days (P01); within six months of the grant if attached (P02); and not void as a later consent issued within six months of an earlier one for the same minor (P04). Does NOT cover whether the Commissioner should have granted it or penalties for applying twice (P03). -/
-- P01: "that consent shall be void after the expiration of 10 business days from the date written
-- consent was granted, unless it is attached to a true and correct copy of the trustee's statement
-- evidencing the establishment on behalf of the minor of a 'Coogan Trust Account'..."
-- P02: "If the written consent is attached to a true and correct copy of that trustee's statement,
-- the written consent shall be valid for a six-month period."
-- P04: "If written consent is issued by the Labor Commissioner for the employment of the same minor
-- more than once within any six-month period, the earliest dated written consent shall be valid and
-- any other written consent issued during that six-month period shall be void."
-- Readings: not attached -> valid through business day 10 and void after; attached -> valid through
-- six months after grant; before the grant date -> not valid. A consent is void under P04 if any
-- other consent for the same minor has an earlier date and this one falls within six months of it
-- (whether or not that other one is itself void). Same-date consents do not void each other.
def consentValid (c : Case) : Bool :=
  let started := dateLe c.grantedOn c.asOf
  let withinTerm :=
    if c.attachedWithinTenBusinessDays then dateLe c.asOf (addSixMonths c.grantedOn)
    else decide (c.businessDaysSinceGrant ≤ 10)
  let voidedByEarlier := c.otherConsentDatesSameMinor.any
    (fun d => dateLt d c.grantedOn && dateLe c.grantedOn (addSixMonths d))
  started && withinTerm && !voidedByEarlier

#guard addSixMonths { year := 2024, month := 8, day := 31 } = { year := 2025, month := 2, day := 28 }
#guard addSixMonths { year := 2024, month := 1, day := 15 } = { year := 2024, month := 7, day := 15 }
-- not attached: exactly 10 business days is still valid, 11 is void
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 1, day := 29 }, businessDaysSinceGrant := 10 } = true
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 1, day := 30 }, businessDaysSinceGrant := 11 } = false
-- attached: valid through six months, void the day after
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 7, day := 15 }, businessDaysSinceGrant := 130,attachedWithinTenBusinessDays := true } = true
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 7, day := 16 }, businessDaysSinceGrant := 131,attachedWithinTenBusinessDays := true } = false
-- attached, early in the period
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 3, day := 1 }, businessDaysSinceGrant := 32,attachedWithinTenBusinessDays := true } = true
-- an earlier consent within six months voids this one
#guard consentValid { grantedOn := { year := 2024, month := 4, day := 1 },asOf := { year := 2024, month := 4, day := 2 }, businessDaysSinceGrant := 1,attachedWithinTenBusinessDays := true,otherConsentDatesSameMinor := [{ year := 2024, month := 1, day := 15 }] } = false
-- earlier consent exactly six months before: still inside the period (inclusive reading)
#guard consentValid { grantedOn := { year := 2024, month := 7, day := 15 },asOf := { year := 2024, month := 7, day := 16 }, businessDaysSinceGrant := 1,attachedWithinTenBusinessDays := true,otherConsentDatesSameMinor := [{ year := 2024, month := 1, day := 15 }] } = false
-- one day later is outside the period
#guard consentValid { grantedOn := { year := 2024, month := 7, day := 16 },asOf := { year := 2024, month := 7, day := 17 }, businessDaysSinceGrant := 1,attachedWithinTenBusinessDays := true,otherConsentDatesSameMinor := [{ year := 2024, month := 1, day := 15 }] } = true
-- the earliest consent stays valid even though a later one exists
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 4, day := 2 }, businessDaysSinceGrant := 50,attachedWithinTenBusinessDays := true,otherConsentDatesSameMinor := [{ year := 2024, month := 4, day := 1 }] } = true
-- asked before the grant date
#guard consentValid { grantedOn := { year := 2024, month := 1, day := 15 },asOf := { year := 2024, month := 1, day := 14 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no trust statement, 7 business days (P01): within 10 business days the consent is not yet void
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 24⟩, businessDaysSinceGrant := 7, attachedWithinTenBusinessDays := false } == true)

-- no trust statement, 9 business days (P01): one under the 10 business day limit
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 26⟩, businessDaysSinceGrant := 9, attachedWithinTenBusinessDays := false } == true)

-- no trust statement, 11 business days (P01): void after expiration of 10 business days without the trustee's statement
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 30⟩, businessDaysSinceGrant := 11, attachedWithinTenBusinessDays := false } == false)

-- no trust statement, 15 business days (P01): well past 10 business days, void
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 2, 5⟩, businessDaysSinceGrant := 15, attachedWithinTenBusinessDays := false } == false)

-- no trust statement, same day (P01): on the grant date the consent is not void
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 15⟩, businessDaysSinceGrant := 0, attachedWithinTenBusinessDays := false } == true)

-- attached, 2 business days (P01 P02): attached consent valid for six months
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 17⟩, businessDaysSinceGrant := 2, attachedWithinTenBusinessDays := true } == true)

-- attached, two months later (P01 P02): attached: valid beyond 10 business days, within six months
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 3, 15⟩, businessDaysSinceGrant := 44, attachedWithinTenBusinessDays := true } == true)

-- attached, just under six months (P02): still inside the six-month period
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 7, 10⟩, businessDaysSinceGrant := 125, attachedWithinTenBusinessDays := true } == true)

-- attached, just over six months (P02): valid only for a six-month period
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 7, 22⟩, businessDaysSinceGrant := 133, attachedWithinTenBusinessDays := true } == false)

-- attached, one year later (P02): past six months
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2025, 1, 15⟩, businessDaysSinceGrant := 260, attachedWithinTenBusinessDays := true } == false)

-- later consent within six months of earlier one (P02 P04): earliest dated consent valid; others in the six-month period void
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 2, 1⟩, businessDaysSinceGrant := 13, attachedWithinTenBusinessDays := true, otherConsentDatesSameMinor := [⟨2023, 12, 1⟩] } == false)

-- this is the earliest of two within six months (P02 P04): the earliest dated consent shall be valid
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 4, 1⟩, businessDaysSinceGrant := 56, attachedWithinTenBusinessDays := true, otherConsentDatesSameMinor := [⟨2024, 3, 1⟩] } == true)

-- other consent more than six months earlier (P02 P04): not issued within the same six-month period
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 2, 1⟩, businessDaysSinceGrant := 13, attachedWithinTenBusinessDays := true, otherConsentDatesSameMinor := [⟨2023, 3, 1⟩] } == true)

-- earliest but not attached, 11 business days (P01 P04): void under P01 regardless; asOf precedes the later consent
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 30⟩, businessDaysSinceGrant := 11, attachedWithinTenBusinessDays := false, otherConsentDatesSameMinor := [⟨2024, 3, 1⟩] } == false)

-- later consent, not attached, 5 business days (P01 P04): void as a later consent within six months of an earlier one
#guard (consentValid { grantedOn := ⟨2024, 1, 15⟩, asOf := ⟨2024, 1, 22⟩, businessDaysSinceGrant := 5, attachedWithinTenBusinessDays := false, otherConsentDatesSameMinor := [⟨2023, 12, 1⟩] } == false)

end CaliforniaLaw.LAB.S1308_9
