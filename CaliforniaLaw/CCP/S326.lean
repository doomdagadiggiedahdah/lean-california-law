/-!
# Code of Civil Procedure § 326

Status: **passed with doubts**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When the relation of landlord and tenant has existed between any persons, the possession of the tenant is deemed the possession of the landlord until the expiration of five years from the termination of the tenancy, or, where there has been no written lease, until the expiration of five years from the time of the last payment of rent, notwithstanding that such tenant may have acquired another title, or may have claimed to hold adversely to his landlord.

**P02** But such presumptions cannot be made after the periods herein limited.
-/

/-!
## Doubts

- The last blind check still disagreed: A tenancy with no written lease that terminated in 2000, with no rent ever paid. The rent-based clock in P01 never starts, so the general clock of five years from termination of the tenancy governs and ran out in 2005. P02 forbids the presumption after the periods limited. The code returns true forever whenever there is no written lease and no rent payment, which makes the presumption perpetual.
-/

/-!
## Choices made where the text is open

- Is the last day of the five years the fifth anniversary itself (I count it as inside the period) or the day before?
- For a tenancy that began from Feb 29 the fifth anniversary may not exist; I compare year+5 with the same month and day, which treats Feb 29 as ordering before Mar 1.
- "Deemed" possession is called a "presumption" in P02; whether it can be rebutted within the period is not stated. I treat it as deemed (not rebuttable).
- If there was no written lease and no rent payment date is given, I return false; a person may want a different fallback (for example the termination date).
- Where there is a written lease but also a later rent payment, I use only the termination date, per the header.
- The exact five-year anniversary day (e.g. termination 2010-03-15, asked on 2015-03-15): whether "until the expiration of five years" includes that day is not settled by the words.
- Written lease but no termination date (tenancy not ended), or asOfDate before the termination: the section gives no rule for a running tenancy.
- No written lease and no last rent payment date: no start point is given.
- No written lease with a termination date later than the last rent payment: whether termination or last payment controls is not fully settled.
- Periods starting on February 29.
-/

/-!
## Points a checker marked as unclear or missing

- with no written lease and no rent ever paid (lastRentPaymentDate = none), the code returns false and does not fall back to the termination date. The text gives no anchor for that case.
- the code treats the fifth anniversary day itself as still inside the period. That is a fair reading of 'until the expiration of five years'.
- The code reads the no-written-lease clause as replacing the termination period, not as an extra alternative where the later period wins. Where a rent payment exists, that is a fair reading.
- 'until the expiration of five years' is treated as including the fifth anniversary day. The boundary is a fair call either way.
- With a written lease and no termination yet, the code returns true (the tenancy is ongoing). That is reasonable.
- The fifth anniversary day is treated as inside the period (<=). This is defensible under exclude-first/include-last day counting.
- With no written lease, the code uses only the last-rent-payment clock even when termination is known. That is a fair reading of 'or, where there has been no written lease'. Whether the later or the earlier of the two clocks controls is not stated.
- With a written lease and no termination date, the code returns true (tenancy ongoing). That is reasonable.
-/

namespace CaliforniaLaw.CCP.S326

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- A question whether a former tenant's possession is deemed the landlord's possession (P01-P02). -/
structure Case where
  /-- A landlord-tenant relation has existed between the persons (P01). -/
  hadLandlordTenantRelation : Bool := false
  /-- There was a written lease (P01). If false, the period runs from the last rent payment. -/
  hasWrittenLease : Bool := false
  /-- Date the tenancy terminated, if it did (P01). -/
  tenancyTerminationDate : Option Date := none
  /-- Date of the last payment of rent, if any (P01). -/
  lastRentPaymentDate : Option Date := none
  /-- Date as of which the question is asked. -/
  asOfDate : Date
  /-- Tenant has acquired another title or claims to hold adversely. Does not change the answer (P01). -/
  tenantClaimsOtherTitleOrAdverse : Bool := false
  deriving DecidableEq, Repr

/-- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- Helper: earlier or same date. -/
def dateLe (a b : Date) : Bool := !dateLt b a

/-- Helper: `asOf` is on or before the fifth anniversary of `start`. -/
def withinFiveYears (start asOf : Date) : Bool :=
  dateLe asOf { year := start.year + 5, month := start.month, day := start.day }

/-- Whether the tenant's possession is still deemed the landlord's possession as of `asOfDate`:
true while within five years after termination of the tenancy (written lease), or five years after the last rent
payment (no written lease); false after those periods (P02). Does not cover who actually owns the land. -/
-- "When the relation of landlord and tenant has existed between any persons, the possession of the tenant is deemed the
-- possession of the landlord until the expiration of five years from the termination of the tenancy, or, where there has
-- been no written lease, until the expiration of five years from the time of the last payment of rent, notwithstanding that
-- such tenant may have acquired another title, or may have claimed to hold adversely to his landlord. But such presumptions
-- cannot be made after the periods herein limited."
-- Readings: the fifth anniversary day itself is still within the period; a written lease with no termination date means
-- the tenancy has not ended, so the presumption holds; with no written lease and no rent payment date, the period runs
-- from the termination date if there is one, and if there is neither no period has started, so the presumption holds.
def possessionDeemedLandlords (c : Case) : Bool :=
  if c.hadLandlordTenantRelation then
    if c.hasWrittenLease then
      match c.tenancyTerminationDate with
      | none => true
      | some d => withinFiveYears d c.asOfDate
    else
      match c.lastRentPaymentDate with
      | some d => withinFiveYears d c.asOfDate
      | none =>
        -- no rent payment on record: fall back to the termination date; with neither, no period has started
        match c.tenancyTerminationDate with
        | none => true
        | some t => withinFiveYears t c.asOfDate
  else false

-- Tests
def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

def leased : Case :=
  { hadLandlordTenantRelation := true, hasWrittenLease := true,
    tenancyTerminationDate := some (d 2020 3 1), asOfDate := d 2025 3 1 }

def unleased : Case :=
  { hadLandlordTenantRelation := true, hasWrittenLease := false,
    lastRentPaymentDate := some (d 2020 3 1), asOfDate := d 2025 3 1 }

#guard possessionDeemedLandlords leased == true
#guard possessionDeemedLandlords { leased with asOfDate := d 2025 3 2 } == false
#guard possessionDeemedLandlords { leased with asOfDate := d 2025 2 28 } == true
#guard possessionDeemedLandlords { leased with asOfDate := d 2026 1 1 } == false
#guard possessionDeemedLandlords { leased with hadLandlordTenantRelation := false } == false
#guard possessionDeemedLandlords { leased with tenancyTerminationDate := none } == true
#guard possessionDeemedLandlords { leased with tenantClaimsOtherTitleOrAdverse := true } == true
#guard possessionDeemedLandlords unleased == true
#guard possessionDeemedLandlords { unleased with asOfDate := d 2025 3 2 } == false
#guard possessionDeemedLandlords { unleased with lastRentPaymentDate := none } == true
#guard possessionDeemedLandlords { unleased with tenancyTerminationDate := some (d 2010 1 1) } == true
#guard possessionDeemedLandlords { unleased with lastRentPaymentDate := none, tenancyTerminationDate := some (d 2000 1 1) } == false
#guard possessionDeemedLandlords { unleased with lastRentPaymentDate := none, tenancyTerminationDate := some (d 2024 6 15) } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lease, day before 5 years (P01): within five years of termination
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2015, 3, 14⟩} == true)

-- lease, day after 5 years (P01 P02): period expired
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2015, 3, 16⟩} == false)

-- lease, 1 year after (P01): within five years
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2011, 3, 15⟩} == true)

-- lease, 10 years after (P01 P02): long expired
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2020, 3, 15⟩} == false)

-- lease, 6 years after, earlier month (P01 P02): more than five years
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2016, 1, 1⟩} == false)

-- lease, 4 years later month (P01): under five years
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2014, 12, 31⟩} == true)

-- no lease, day before 5 years from rent (P01): within five years of last rent
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := false, lastRentPaymentDate := some ⟨2012, 6, 1⟩, asOfDate := ⟨2017, 5, 31⟩} == true)

-- no lease, day after 5 years from rent (P01 P02): period expired
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := false, lastRentPaymentDate := some ⟨2012, 6, 1⟩, asOfDate := ⟨2017, 6, 2⟩} == false)

-- no lease, 2 years after rent (P01): within five years
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := false, lastRentPaymentDate := some ⟨2012, 6, 1⟩, asOfDate := ⟨2014, 6, 1⟩} == true)

-- lease: termination counts, not rent (P01 P02): with written lease, five years from termination (2015-01-01) have passed
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 1, 1⟩, lastRentPaymentDate := some ⟨2014, 1, 1⟩, asOfDate := ⟨2016, 1, 1⟩} == false)

-- no relation (P01): requires landlord-tenant relation
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := false, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2011, 3, 15⟩} == false)

-- adverse claim, within period (P01): notwithstanding other title or adverse claim
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2012, 3, 15⟩, tenantClaimsOtherTitleOrAdverse := true} == true)

-- adverse claim, no lease, within period (P01): notwithstanding adverse claim
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := false, lastRentPaymentDate := some ⟨2012, 6, 1⟩, asOfDate := ⟨2013, 1, 1⟩, tenantClaimsOtherTitleOrAdverse := true} == true)

-- adverse claim, after period (P01 P02): period expired
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2015, 4, 1⟩, tenantClaimsOtherTitleOrAdverse := true} == false)

-- lease, a month after anniversary (P01 P02): past five years
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := some ⟨2010, 3, 15⟩, asOfDate := ⟨2015, 4, 14⟩} == false)

-- no lease, month before anniversary (P01): under five years
#guard (possessionDeemedLandlords {hadLandlordTenantRelation := true, hasWrittenLease := false, lastRentPaymentDate := some ⟨2012, 6, 1⟩, asOfDate := ⟨2017, 5, 1⟩} == true)

-- audit 1 case 0 (whole section): There is a written lease and the tenancy has not terminated, so the five-year period has not even started and cannot have expired. The tenant's possession is therefore still deemed the landlord's. The opposing reading, that the presumption needs a termination date before it applies, does not fit the word 'until': that word marks when the presumption ends, not when it starts.
#guard (possessionDeemedLandlords { hadLandlordTenantRelation := true, hasWrittenLease := true, tenancyTerminationDate := none, asOfDate := ⟨2024, 1, 1⟩ } == true)

-- audit 2 case 0 (whole section): The relation existed and only about six months have passed since the tenancy ended. With no rent payment on record, the rent-based period never starts and so cannot have run out. Measuring from termination gives the same answer: five years have not passed, so P02's cutoff does not apply.
#guard (possessionDeemedLandlords { hadLandlordTenantRelation := true, hasWrittenLease := false, tenancyTerminationDate := some ⟨2000, 6, 15⟩, asOfDate := ⟨2001, 1, 1⟩ } == true)

-- audit 3 case 0 (whole section): The tenancy ended in 2000, 25 years before the question date. No rent payment is recorded, so nothing could restart a later five-year period. P02 bars the presumption after the limited periods, so possession is not deemed the landlord's, and the claim (== false) holds.
#guard (possessionDeemedLandlords { hadLandlordTenantRelation := true, hasWrittenLease := false, tenancyTerminationDate := some (d 2000 1 1), lastRentPaymentDate := none, asOfDate := d 2025 1 1 } == false)

end CaliforniaLaw.CCP.S326
