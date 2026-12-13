/-!
# Labor Code § 1132.6

Status: **passed**

## The law

Stats. 1976, Ch. 1079. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** “Strike” means any concerted act of more than 50 percent of the bargaining unit employees in a lawful refusal of such employees under applicable state or federal law to perform work or services for an employer, other than work stoppages based on conflicting union jurisdictions or work stoppages unauthorized by the proper union governing body.
-/

/-!
## Choices made where the text is open

- "More than 50 percent" is read as strictly more than half of the unit, so exactly 50 percent is not a strike.
- "Unauthorized by the proper union governing body" is read as excluding any stoppage the union body did not authorize; the header gives only an "unauthorized" flag, so a stoppage with no union involvement at all is left to the caller to flag.
- Whether the percentage is taken over all unit employees or only those at the employer struck is not stated; the unit size is taken as given.
- A bargaining unit of zero employees, or participants exceeding unit size: the percentage test has no sensible meaning.
-/

/-!
## Points a checker marked as unclear or missing

- 'more than 50 percent' is coded as 2*participants > unitSize; exactly 50% is excluded, and an empty unit (0 of 0) is not a strike. Both are correct.
- both exclusions (jurisdictional dispute, unauthorized by union) independently disqualify; this matches the 'or'.
-/

namespace CaliforniaLaw.LAB.S1132_6

/-- A work stoppage by employees of one bargaining unit (P01). -/
structure Case where
  /-- Number of employees in the bargaining unit (P01). -/
  unitSize : Nat := 0
  /-- Number of bargaining unit employees who took part in the concerted refusal to work (P01). -/
  participants : Nat := 0
  /-- The refusal was a concerted act (P01). -/
  concerted : Bool := false
  /-- The refusal to perform work or services for an employer was lawful under applicable state or federal law (P01). -/
  lawfulRefusal : Bool := false
  /-- The stoppage was based on conflicting union jurisdictions (P01). -/
  jurisdictionalDispute : Bool := false
  /-- The stoppage was unauthorized by the proper union governing body (P01). -/
  unauthorizedByUnion : Bool := false
  deriving DecidableEq, Repr

/-- True if the stoppage is a "strike" as defined in P01 (more than 50 percent of the unit, concerted, lawful, and not excluded). Does not cover legal consequences of a strike. -/
-- "'Strike' means any concerted act of more than 50 percent of the bargaining unit employees in a
-- lawful refusal of such employees under applicable state or federal law to perform work or services
-- for an employer, other than work stoppages based on conflicting union jurisdictions or work
-- stoppages unauthorized by the proper union governing body."
-- "More than 50 percent": participants / unitSize > 1/2, i.e. 2 * participants > unitSize.
-- Both exclusions apply ("or" between two excluded kinds of stoppage).
def isStrike (c : Case) : Bool :=
  Nat.blt c.unitSize (2 * c.participants)
  && c.concerted
  && c.lawfulRefusal
  && !c.jurisdictionalDispute
  && !c.unauthorizedByUnion

/-- Test helper: a qualifying strike of 51 of 100. -/
def baseStrike : Case :=
  { unitSize := 100, participants := 51, concerted := true, lawfulRefusal := true }

#guard isStrike baseStrike = true
#guard isStrike { baseStrike with participants := 50 } = false
#guard isStrike { baseStrike with participants := 49 } = false
#guard isStrike { baseStrike with participants := 100 } = true
#guard isStrike { baseStrike with unitSize := 3, participants := 2 } = true
#guard isStrike { baseStrike with unitSize := 4, participants := 2 } = false
#guard isStrike { baseStrike with concerted := false } = false
#guard isStrike { baseStrike with lawfulRefusal := false } = false
#guard isStrike { baseStrike with jurisdictionalDispute := true } = false
#guard isStrike { baseStrike with unauthorizedByUnion := true } = false
#guard isStrike {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 6 of 10, all conditions (P01): 60 percent is more than 50 percent
#guard (isStrike {unitSize := 10, participants := 6, concerted := true, lawfulRefusal := true} == true)

-- exactly 5 of 10 (P01): 50 percent is not more than 50 percent
#guard (isStrike {unitSize := 10, participants := 5, concerted := true, lawfulRefusal := true} == false)

-- 4 of 10 (P01): 40 percent
#guard (isStrike {unitSize := 10, participants := 4, concerted := true, lawfulRefusal := true} == false)

-- 6 of 11 (P01): about 54.5 percent
#guard (isStrike {unitSize := 11, participants := 6, concerted := true, lawfulRefusal := true} == true)

-- 5 of 11 (P01): about 45.5 percent
#guard (isStrike {unitSize := 11, participants := 5, concerted := true, lawfulRefusal := true} == false)

-- 51 of 100 (P01): 51 percent
#guard (isStrike {unitSize := 100, participants := 51, concerted := true, lawfulRefusal := true} == true)

-- 50 of 100 (P01): exactly 50 percent
#guard (isStrike {unitSize := 100, participants := 50, concerted := true, lawfulRefusal := true} == false)

-- all of 1 (P01): 100 percent
#guard (isStrike {unitSize := 1, participants := 1, concerted := true, lawfulRefusal := true} == true)

-- not concerted (P01): must be a concerted act
#guard (isStrike {unitSize := 10, participants := 8, concerted := false, lawfulRefusal := true} == false)

-- not lawful (P01): must be a lawful refusal
#guard (isStrike {unitSize := 10, participants := 8, concerted := true, lawfulRefusal := false} == false)

-- jurisdictional dispute (P01): stoppages based on conflicting union jurisdictions excluded
#guard (isStrike {unitSize := 10, participants := 8, concerted := true, lawfulRefusal := true, jurisdictionalDispute := true} == false)

-- unauthorized by union (P01): stoppages unauthorized by proper union governing body excluded
#guard (isStrike {unitSize := 10, participants := 8, concerted := true, lawfulRefusal := true, unauthorizedByUnion := true} == false)

-- both exclusions (P01): excluded
#guard (isStrike {unitSize := 10, participants := 8, concerted := true, lawfulRefusal := true, jurisdictionalDispute := true, unauthorizedByUnion := true} == false)

-- exclusion and 50 percent (P01): fails on both counts
#guard (isStrike {unitSize := 10, participants := 5, concerted := true, lawfulRefusal := true, unauthorizedByUnion := true} == false)

-- 10 of 10 (P01): 100 percent
#guard (isStrike {unitSize := 10, participants := 10, concerted := true, lawfulRefusal := true} == true)

end CaliforniaLaw.LAB.S1132_6
