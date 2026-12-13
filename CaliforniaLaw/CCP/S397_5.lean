/-!
# Code of Civil Procedure § 397.5

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 18 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** In any proceeding under the Family Code where it appears that both petitioner and respondent have moved from the county rendering the order, the court may, when the ends of justice and the convenience of the parties would be promoted by the change, order that the proceedings be transferred to the county of residence of either party.

**P02** In any proceeding in which there is a concurrent action or proceeding under Division 17 (commencing with Section 17000) of the Family Code involving the local child support agency, the court may transfer venue under this section for any action or proceeding not subject to Division 17 (commencing with Section 17000) of the Family Code, but shall redirect any motion pursuant to this section to the court of competent jurisdiction under Section 4251 of the Family Code for change of
venue in those actions and proceedings subject to Division 17 (commencing with Section 17000) of the Family Code.

**P03** The decision on any motion redirected pursuant to the preceding sentence shall apply only to the action or proceeding under Division 17 (commencing with Section 17000) of the Family Code and shall be at the sole discretion of the court of competent jurisdiction hearing the action or proceeding pursuant to Section 4251 of the Family Code.
-/

/-!
## Choices made where the text is open

- Redirect under P02 is applied whenever there is a concurrent Division 17 proceeding and the motion concerns a proceeding subject to Division 17, even if the P01 facts (both parties moved, ends of justice) are not shown. The text says "any motion pursuant to this section" is redirected.
- A proceeding subject to Division 17 with no concurrent Division 17 proceeding flagged: the header has two separate fields; I require both for a redirect and otherwise fall back to P01.
- P01 says "may": the outcome mayTransfer only means the power exists, not that the court will exercise it.
- Whether "moved from the county" requires a move out of the county of the order or merely away from it is left to the input.
- Division 17 proceeding with a concurrent Division 17 action but where not both parties have moved: redirect anyway ("any motion") or no power under P01?
- Proceeding subject to Division 17 with no concurrent Division 17 flag set: P02 is framed only for concurrent actions.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — redirect is triggered only when there is a concurrent Division 17 proceeding AND the motion concerns the Division 17 action. A Division 17 action with no 'concurrent' proceeding falls back to P01. That fits the P02 opening words ('in which there is a concurrent action').
- P02 — the redirect is mandatory even when the P01 conditions are not met ('shall redirect any motion'). The code does this.
- P01 — the destination county (the residence of either party) is not modelled; only whether transfer is possible.
- P02 — one motion covering both Division 17 and non-Division 17 matters needs a split outcome (transfer one part, redirect the other). The single-outcome result cannot express this; the caller must evaluate each action separately.
-/

namespace CaliforniaLaw.CCP.S397_5

/-- What the court may do with a motion to transfer venue under this section. -/
inductive Outcome where
  /-- Court may order the transfer to the county of residence of either party (P01). -/
  | mayTransfer
  /-- Motion must be redirected to the court of competent jurisdiction under Family Code 4251 (P02, P03). -/
  | redirectToSection4251Court
  /-- This section gives no power to transfer. -/
  | notAvailable
  deriving DecidableEq, Repr

/-- Facts about a request to transfer a family proceeding (CCP 397.5). -/
structure Case where
  /-- P01: the proceeding is under the Family Code. -/
  familyCodeProceeding : Bool := false
  /-- P01: both petitioner and respondent have moved from the county rendering the order. -/
  bothPartiesMovedFromCounty : Bool := false
  /-- P01: the ends of justice and the convenience of the parties would be promoted by the change. -/
  endsOfJusticeAndConvenience : Bool := false
  /-- P02: there is a concurrent action or proceeding under Division 17 of the Family Code involving the local child support agency. -/
  concurrentDivision17Proceeding : Bool := false
  /-- P02: the action or proceeding the motion concerns is itself subject to Division 17 of the Family Code. -/
  thisProceedingSubjectToDivision17 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court may transfer, must redirect the motion, or has no power under this section. Does not cover how the redirected court decides (its sole discretion, P03). -/
-- "In any proceeding under the Family Code where it appears that both petitioner and respondent have
-- moved from the county rendering the order, the court may, when the ends of justice and the
-- convenience of the parties would be promoted by the change, order that the proceedings be transferred
-- to the county of residence of either party."
-- "In any proceeding in which there is a concurrent action or proceeding under Division 17 ... the
-- court may transfer venue under this section for any action or proceeding not subject to Division 17
-- ..., but shall redirect any motion pursuant to this section to the court of competent jurisdiction
-- under Section 4251 ... in those actions and proceedings subject to Division 17."
def transferOutcome (c : Case) : Outcome :=
  if c.concurrentDivision17Proceeding && c.thisProceedingSubjectToDivision17 then
    Outcome.redirectToSection4251Court
  else if c.familyCodeProceeding && c.bothPartiesMovedFromCounty && c.endsOfJusticeAndConvenience then
    Outcome.mayTransfer
  else
    Outcome.notAvailable

def ok : Case :=
  { familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true }

#guard transferOutcome ok = Outcome.mayTransfer
#guard transferOutcome { ok with familyCodeProceeding := false } = Outcome.notAvailable
#guard transferOutcome { ok with bothPartiesMovedFromCounty := false } = Outcome.notAvailable
#guard transferOutcome { ok with endsOfJusticeAndConvenience := false } = Outcome.notAvailable
#guard transferOutcome {} = Outcome.notAvailable
#guard transferOutcome { ok with concurrentDivision17Proceeding := true } = Outcome.mayTransfer
#guard transferOutcome { ok with thisProceedingSubjectToDivision17 := true } = Outcome.mayTransfer
#guard transferOutcome { ok with concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := true } = Outcome.redirectToSection4251Court
#guard transferOutcome { concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := true, familyCodeProceeding := true } = Outcome.redirectToSection4251Court

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all P01 conditions (P01): court may transfer
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true} == Outcome.mayTransfer)

-- not Family Code (P01): proceeding must be under Family Code
#guard (transferOutcome {familyCodeProceeding := false, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true} == Outcome.notAvailable)

-- only one party moved (P01): both must have moved
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := false, endsOfJusticeAndConvenience := true} == Outcome.notAvailable)

-- no justice/convenience (P01): change must promote ends of justice and convenience
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := false} == Outcome.notAvailable)

-- default (P01): nothing
#guard (transferOutcome {} == Outcome.notAvailable)

-- concurrent Div 17, this proceeding not Div 17 (P02): may transfer non-Div 17 actions
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true, concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := false} == Outcome.mayTransfer)

-- concurrent Div 17, this proceeding Div 17 (P02 P03): shall redirect
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true, concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := true} == Outcome.redirectToSection4251Court)

-- Div 17 motion, convenience not shown (P02 P03): any motion redirected; 4251 court decides at sole discretion
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := false, concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := true} == Outcome.redirectToSection4251Court)

-- concurrent, non-Div 17, no convenience (P01 P02): P01 conditions not met
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := false, concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := false} == Outcome.notAvailable)

-- concurrent, non-Div 17, one party moved (P01 P02): P01 conditions not met
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := false, endsOfJusticeAndConvenience := true, concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := false} == Outcome.notAvailable)

-- Div 17 motion is not a plain transfer (P02): must redirect instead
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true, concurrentDivision17Proceeding := true, thisProceedingSubjectToDivision17 := true} != Outcome.mayTransfer)

-- no concurrent, all P01 (P01): P01
#guard (transferOutcome {familyCodeProceeding := true, bothPartiesMovedFromCounty := true, endsOfJusticeAndConvenience := true, concurrentDivision17Proceeding := false, thisProceedingSubjectToDivision17 := false} == Outcome.mayTransfer)

end CaliforniaLaw.CCP.S397_5
