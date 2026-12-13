/-!
# Code of Civil Procedure § 328.5

Status: **passed**

## The law

Stats. 1994, Ch. 1083, Sec. 3 (SB 1445, 1993-94 session). In force from 1995-01-01.

**P01** If a person entitled to commence an action for the recovery of real property, or for the recovery of the possession thereof, or to make any entry or defense founded on the title to real property, or to rents or services out of the property, is, at the time the title first descends or accrues, imprisoned on a criminal charge, or in execution upon conviction of a criminal offense, for a term less than life, the time, not exceeding two years, during which imprisonment continues is not deemed any portion of the time in this chapter limited for the commencement of the
action, or the making of the entry or defense, but the action may be commenced, or entry or defense made, within the period of five years after the imprisonment ceases, or after the death of the person entitled, who dies while imprisoned; but the action shall not be commenced, or entry or defense made, after that period.
-/

/-!
## Choices made where the text is open

- "Imprisoned on a criminal charge, or in execution upon conviction ... for a term less than life": does "for a term less than life" apply to both kinds of confinement or only the conviction? I applied the life-term exclusion to both, following the header's single lifeTerm flag.
- Is "two years" exactly 730 days (as the header says), or does a leap year make it 731 days?
- Does the five-year period run in addition to, or in place of, the ordinary period? The text allows "within five years after the imprisonment ceases" as an extension; I return 5 only and do not compute the interplay.
- Whether a person imprisoned only after the title accrued is covered: the text requires imprisonment "at the time the title first descends or accrues", so I require confinement at accrual.
- Whether two years is always 730 days when a leap day falls within the imprisonment.
- Imprisoned at accrual but with zero days counted: whether the five-year window still applies.
-/

/-!
## Points a checker marked as unclear or missing

- 'not exceeding two years' is fixed at 730 days; a two-year span that includes a leap day is 731 days, so imprisonment of exactly 731 days spanning Feb 29 would arguably toll 731 days, not 730.
- How the 5-year window after imprisonment ends (or death in prison) interacts with the ordinary period is not modeled; the code reports only the 5-year figure, which matches the words.
- 'for a term less than life' is applied to imprisonment on a charge as well as on conviction, via the lifeTerm flag; this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S328_5

/-- Kind of confinement of the person entitled, at the moment the title first descended or accrued (CCP 328.5, P01). -/
inductive Confinement where
  /-- Not imprisoned at that moment. -/
  | none
  /-- Imprisoned on a criminal charge. -/
  | onCharge
  /-- Imprisoned in execution upon conviction of a criminal offense. -/
  | onConviction
  deriving DecidableEq, Repr

/-- Facts about a person entitled to sue over, enter, or defend regarding real property (CCP 328.5). -/
structure Case where
  /-- The claim is an action to recover real property or its possession, or an entry or defense founded on title to real property, or an action for rents or services out of the property (P01). -/
  isCoveredRealPropertyClaim : Bool := false
  /-- Confinement of the person at the time the title first descended or accrued (P01). -/
  confinementAtAccrual : Confinement := Confinement.none
  /-- The term of imprisonment is for life (P01); the section applies only to a term less than life. -/
  lifeTerm : Bool := false
  /-- Days of imprisonment counted ONLY from the day the title first descended or accrued until the imprisonment ceased (release) or the person died while imprisoned. Do not include any imprisonment before that day. Enter the full uncapped number; the two-year cap is applied by the function (P01). -/
  imprisonmentDays : Nat := 0
  /-- The person entitled died while imprisoned (P01). -/
  diedWhileImprisoned : Bool := false
  deriving DecidableEq, Repr

-- The section applies: covered claim, imprisoned at accrual (on a charge or in execution upon conviction),
-- "for a term less than life".
def sectionApplies (c : Case) : Bool :=
  c.isCoveredRealPropertyClaim
    && (match c.confinementAtAccrual with
        | Confinement.none => false
        | Confinement.onCharge => true
        | Confinement.onConviction => true)
    && !c.lifeTerm

/-- Number of days not counted toward the limitation period: the days of imprisonment continuing after accrual (imprisonmentDays), at most 730 (two years); 0 if the section does not apply (P01).
Does NOT cover the length of the ordinary limitation period. -/
-- "the time, not exceeding two years, during which imprisonment continues is not deemed any portion of the time
--   in this chapter limited for the commencement of the action"
-- Reading: two years = 730 days, per the header.
def tolled_days (c : Case) : Nat :=
  if sectionApplies c then Nat.min c.imprisonmentDays 730 else 0

/-- Number of years after imprisonment ceases (or after death while imprisoned) within which the action, entry, or defense may be brought: 5 if the section applies, 0 if it gives no extension (P01).
Does NOT cover the ordinary limitation period under the rest of the chapter. -/
-- "the action may be commenced, or entry or defense made, within the period of five years after the imprisonment
--   ceases, or after the death of the person entitled, who dies while imprisoned"
def years_allowed_after_imprisonment (c : Case) : Nat :=
  if sectionApplies c then 5 else 0

-- Tests
def inmate : Case :=
  { isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, imprisonmentDays := 100 }

#guard tolled_days inmate = 100
#guard tolled_days { inmate with imprisonmentDays := 730 } = 730
#guard tolled_days { inmate with imprisonmentDays := 731 } = 730
#guard tolled_days { inmate with imprisonmentDays := 729 } = 729
#guard tolled_days { inmate with imprisonmentDays := 5000 } = 730
#guard tolled_days { inmate with lifeTerm := true } = 0
#guard tolled_days { inmate with confinementAtAccrual := Confinement.none } = 0
#guard tolled_days { inmate with isCoveredRealPropertyClaim := false } = 0
#guard tolled_days { inmate with confinementAtAccrual := Confinement.onCharge } = 100
#guard years_allowed_after_imprisonment inmate = 5
#guard years_allowed_after_imprisonment { inmate with diedWhileImprisoned := true } = 5
#guard years_allowed_after_imprisonment { inmate with lifeTerm := true } = 0
#guard years_allowed_after_imprisonment { inmate with confinementAtAccrual := Confinement.none } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- charge, 100 days (P01): under two years
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onCharge, imprisonmentDays := 100} == 100)

-- exactly 730 (P01): at cap
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onCharge, imprisonmentDays := 730} == 730)

-- 731 days (P01): not exceeding two years
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onCharge, imprisonmentDays := 731} == 730)

-- 729 days (P01): under cap
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, imprisonmentDays := 729} == 729)

-- conviction, 2000 days (P01): capped
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, imprisonmentDays := 2000} == 730)

-- not imprisoned (P01): not imprisoned at accrual
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.none, imprisonmentDays := 300} == 0)

-- life term (P01): term less than life only
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, lifeTerm := true, imprisonmentDays := 300} == 0)

-- not covered claim (P01): not a real property claim
#guard (tolled_days {isCoveredRealPropertyClaim := false, confinementAtAccrual := Confinement.onCharge, imprisonmentDays := 300} == 0)

-- died while imprisoned, tolled (P01): imprisonment until death
#guard (tolled_days {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, imprisonmentDays := 400, diedWhileImprisoned := true} == 400)

-- five years, charge (P01): five years after imprisonment ceases
#guard (years_allowed_after_imprisonment {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onCharge, imprisonmentDays := 100} == 5)

-- five years, died (P01): five years after death
#guard (years_allowed_after_imprisonment {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, imprisonmentDays := 100, diedWhileImprisoned := true} == 5)

-- five years, long imprisonment (P01): still five
#guard (years_allowed_after_imprisonment {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, imprisonmentDays := 2000} == 5)

-- no years, life (P01): life term excluded
#guard (years_allowed_after_imprisonment {isCoveredRealPropertyClaim := true, confinementAtAccrual := Confinement.onConviction, lifeTerm := true, imprisonmentDays := 100} == 0)

-- no years, not imprisoned (P01): section does not apply
#guard (years_allowed_after_imprisonment {isCoveredRealPropertyClaim := true} == 0)

-- no years, not covered (P01): not a real property claim
#guard (years_allowed_after_imprisonment {confinementAtAccrual := Confinement.onCharge, imprisonmentDays := 100} == 0)

end CaliforniaLaw.CCP.S328_5
