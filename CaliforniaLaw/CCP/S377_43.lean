/-!
# Code of Civil Procedure § 377.43

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** This article applies to the commencement on or after January 1, 1993, of an action or proceeding against the decedent’s personal representative or successor in interest, or to the making of a motion on or after January 1, 1993, to continue a pending action or proceeding against the decedent’s personal representative or successor in interest, regardless of whether the decedent died before, on, or after January 1, 1993.
-/

/-!
## Points a checker marked as unclear or missing

- The caller picks a single step (commencement or motion). An action commenced before 1993 and continued by a motion made in or after 1993 is covered only if the caller chooses the motion step. That is consistent with the 'or' in P01.
-/

namespace CaliforniaLaw.CCP.S377_43

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of proceeding step. -/
inductive Step where
  /-- P01: commencement of an action or proceeding. -/
  | commencement
  /-- P01: a motion to continue a pending action or proceeding. -/
  | motionToContinue
  deriving DecidableEq, Repr

/-- Facts about an action against a decedent's representative or successor (CCP 377.43). -/
structure Case where
  /-- P01: which step is in question. -/
  step : Step := Step.commencement
  /-- P01: date the action was commenced or the motion made. -/
  stepDate : Date := {}
  /-- P01: the action or proceeding is against the decedent's personal representative or successor in interest. -/
  againstRepOrSuccessor : Bool := false
  /-- P01: date of the decedent's death (does not affect the answer). -/
  deathDate : Date := {}
  deriving DecidableEq, Repr

-- Helper: the date is on or after January 1, 1993.
def onOrAfterJan1993 (d : Date) : Bool :=
  d.year > 1993 || (d.year == 1993 && (d.month > 1 || (d.month == 1 && d.day >= 1)))

/-- Whether this article applies to the action or motion (P01). Does NOT cover what damages are recoverable. -/
-- "This article applies to the commencement on or after January 1, 1993, of an action
-- or proceeding against the decedent's personal representative or successor in interest,
-- or to the making of a motion on or after January 1, 1993, to continue a pending action
-- ... regardless of whether the decedent died before, on, or after January 1, 1993."
-- Both steps use the same date test; the death date is ignored.
def articleApplies (c : Case) : Bool :=
  c.againstRepOrSuccessor &&
    (match c.step with
     | Step.commencement => onOrAfterJan1993 c.stepDate
     | Step.motionToContinue => onOrAfterJan1993 c.stepDate)

#guard articleApplies { againstRepOrSuccessor := true, stepDate := { year := 1993, month := 1, day := 1 } } = true
#guard articleApplies { againstRepOrSuccessor := true, stepDate := { year := 1992, month := 12, day := 31 } } = false
#guard articleApplies { againstRepOrSuccessor := true, stepDate := { year := 1993, month := 1, day := 2 } } = true
#guard articleApplies { againstRepOrSuccessor := true, stepDate := { year := 2020, month := 6, day := 5 } } = true
#guard articleApplies { againstRepOrSuccessor := false, stepDate := { year := 2000 } } = false
#guard articleApplies { step := Step.motionToContinue, againstRepOrSuccessor := true, stepDate := { year := 1993, month := 1, day := 1 } } = true
#guard articleApplies { step := Step.motionToContinue, againstRepOrSuccessor := true, stepDate := { year := 1992, month := 12, day := 31 } } = false
#guard articleApplies { againstRepOrSuccessor := true, stepDate := { year := 1995 }, deathDate := { year := 1990 } } = true
#guard articleApplies { againstRepOrSuccessor := true, stepDate := { year := 1995 }, deathDate := { year := 1994 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commenced exactly 1993-01-01 (P01): on or after January 1, 1993
#guard (articleApplies {step := Step.commencement, stepDate := {year := 1993, month := 1, day := 1}, againstRepOrSuccessor := true} == true)

-- commenced 1992-12-31 (P01): one day before
#guard (articleApplies {step := Step.commencement, stepDate := {year := 1992, month := 12, day := 31}, againstRepOrSuccessor := true} == false)

-- commenced 1993-01-02 (P01): one day after
#guard (articleApplies {step := Step.commencement, stepDate := {year := 1993, month := 1, day := 2}, againstRepOrSuccessor := true} == true)

-- motion made 1993-01-01 (P01): motion to continue on or after the date
#guard (articleApplies {step := Step.motionToContinue, stepDate := {year := 1993, month := 1, day := 1}, againstRepOrSuccessor := true} == true)

-- motion made 1992-12-31 (P01): before the date
#guard (articleApplies {step := Step.motionToContinue, stepDate := {year := 1992, month := 12, day := 31}, againstRepOrSuccessor := true} == false)

-- motion made 1993-01-02 (P01): after the date
#guard (articleApplies {step := Step.motionToContinue, stepDate := {year := 1993, month := 1, day := 2}, againstRepOrSuccessor := true} == true)

-- not against representative or successor (P01): article covers actions against personal representative or successor only
#guard (articleApplies {step := Step.commencement, stepDate := {year := 2000, month := 6, day := 1}, againstRepOrSuccessor := false} == false)

-- decedent died before 1993 (P01): regardless of whether decedent died before
#guard (articleApplies {step := Step.commencement, stepDate := {year := 1995, month := 3, day := 10}, againstRepOrSuccessor := true, deathDate := {year := 1990, month := 5, day := 5}} == true)

-- decedent died after 1993 (P01): regardless of death date
#guard (articleApplies {step := Step.motionToContinue, stepDate := {year := 1996, month := 3, day := 10}, againstRepOrSuccessor := true, deathDate := {year := 1994, month := 5, day := 5}} == true)

-- late year early month (P01): 1992 is before 1993
#guard (articleApplies {step := Step.commencement, stepDate := {year := 1992, month := 1, day := 1}, againstRepOrSuccessor := true} == false)

-- early month of later year (P01): after the date
#guard (articleApplies {step := Step.commencement, stepDate := {year := 1994, month := 1, day := 1}, againstRepOrSuccessor := true} == true)

-- old action against other party, death before (P01): neither condition met
#guard (articleApplies {step := Step.motionToContinue, stepDate := {year := 1992, month := 6, day := 1}, againstRepOrSuccessor := false, deathDate := {year := 1991, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S377_43
