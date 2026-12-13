/-!
# Code of Civil Procedure § 396

Status: **passed**

## The law

Stats. 2008, Ch. 56, Sec. 2 (SB 1182, 2007-08 session). In force from 2009-01-01.

**P01** (a) No appeal or petition filed in the superior court shall be dismissed solely because the appeal or petition was not filed in the proper state court.

**P02** (b) If the superior court lacks jurisdiction of an appeal or petition, and a court of appeal or the Supreme Court would have jurisdiction, the appeal or petition shall be transferred to the court having jurisdiction upon terms as to costs or otherwise as may be just, and proceeded with as if regularly filed in the court having
jurisdiction.
-/

/-!
## Choices made where the text is open

- If the superior court lacks jurisdiction and no court of appeal or Supreme Court would have it, the section is silent. I return `stays` (it is not transferred). Is that right, or should the court dismiss on other grounds?
- "upon terms as to costs or otherwise as may be just" is left to the court. It is not modelled.
- P01 bars dismissal "solely" for wrong court. I model it as true whenever the matter was filed in superior court, whether or not it was filed in the proper court. Confirm.
- Superior court lacks jurisdiction and neither a court of appeal nor the Supreme Court would have it: (b) does not apply, and (a) only bars dismissal "solely" for wrong court, so whether it "stays" is not settled by the words. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- When the superior court lacks jurisdiction and no higher court would have it, the section does not say what happens. The code returns 'stays', which only reflects P01's bar on dismissal solely for being filed in the wrong court.
- Dismissal on other grounds is outside the model. P01 bars only a dismissal made 'solely' because of the wrong court.
-/

namespace CaliforniaLaw.CCP.S396

/-- What happens to an appeal or petition filed in superior court (P01-P02). -/
inductive Disposition where
  /-- Not covered by this section (not filed in superior court). -/
  | notCovered
  /-- Stays in the superior court; it may not be dismissed solely for being in the wrong state court. -/
  | stays
  /-- Must be transferred to the court of appeal or Supreme Court having jurisdiction, on just terms as to costs, and proceeded with as if regularly filed there. -/
  | transfer
  deriving DecidableEq, Repr

/-- Facts about an appeal or petition (P01-P02). -/
structure Case where
  /-- The appeal or petition was filed in the superior court (P01). -/
  filedInSuperiorCourt : Bool := true
  /-- It was filed in the proper state court (P01). -/
  filedInProperCourt : Bool := false
  /-- The superior court lacks jurisdiction of it (P02). -/
  superiorLacksJurisdiction : Bool := false
  /-- A court of appeal or the Supreme Court would have jurisdiction (P02). -/
  higherCourtHasJurisdiction : Bool := false
  deriving DecidableEq, Repr

-- P02: "If the superior court lacks jurisdiction of an appeal or petition, and a court of
-- appeal or the Supreme Court would have jurisdiction, the appeal or petition shall be
-- transferred to the court having jurisdiction ..."
-- P01: "No appeal or petition filed in the superior court shall be dismissed solely because
-- the appeal or petition was not filed in the proper state court." (so otherwise it stays)
-- Reading: if the superior court lacks jurisdiction but no higher court has it, the section
-- does not say; plainest reading is "stays" (listed in the open points above).
/-- Disposition under the section: transfer if superior court lacks jurisdiction and a court of appeal or Supreme Court would have it (P02); stays otherwise if filed in superior court; notCovered if not filed there. Does NOT cover dismissal on other grounds or the terms of costs. -/
def disposition (c : Case) : Disposition :=
  if !c.filedInSuperiorCourt then Disposition.notCovered
  else if c.superiorLacksJurisdiction && c.higherCourtHasJurisdiction then Disposition.transfer
  else Disposition.stays

-- P01: "No appeal or petition filed in the superior court shall be dismissed solely because
-- the appeal or petition was not filed in the proper state court."
-- Barred whenever it was filed in the superior court (as the header describes).
/-- True if the section forbids dismissing it solely because it was not filed in the proper state court (P01): filed in superior court. -/
def dismissalSolelyForWrongCourtBarred (c : Case) : Bool :=
  c.filedInSuperiorCourt

#guard disposition ({} : Case) == Disposition.stays
#guard disposition ({ filedInSuperiorCourt := false } : Case) == Disposition.notCovered
#guard disposition ({ superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true } : Case) == Disposition.transfer
#guard disposition ({ superiorLacksJurisdiction := true } : Case) == Disposition.stays
#guard disposition ({ higherCourtHasJurisdiction := true } : Case) == Disposition.stays
#guard disposition ({ filedInSuperiorCourt := false, superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true } : Case) == Disposition.notCovered
#guard dismissalSolelyForWrongCourtBarred ({} : Case) == true
#guard dismissalSolelyForWrongCourtBarred ({ filedInSuperiorCourt := false } : Case) == false
#guard dismissalSolelyForWrongCourtBarred ({ filedInProperCourt := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- wrong court, superior has jurisdiction (P01): not dismissed solely for wrong court; no transfer condition met
#guard (decide (disposition {} = Disposition.stays))

-- superior lacks, higher court has jurisdiction (P02): shall be transferred to the court having jurisdiction
#guard (decide (disposition {superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true} = Disposition.transfer))

-- higher court has jurisdiction but superior does too (P02): transfer requires that the superior court lacks jurisdiction
#guard (decide (disposition {superiorLacksJurisdiction := false, higherCourtHasJurisdiction := true} = Disposition.stays))

-- not filed in superior court (P01 P02): section concerns appeals or petitions filed in superior court
#guard (decide (disposition {filedInSuperiorCourt := false, superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true} = Disposition.notCovered))

-- not filed in superior court, nothing else (P01): outside the section
#guard (decide (disposition {filedInSuperiorCourt := false} = Disposition.notCovered))

-- filed in proper court, superior has jurisdiction (P01): no ground for transfer
#guard (decide (disposition {filedInProperCourt := true} = Disposition.stays))

-- dismissal bar applies (P01): filed in superior court, cannot be dismissed solely for wrong court
#guard (dismissalSolelyForWrongCourtBarred {} == true)

-- dismissal bar applies when transferring (P01 P02): filed in superior court
#guard (dismissalSolelyForWrongCourtBarred {superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true} == true)

-- dismissal bar not applicable outside superior court (P01): bar covers appeals filed in the superior court
#guard (dismissalSolelyForWrongCourtBarred {filedInSuperiorCourt := false} == false)

-- dismissal bar, outside superior even with jurisdiction facts (P01): not filed in superior court
#guard (dismissalSolelyForWrongCourtBarred {filedInSuperiorCourt := false, superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true} == false)

-- dismissal bar when filed in proper court (P01): rule covers any appeal or petition filed in superior court
#guard (dismissalSolelyForWrongCourtBarred {filedInProperCourt := true} == true)

-- transfer and bar together (P01 P02): transferred rather than dismissed
#guard (decide (disposition {superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true} = Disposition.transfer) && dismissalSolelyForWrongCourtBarred {superiorLacksJurisdiction := true, higherCourtHasJurisdiction := true})

end CaliforniaLaw.CCP.S396
