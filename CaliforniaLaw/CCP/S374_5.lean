/-!
# Code of Civil Procedure § 374.5

Status: **passed**

## The law

Stats. 1998, Ch. 706, Sec. 3 (SB 326, 1997-98 session). In force from 1998-09-22.

**P01** A proceeding initiated by or brought against a minor for any of the injunctions or orders described in paragraph (1) of subdivision (b) of Section 372 or subdivision (a) of Section 374 shall be heard in the court assigned to hear those matters; except that, if the minor bringing the action or against whom the action is brought has previously been adjudged a dependent child or a ward of the juvenile court, the matter shall be heard in the juvenile court having jurisdiction over the minor.
-/

/-!
## Choices made where the text is open

- "previously adjudged a dependent child or a ward" is read as either status being enough; a person should confirm.
- Whether the juvenile court exception applies when the adjudication has ended (e.g. dependency dismissed) is not stated; the model treats "previously" as any past adjudication.
-/

/-!
## Points a checker marked as unclear or missing

- the word 'previously' (an adjudication made before this proceeding) is only in the field descriptions; no date is modelled, so the user must set the flags correctly.
-/

namespace CaliforniaLaw.CCP.S374_5

/-- Which court hears the matter. -/
inductive Venue where
  /-- The court assigned to hear such matters (P01). -/
  | assignedCourt
  /-- The juvenile court having jurisdiction over the minor (P01). -/
  | juvenileCourt
  /-- Not covered by this section. -/
  | notCovered
  deriving DecidableEq, Repr

/-- Facts about a proceeding involving a minor (P01). -/
structure Case where
  /-- The proceeding is initiated by or against a minor. -/
  involvesMinor : Bool := true
  /-- The proceeding is for an injunction or order described in Section 372(b)(1) or Section 374(a). -/
  isDescribedInjunctionOrOrder : Bool := true
  /-- The minor bringing or defending the action has previously been adjudged a dependent child of the juvenile court. -/
  previouslyDependentChild : Bool := false
  /-- The minor bringing or defending the action has previously been adjudged a ward of the juvenile court. -/
  previouslyWard : Bool := false
  deriving DecidableEq, Repr

/-- Which court must hear the proceeding. Does NOT cover the merits. -/
-- "A proceeding initiated by or brought against a minor for any of the injunctions or orders
-- described in ... shall be heard in the court assigned to hear those matters; except that, if
-- the minor ... has previously been adjudged a dependent child or a ward of the juvenile court,
-- the matter shall be heard in the juvenile court having jurisdiction over the minor."
-- The "or" between dependent child and ward is a disjunction; the exception takes priority.
def courtToHear (c : Case) : Venue :=
  if c.involvesMinor && c.isDescribedInjunctionOrOrder then
    if c.previouslyDependentChild || c.previouslyWard then Venue.juvenileCourt
    else Venue.assignedCourt
  else Venue.notCovered

#guard courtToHear {} = Venue.assignedCourt
#guard courtToHear { previouslyDependentChild := true } = Venue.juvenileCourt
#guard courtToHear { previouslyWard := true } = Venue.juvenileCourt
#guard courtToHear { previouslyDependentChild := true, previouslyWard := true } = Venue.juvenileCourt
#guard courtToHear { involvesMinor := false } = Venue.notCovered
#guard courtToHear { isDescribedInjunctionOrOrder := false } = Venue.notCovered
#guard courtToHear { isDescribedInjunctionOrOrder := false, previouslyWard := true } = Venue.notCovered
#guard courtToHear { involvesMinor := false, previouslyDependentChild := true } = Venue.notCovered

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary minor proceeding (P01): heard in court assigned to hear those matters
#guard (courtToHear {} == Venue.assignedCourt)

-- previously dependent child (P01): exception for prior dependent child
#guard (courtToHear {previouslyDependentChild := true} == Venue.juvenileCourt)

-- previously ward (P01): exception for prior ward
#guard (courtToHear {previouslyWard := true} == Venue.juvenileCourt)

-- both dependent and ward (P01): either one triggers the exception
#guard (courtToHear {previouslyDependentChild := true, previouslyWard := true} == Venue.juvenileCourt)

-- not a described injunction (P01): section covers only described injunctions or orders
#guard (courtToHear {isDescribedInjunctionOrOrder := false} == Venue.notCovered)

-- not a minor (P01): section covers proceedings by or against a minor
#guard (courtToHear {involvesMinor := false} == Venue.notCovered)

-- not a minor but ward flag (P01): section not triggered at all
#guard (courtToHear {involvesMinor := false, previouslyWard := true} == Venue.notCovered)

-- not described order but dependent (P01): exception only within the covered proceedings
#guard (courtToHear {isDescribedInjunctionOrOrder := false, previouslyDependentChild := true} == Venue.notCovered)

-- neither minor nor described (P01): outside section
#guard (courtToHear {involvesMinor := false, isDescribedInjunctionOrOrder := false} == Venue.notCovered)

-- explicit flags, no prior status (P01): general rule
#guard (courtToHear {involvesMinor := true, isDescribedInjunctionOrOrder := true, previouslyDependentChild := false, previouslyWard := false} == Venue.assignedCourt)

-- ward, not juvenile-assigned court (P01): exception displaces general rule
#guard (courtToHear {previouslyWard := true} != Venue.assignedCourt)

-- not minor, dependent and ward (P01): section not triggered
#guard (courtToHear {involvesMinor := false, previouslyDependentChild := true, previouslyWard := true} == Venue.notCovered)

end CaliforniaLaw.CCP.S374_5
