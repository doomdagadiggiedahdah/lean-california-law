/-!
# Civil Code § 1942

Status: **passed**

## The law

Stats. 1979, Ch. 307. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) If within a reasonable time after written or oral notice to the landlord or his agent, as defined in subdivision (a) of Section 1962, of dilapidations rendering the premises untenantable which the landlord ought to repair, the landlord neglects to do so, the tenant may repair the same himself where the cost of such repairs does not require an expenditure more than one month’s rent of the premises and deduct the expenses of such repairs from the rent when due, or the tenant may vacate the premises, in which case the tenant shall be discharged from further payment of rent, or performance of other
conditions as of the date of vacating the premises.

**P02** This remedy shall not be available to the tenant more than twice in any 12-month period.

**P03** (b) For the purposes of this section, if a tenant acts to repair and deduct after the 30th day following notice, he is presumed to have acted after a reasonable time.

**P04** The presumption established by this subdivision is a rebuttable presumption affecting the burden of producing evidence and shall not be construed to prevent a tenant from repairing and deducting after a shorter notice if all the circumstances require shorter notice.

**P05** (c) The tenant’s remedy under subdivision (a) shall not be available if the condition was caused by the violation of Section 1929 or 1941.2.

**P06** (d) The remedy provided by this section is in addition to any other remedy provided by this chapter, the rental
agreement, or other applicable statutory or common law.
-/

/-!
## Choices made where the text is open

- The 30-day presumption is rebuttable (P04) but the header has no fact for rebuttal; I treated more than 30 days as a reasonable time. Please confirm.
- "after the 30th day" read as daysSinceNotice > 30 (day 30 itself is not enough).
- "more than one month's rent" read so that a cost exactly equal to one month's rent is allowed.
- "not available more than twice in any 12-month period" read as: two prior uses block a third. Also unclear whether repair-and-deduct and vacating count toward the same two uses (the header counts them together).
- "Reasonable time" is ultimately a fact question; I use the header's reasonableTimeElapsedOtherwise as a stand-in.
- Header may be missing a fact: whether the notice went to the landlord or an agent as defined in Section 1962 (not in this section).
- Vacating at day 31 or later with no other showing of reasonable time: the P03 presumption is stated for a tenant who "acts to repair and deduct", so whether it also covers vacating is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- The 30-day presumption in P03 refers to acts to 'repair and deduct'. The code also uses it for vacating. A reasonable time is required for both, so this is a fair extension.
- 'This remedy' in P02 is read as covering both repair-and-deduct and vacating, counted together. That is a reasonable reading.
- P04 makes the after-30-days presumption rebuttable (it affects the burden of producing evidence). The code treats more than 30 days as conclusively a reasonable time, and there is no fact for a landlord rebutting the presumption. Where the landlord shows a reasonable time had not passed despite more than 30 days, the words would deny the remedy but the code allows it.
-/

namespace CaliforniaLaw.CIV.S1942

/-- A tenant's repair-and-deduct situation under Civil Code 1942. -/
structure Case where
  /-- True if the landlord or agent received notice, written or oral (P01). -/
  noticeGiven : Bool := true
  /-- True if there are dilapidations rendering the premises untenantable (P01). -/
  untenantable : Bool := true
  /-- True if the landlord ought to repair them (P01). -/
  landlordOughtToRepair : Bool := true
  /-- Days elapsed from notice to the tenant's action (P03). -/
  daysSinceNotice : Nat := 0
  /-- True if all the circumstances require shorter notice than 30 days (P04). -/
  circumstancesRequireShorterNotice : Bool := false
  /-- True if, on the facts, a reasonable time passed for the landlord to repair even before 30 days (otherwise only the 30-day presumption applies). -/
  reasonableTimeElapsedOtherwise : Bool := false
  /-- True if the landlord neglected to repair (P01). -/
  landlordNeglected : Bool := true
  /-- Cost of repairs in cents (P01). -/
  repairCostCents : Nat := 0
  /-- One month's rent of the premises in cents (P01). -/
  monthlyRentCents : Nat := 0
  /-- Number of times the tenant already used this remedy (repair-and-deduct or vacate) in the 12 months before now (P02). -/
  usesInPast12Months : Nat := 0
  /-- True if the condition was caused by a violation of Section 1929 or 1941.2 (P05). -/
  causedByViolationOf1929Or1941_2 : Bool := false
  deriving DecidableEq, Repr

-- Helper. "if a tenant acts to repair and deduct after the 30th day following notice, he is
-- presumed to have acted after a reasonable time" (more than 30 days => reasonable); the
-- presumption "shall not be construed to prevent a tenant from repairing and deducting after a
-- shorter notice if all the circumstances require shorter notice."
-- Plainest reading: the presumption is treated as conclusive (header has no rebuttal fact).
def reasonableTime (c : Case) : Bool :=
  decide (30 < c.daysSinceNotice) || c.circumstancesRequireShorterNotice
    || c.reasonableTimeElapsedOtherwise

-- Helper. "within a reasonable time after ... notice ... of dilapidations rendering the premises
-- untenantable which the landlord ought to repair, the landlord neglects to do so"; "This remedy
-- shall not be available to the tenant more than twice in any 12-month period"; "shall not be
-- available if the condition was caused by the violation of Section 1929 or 1941.2."
-- Reading: with two prior uses in the window, a third is unavailable.
def commonConditions (c : Case) : Bool :=
  c.noticeGiven && c.untenantable && c.landlordOughtToRepair && c.landlordNeglected
    && reasonableTime c && decide (c.usesInPast12Months < 2)
    && !c.causedByViolationOf1929Or1941_2

/-- Whether the tenant may repair and deduct the cost from rent under subdivision (a). True means available. Does NOT cover the vacate option or other remedies (P06). -/
-- "the tenant may repair the same himself where the cost of such repairs does not require an
-- expenditure more than one month's rent of the premises and deduct the expenses of such repairs
-- from the rent when due" -- cost equal to one month's rent is allowed.
def mayRepairAndDeduct (c : Case) : Bool :=
  commonConditions c && decide (c.repairCostCents ≤ c.monthlyRentCents)

/-- Whether the tenant may instead vacate and be discharged from further rent (P01), subject to the same notice, neglect, twice-in-12-months and cause limits but not the cost cap. True means available. -/
-- "or the tenant may vacate the premises, in which case the tenant shall be discharged from
-- further payment of rent, or performance of other conditions as of the date of vacating"
def mayVacateAndBeDischarged (c : Case) : Bool :=
  commonConditions c

#guard mayRepairAndDeduct { daysSinceNotice := 31 } = true
#guard mayRepairAndDeduct { daysSinceNotice := 30 } = false
#guard mayRepairAndDeduct { daysSinceNotice := 29 } = false
#guard mayRepairAndDeduct { daysSinceNotice := 5, circumstancesRequireShorterNotice := true } = true
#guard mayRepairAndDeduct { daysSinceNotice := 31, repairCostCents := 100, monthlyRentCents := 100 } = true
#guard mayRepairAndDeduct { daysSinceNotice := 31, repairCostCents := 101, monthlyRentCents := 100 } = false
#guard mayVacateAndBeDischarged { daysSinceNotice := 31, repairCostCents := 101, monthlyRentCents := 100 } = true
#guard mayRepairAndDeduct { daysSinceNotice := 31, usesInPast12Months := 1 } = true
#guard mayRepairAndDeduct { daysSinceNotice := 31, usesInPast12Months := 2 } = false
#guard mayVacateAndBeDischarged { daysSinceNotice := 31, usesInPast12Months := 2 } = false
#guard mayRepairAndDeduct { daysSinceNotice := 31, causedByViolationOf1929Or1941_2 := true } = false
#guard mayRepairAndDeduct { daysSinceNotice := 31, noticeGiven := false } = false
#guard mayVacateAndBeDischarged { daysSinceNotice := 31, landlordNeglected := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 31, cost under rent (P01 P03): after the 30th day presumed reasonable
#guard (mayRepairAndDeduct {daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000} == true)

-- day 30 only (P03): not after the 30th day and no other reasonable time shown
#guard (mayRepairAndDeduct {daysSinceNotice := 30, repairCostCents := 50000, monthlyRentCents := 100000} == false)

-- day 30, circumstances require shorter notice (P04): shorter notice permitted where circumstances require
#guard (mayRepairAndDeduct {daysSinceNotice := 30, circumstancesRequireShorterNotice := true, repairCostCents := 50000, monthlyRentCents := 100000} == true)

-- day 10, reasonable time elapsed (P01): reasonable time elapsed
#guard (mayRepairAndDeduct {daysSinceNotice := 10, reasonableTimeElapsedOtherwise := true, repairCostCents := 50000, monthlyRentCents := 100000} == true)

-- cost equals one month's rent (P01): not more than one month's rent
#guard (mayRepairAndDeduct {daysSinceNotice := 31, repairCostCents := 100000, monthlyRentCents := 100000} == true)

-- cost one cent over rent (P01): more than one month's rent
#guard (mayRepairAndDeduct {daysSinceNotice := 31, repairCostCents := 100001, monthlyRentCents := 100000} == false)

-- one prior use (P02): this would be the second use
#guard (mayRepairAndDeduct {daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000, usesInPast12Months := 1} == true)

-- two prior uses (P02): not more than twice in 12 months
#guard (mayRepairAndDeduct {daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000, usesInPast12Months := 2} == false)

-- caused by 1929/1941.2 violation (P05): remedy unavailable
#guard (mayRepairAndDeduct {daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000, causedByViolationOf1929Or1941_2 := true} == false)

-- no notice (P01): notice required
#guard (mayRepairAndDeduct {noticeGiven := false, daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000} == false)

-- landlord did not neglect (P01): landlord must neglect
#guard (mayRepairAndDeduct {landlordNeglected := false, daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000} == false)

-- not untenantable (P01): dilapidations must render premises untenantable
#guard (mayRepairAndDeduct {untenantable := false, daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000} == false)

-- landlord not obliged to repair (P01): must be dilapidations landlord ought to repair
#guard (mayRepairAndDeduct {landlordOughtToRepair := false, daysSinceNotice := 31, repairCostCents := 50000, monthlyRentCents := 100000} == false)

-- vacate despite cost above rent (P01): cost cap does not apply to vacating
#guard (mayVacateAndBeDischarged {daysSinceNotice := 10, reasonableTimeElapsedOtherwise := true, repairCostCents := 200000, monthlyRentCents := 100000} == true)

-- vacate after one prior use (P01 P02): second use allowed
#guard (mayVacateAndBeDischarged {daysSinceNotice := 10, reasonableTimeElapsedOtherwise := true, repairCostCents := 50000, monthlyRentCents := 100000, usesInPast12Months := 1} == true)

-- vacate after two prior uses (P02): not more than twice in 12 months
#guard (mayVacateAndBeDischarged {daysSinceNotice := 10, reasonableTimeElapsedOtherwise := true, repairCostCents := 50000, monthlyRentCents := 100000, usesInPast12Months := 2} == false)

-- vacate, caused by violation (P05): remedy unavailable
#guard (mayVacateAndBeDischarged {daysSinceNotice := 10, reasonableTimeElapsedOtherwise := true, repairCostCents := 50000, monthlyRentCents := 100000, causedByViolationOf1929Or1941_2 := true} == false)

-- vacate, landlord did not neglect (P01): landlord must neglect
#guard (mayVacateAndBeDischarged {landlordNeglected := false, daysSinceNotice := 10, reasonableTimeElapsedOtherwise := true, repairCostCents := 50000, monthlyRentCents := 100000} == false)

-- vacate, day 30, no reasonable time (P01 P03): reasonable time has not elapsed
#guard (mayVacateAndBeDischarged {daysSinceNotice := 30, repairCostCents := 50000, monthlyRentCents := 100000} == false)

end CaliforniaLaw.CIV.S1942
