/-!
# Civil Code § 1916

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When a rate of interest is prescribed by a law or contract, without specifying the period of time by which such rate is to be calculated, it is to be deemed an annual rate.
-/

namespace CaliforniaLaw.CIV.S1916

/-- Period of time by which an interest rate is calculated (P01). -/
inductive RatePeriod where
  | day
  | week
  | month
  | year
  deriving DecidableEq, Repr

/-- Facts about an interest rate prescribed by a law or contract. -/
structure Case where
  /-- The period by which the law or contract specifies the rate is calculated, or none if the law or contract does not specify (P01). -/
  specifiedPeriod : Option RatePeriod := none
  deriving DecidableEq, Repr

/-- The period by which the rate is deemed calculated: the specified period if any, otherwise annual.
Does NOT cover the rate's size or whether the rate is lawful. -/
/- "When a rate of interest is prescribed by a law or contract, without specifying the period of time
by which such rate is to be calculated, it is to be deemed an annual rate." -/
def deemedPeriod (c : Case) : RatePeriod :=
  match c.specifiedPeriod with
  | some p => p
  | none => RatePeriod.year

#guard deemedPeriod {} == RatePeriod.year
#guard deemedPeriod { specifiedPeriod := some RatePeriod.month } == RatePeriod.month
#guard deemedPeriod { specifiedPeriod := some RatePeriod.day } == RatePeriod.day
#guard deemedPeriod { specifiedPeriod := some RatePeriod.week } == RatePeriod.week
#guard deemedPeriod { specifiedPeriod := some RatePeriod.year } == RatePeriod.year
#guard deemedPeriod { specifiedPeriod := none } == RatePeriod.year
#guard deemedPeriod { specifiedPeriod := some RatePeriod.month } != RatePeriod.year
#guard deemedPeriod { specifiedPeriod := some RatePeriod.day } != RatePeriod.year

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no period specified, default case (P01): rate without a specified period is deemed annual
#guard (deemedPeriod {} == RatePeriod.year)

-- no period specified, explicit none (P01): unspecified period deemed annual
#guard (deemedPeriod {specifiedPeriod := none} == RatePeriod.year)

-- no period specified, anonymous constructor (P01): unspecified period deemed annual
#guard (deemedPeriod (⟨none⟩ : Case) == RatePeriod.year)

-- no period not daily (P01): unspecified is annual, not daily
#guard (deemedPeriod {specifiedPeriod := none} != RatePeriod.day)

-- no period not monthly (P01): unspecified is annual, not monthly
#guard (deemedPeriod {specifiedPeriod := none} != RatePeriod.month)

-- daily rate specified (P01): annual default only applies when no period is specified
#guard (deemedPeriod {specifiedPeriod := some RatePeriod.day} == RatePeriod.day)

-- weekly rate specified (P01): specified period kept
#guard (deemedPeriod {specifiedPeriod := some RatePeriod.week} == RatePeriod.week)

-- monthly rate specified (P01): specified period kept
#guard (deemedPeriod {specifiedPeriod := some RatePeriod.month} == RatePeriod.month)

-- annual rate specified (P01): specified annual period kept
#guard (deemedPeriod {specifiedPeriod := some RatePeriod.year} == RatePeriod.year)

-- monthly specified is not turned annual (P01): deeming only applies without specification
#guard (deemedPeriod {specifiedPeriod := some RatePeriod.month} != RatePeriod.year)

-- daily specified is not turned annual (P01): deeming only applies without specification
#guard (deemedPeriod {specifiedPeriod := some RatePeriod.day} != RatePeriod.year)

-- weekly specified is not turned annual (P01): deeming only applies without specification
#guard (decide (deemedPeriod {specifiedPeriod := some RatePeriod.week} ≠ RatePeriod.year))

end CaliforniaLaw.CIV.S1916
