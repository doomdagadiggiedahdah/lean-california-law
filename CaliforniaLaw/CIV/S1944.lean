/-!
# Civil Code § 1944

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A hiring of lodgings or a dwelling house for an unspecified term is presumed to have been made for such length of time as the parties adopt for the estimation of the rent.

**P02** Thus a hiring at a monthly rate of rent is presumed to be for one month.

**P03** In the absence of any agreement respecting the length of time or the rent, the hiring is presumed to be monthly.
-/

/-!
## Choices made where the text is open

- A rent period given in days is presumed to be that many days, as P01 says ("such length of time as the parties adopt"). Please confirm no other conversion (for example weekly) is wanted.
- A rent period of 0 days (RentPeriod.days 0) is meaningless; left out.
-/

/-!
## Points a checker marked as unclear or missing

- a rent period of days 0 yields a presumed term of 0 days; this is a degenerate input.
- a rent that was agreed but with no rent period adopted (e.g. a lump sum) can only be encoded as rentPeriod := none, which the code presumes monthly; P03 requires the absence of agreement on time OR rent, so this case may fall outside both P01 and P03.
- rent periods other than month or N days (e.g. a calendar year) must be approximated in days.
-/

namespace CaliforniaLaw.CIV.S1944

/-- A period the parties used to estimate the rent. -/
inductive RentPeriod where
  /-- Rent estimated by the month (P02). -/
  | month
  /-- Rent estimated by a period of this many days (P01). -/
  | days (n : Nat)
  deriving DecidableEq, Repr

/-- The presumed length of a hiring. -/
inductive PresumedTerm where
  /-- Presumed to be this many months (P02, P03). -/
  | months (n : Nat)
  /-- Presumed to be this many days (P01). -/
  | days (n : Nat)
  /-- No presumption under this section (not a lodging/dwelling hiring, or the term was specified). -/
  | none
  deriving DecidableEq, Repr

structure Case where
  /-- The hiring is of lodgings or a dwelling house (P01). -/
  isLodgingOrDwelling : Bool := true
  /-- The parties specified a term for the hiring (P01 applies only to an unspecified term). -/
  termSpecified : Bool := false
  /-- The period the parties adopted for estimating the rent, if any; `none` means no agreement as to length of time or rent (P01, P03). -/
  rentPeriod : Option RentPeriod := none
  deriving DecidableEq, Repr

/-- The length of time the hiring is presumed to have been made for. A monthly rent gives one month; no agreement
about time or rent gives one month; another rent period gives that period. Does NOT cover rebutting the presumption. -/
-- "A hiring of lodgings or a dwelling house for an unspecified term is presumed to have been made for such length
-- of time as the parties adopt for the estimation of the rent. Thus a hiring at a monthly rate of rent is presumed
-- to be for one month. In the absence of any agreement respecting the length of time or the rent, the hiring is
-- presumed to be monthly."
def presumedTerm (c : Case) : PresumedTerm :=
  if !c.isLodgingOrDwelling || c.termSpecified then PresumedTerm.none
  else
    match c.rentPeriod with
    | Option.none => PresumedTerm.months 1
    | Option.some RentPeriod.month => PresumedTerm.months 1
    | Option.some (RentPeriod.days n) => PresumedTerm.days n

#guard presumedTerm {} == PresumedTerm.months 1
#guard presumedTerm { rentPeriod := some RentPeriod.month } == PresumedTerm.months 1
#guard presumedTerm { rentPeriod := some (RentPeriod.days 7) } == PresumedTerm.days 7
#guard presumedTerm { rentPeriod := some (RentPeriod.days 0) } == PresumedTerm.days 0
#guard presumedTerm { termSpecified := true } == PresumedTerm.none
#guard presumedTerm { isLodgingOrDwelling := false } == PresumedTerm.none
#guard presumedTerm { termSpecified := true, rentPeriod := some RentPeriod.month } == PresumedTerm.none
#guard presumedTerm { isLodgingOrDwelling := false, rentPeriod := some (RentPeriod.days 14) } == PresumedTerm.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no agreement on time or rent (P03): presumed monthly
#guard (presumedTerm {} == PresumedTerm.months 1)

-- monthly rent (P02): monthly rate is one month
#guard (presumedTerm { rentPeriod := some RentPeriod.month } == PresumedTerm.months 1)

-- weekly rent (P01): length adopted for estimating rent
#guard (presumedTerm { rentPeriod := some (RentPeriod.days 7) } == PresumedTerm.days 7)

-- daily rent (P01): length adopted for estimating rent
#guard (presumedTerm { rentPeriod := some (RentPeriod.days 1) } == PresumedTerm.days 1)

-- 14-day rent (P01): length adopted for estimating rent
#guard (presumedTerm { rentPeriod := some (RentPeriod.days 14) } == PresumedTerm.days 14)

-- 30-day rent (P01): a 30-day period is a days period, not a month
#guard (presumedTerm { rentPeriod := some (RentPeriod.days 30) } == PresumedTerm.days 30)

-- 365-day rent (P01): length adopted for estimating rent
#guard (presumedTerm { rentPeriod := some (RentPeriod.days 365) } == PresumedTerm.days 365)

-- not lodging, no agreement (P01): only lodgings or dwelling houses
#guard (presumedTerm { isLodgingOrDwelling := false } == PresumedTerm.none)

-- not lodging, monthly rent (P01): only lodgings or dwelling houses
#guard (presumedTerm { isLodgingOrDwelling := false, rentPeriod := some RentPeriod.month } == PresumedTerm.none)

-- term specified (P01): only unspecified terms
#guard (presumedTerm { termSpecified := true } == PresumedTerm.none)

-- term specified, monthly rent (P01): only unspecified terms
#guard (presumedTerm { termSpecified := true, rentPeriod := some RentPeriod.month } == PresumedTerm.none)

-- term specified, weekly rent (P01): only unspecified terms
#guard (presumedTerm { termSpecified := true, rentPeriod := some (RentPeriod.days 7) } == PresumedTerm.none)

-- monthly rent not days 30 (P02): one month
#guard (presumedTerm { rentPeriod := some RentPeriod.month } != PresumedTerm.days 30)

end CaliforniaLaw.CIV.S1944
