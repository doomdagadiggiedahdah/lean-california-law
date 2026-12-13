/-!
# Vehicle Code § 23109.5

Status: **passed**

## The law

Stats. 1983, Ch. 953, Sec. 3. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** (a) In any case charging a violation of subdivision (a) of Section 23109 and where the offense occurs within five years of one or more prior offenses which resulted in conviction of violation of subdivision (a) of Section 23109, the court shall not strike any prior conviction of those offenses for purposes of sentencing in order to avoid imposing, as part of the sentence or term of probation, the minimum time of imprisonment, as provided in subdivision (f) of Section 23109, or for purposes of avoiding revocation, suspension, or restriction of the privilege to operate a motor vehicle, as provided in Section 13352 or 23109.

**P02** (b) In any case charging a violation of subdivision (a) of Section 23109, the court shall obtain a copy of the driving record of the person charged from the Department of Motor Vehicles and may obtain any records from the Department of Justice or any other source to determine if one or more prior convictions of the person for violation of subdivision (a) of Section 23109 have occurred within five years of the charged offense.
-/

/-!
## Choices made where the text is open

- P01: "within five years" is unclear at the boundary. I counted a prior exactly five years before the charged date as within the period (inclusive).
- P01: priors dated after the charged offense are not counted as "prior".
- P01: the rule counts priors whose convictions the court may not strike. The section only bars striking for two purposes (avoiding minimum imprisonment, or avoiding license revocation/suspension/restriction); I did not separate the two.
- P02: the court's duty to obtain driving records is not modelled. Whether "within five years" is measured from offense date or conviction date is also not stated; I used the header's offense date.
- Header: no fact shows the date of conviction of a prior, only the offense date.
- The enactment date is not exactly known (between 1983-01-01 and 1985-01-01), so I did not model any effective-date limit.
- A prior offense exactly five years before the charged offense to the calendar day: whether it is "within five years".
- A "prior" offense dated on or after the charged offense date: whether it counts as a prior offense.
- Leap-day dates (Feb 29) when counting five years.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says that once the charged offense is within five years of a prior 23109(a) conviction, the court shall not strike 'any prior conviction of those offenses'. This could also cover 23109(a) priors older than five years. The code counts only priors within five years, which is a fair reading.
- the five-year window includes the fifth anniversary. A prior dated Feb 29 is compared against a non-existent Feb 29 five years later, which still works under the field-wise comparison.
- the P01 bar is limited by purpose: it applies only to striking in order to avoid minimum imprisonment or license consequences. The code returns a plain count of priors that cannot be struck, with no purpose fact.
- the P02 duty to obtain the DMV driving record, and the option to obtain DOJ or other records, are not modeled.
-/

namespace CaliforniaLaw.VEH.S23109_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One earlier offense of the defendant (P01). -/
structure Prior where
  /-- Date the prior offense occurred (P01: measured against the charged offense date). -/
  offenseDate : Date := {}
  /-- True if the prior offense was a violation of subdivision (a) of Section 23109 (P01). -/
  violationOf23109a : Bool := true
  /-- True if the prior offense resulted in a conviction (P01). -/
  resultedInConviction : Bool := true
  deriving DecidableEq, Repr

/-- Facts about a case charging a violation of Vehicle Code 23109(a) (VEH 23109.5). -/
structure Case where
  /-- True if the case charges a violation of subdivision (a) of Section 23109 (P01, P02). -/
  chargesViolation23109a : Bool := true
  /-- Date the charged offense occurred (P01). -/
  chargedOffenseDate : Date := {}
  /-- All prior offenses of the person (P01, P02). -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- "where the offense occurs within five years of one or more prior offenses which resulted in conviction of violation of subdivision (a) of Section 23109".
Reading chosen: the prior is on or before the charged date, and the charged date is no later than the fifth anniversary of the prior (inclusive). -/
def countsAsPrior (charged : Date) (p : Prior) : Bool :=
  p.violationOf23109a && p.resultedInConviction
  && dateLe p.offenseDate charged
  && dateLe charged { p.offenseDate with year := p.offenseDate.year + 5 }

/-- "In any case charging a violation of subdivision (a) of Section 23109 ... the court shall not strike any prior conviction of those offenses for purposes of sentencing ..." Counts the unstrikable priors. -/
def unstrikablePriors (c : Case) : Nat :=
  if c.chargesViolation23109a then
    (c.priors.filter (countsAsPrior c.chargedOffenseDate)).length
  else 0

private def ch : Date := ⟨2020, 6, 15⟩

#guard unstrikablePriors {} = 0
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2018, 1, 1⟩ }] } = 1
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2015, 6, 15⟩ }] } = 1
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2015, 6, 14⟩ }] } = 0
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2015, 6, 16⟩ }] } = 1
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2018, 1, 1⟩, resultedInConviction := false }] } = 0
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2018, 1, 1⟩, violationOf23109a := false }] } = 0
#guard unstrikablePriors { chargesViolation23109a := false, chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2018, 1, 1⟩ }] } = 0
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2018, 1, 1⟩ }, { offenseDate := ⟨2019, 1, 1⟩ }, { offenseDate := ⟨2000, 1, 1⟩ }] } = 2
#guard unstrikablePriors { chargedOffenseDate := ch, priors := [{ offenseDate := ⟨2021, 1, 1⟩ }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no priors (P01): no prior convictions
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date)} == 0)

-- one prior 2 years before (P01): convicted 23109(a) prior within five years
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2008, 6, 15⟩ : Date)} : Prior)]} == 1)

-- prior one day inside five years (P01): within five years
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2005, 6, 16⟩ : Date)} : Prior)]} == 1)

-- prior one day outside five years (P01): more than five years
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2005, 6, 14⟩ : Date)} : Prior)]} == 0)

-- prior not convicted (P01): must have resulted in conviction
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2008, 6, 15⟩ : Date), resultedInConviction := false} : Prior)]} == 0)

-- prior not 23109(a) (P01): must be a 23109(a) conviction
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2008, 6, 15⟩ : Date), violationOf23109a := false} : Prior)]} == 0)

-- charge not 23109(a) (P01): only in cases charging 23109(a)
#guard (unstrikablePriors {chargesViolation23109a := false, chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2008, 6, 15⟩ : Date)} : Prior)]} == 0)

-- two within, one outside (P01): counts each qualifying prior
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2009, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2001, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2007, 3, 3⟩ : Date)} : Prior)]} == 2)

-- mixed qualifying and non-qualifying (P01): only the convicted 23109(a) prior counts
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2009, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2009, 2, 1⟩ : Date), resultedInConviction := false} : Prior), ({offenseDate := (⟨2008, 2, 1⟩ : Date), violationOf23109a := false} : Prior)]} == 1)

-- three within five years (P01): all three qualify
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2006, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2007, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2010, 1, 1⟩ : Date)} : Prior)]} == 3)

-- charge not 23109(a), many priors (P01): section does not apply
#guard (unstrikablePriors {chargesViolation23109a := false, chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2009, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2010, 1, 1⟩ : Date)} : Prior)]} == 0)

-- only old priors (P01): none within five years
#guard (unstrikablePriors {chargedOffenseDate := (⟨2010, 6, 15⟩ : Date), priors := [({offenseDate := (⟨2004, 1, 1⟩ : Date)} : Prior), ({offenseDate := (⟨2000, 1, 1⟩ : Date)} : Prior)]} == 0)

end CaliforniaLaw.VEH.S23109_5
