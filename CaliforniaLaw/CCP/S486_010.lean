/-!
# Code of Civil Procedure § 486.010

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) At the time of applying for a right to attach order under Chapter 4 (commencing with Section 484.010), the plaintiff may apply pursuant to this chapter for a temporary protective order by filing an application for the order with the court in which the action is brought.

**P02** (b) The application shall state what relief is requested and shall be supported by an affidavit, which may be based on information and belief, showing that the plaintiff would suffer great or irreparable injury (within the meaning of Section 485.010) if the temporary protective order were not
issued.
-/

/-!
## Choices made where the text is open

- "Great or irreparable injury" is decided under Section 485.010; it is taken as a single yes/no from the facts.
- "May apply" in (a) is read as permission only; the timing and filing facts are treated as conditions of a compliant application.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says the plaintiff 'may apply'. The code treats timing and forum as conditions for the application to comply. That's a fair reading of 'at the time of applying ... by filing ... with the court in which the action is brought'.
-/

namespace CaliforniaLaw.CCP.S486_010

/-- Facts about an application for a temporary protective order (CCP 486.010). -/
structure Case where
  /-- P01: the application is made at the time of applying for a right to attach order. -/
  madeWithRightToAttachApplication : Bool := false
  /-- P01: the application is filed with the court in which the action is brought. -/
  filedInCourtOfAction : Bool := false
  /-- P02: the application states what relief is requested. -/
  statesReliefRequested : Bool := false
  /-- P02: the application is supported by an affidavit (may be on information and belief). -/
  hasAffidavit : Bool := false
  /-- P02: the affidavit shows the plaintiff would suffer great or irreparable injury within the meaning of Section 485.010 (left to that section; one yes/no). -/
  affidavitShowsGreatOrIrreparableInjury : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the application satisfies the filing requirements of subdivisions (a) and (b); 0 otherwise. Does not cover whether the court issues the order. -/
-- (a) "At the time of applying for a right to attach order ..., the plaintiff may apply ... for a
-- temporary protective order by filing an application for the order with the court in which the action
-- is brought."
-- (b) "The application shall state what relief is requested and shall be supported by an affidavit,
-- which may be based on information and belief, showing that the plaintiff would suffer great or
-- irreparable injury ... if the temporary protective order were not issued."
-- All five conditions are required.
def applicationComplies (c : Case) : Nat :=
  if c.madeWithRightToAttachApplication && c.filedInCourtOfAction && c.statesReliefRequested
      && c.hasAffidavit && c.affidavitShowsGreatOrIrreparableInjury then 1 else 0

#guard applicationComplies { madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true } = 1
#guard applicationComplies {} = 0
#guard applicationComplies { filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true } = 0
#guard applicationComplies { madeWithRightToAttachApplication := true, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true } = 0
#guard applicationComplies { madeWithRightToAttachApplication := true, filedInCourtOfAction := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true } = 0
#guard applicationComplies { madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, affidavitShowsGreatOrIrreparableInjury := true } = 0
#guard applicationComplies { madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true } = 0
#guard applicationComplies { madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, affidavitShowsGreatOrIrreparableInjury := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant (P01 P02): all requirements of (a) and (b) met
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true} == 1)

-- not at time of right to attach application (P01): must apply at the time of applying for right to attach order
#guard (applicationComplies {madeWithRightToAttachApplication := false, filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true} == 0)

-- wrong court (P01): must file with court in which action is brought
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := false, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true} == 0)

-- relief not stated (P02): application shall state relief requested
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := false, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true} == 0)

-- no affidavit (P02): shall be supported by an affidavit
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := false, affidavitShowsGreatOrIrreparableInjury := true} == 0)

-- affidavit does not show injury (P02): affidavit must show great or irreparable injury
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := false} == 0)

-- nothing (P01 P02): no requirement met
#guard (applicationComplies {} == 0)

-- only affidavit pieces (P02): other requirements missing
#guard (applicationComplies {hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true} == 0)

-- only subdivision (a) (P01): subdivision (b) not met
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := true} == 0)

-- no affidavit and no injury (P02): no supporting affidavit
#guard (applicationComplies {madeWithRightToAttachApplication := true, filedInCourtOfAction := true, statesReliefRequested := true} == 0)

-- no relief, wrong court (P01 P02): two requirements missing
#guard (applicationComplies {madeWithRightToAttachApplication := true, hasAffidavit := true, affidavitShowsGreatOrIrreparableInjury := true} == 0)

-- late and no injury shown (P01 P02): two requirements missing
#guard (applicationComplies {filedInCourtOfAction := true, statesReliefRequested := true, hasAffidavit := true} == 0)

end CaliforniaLaw.CCP.S486_010
