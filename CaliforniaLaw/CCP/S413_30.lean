/-!
# Code of Civil Procedure § 413.30

Status: **passed**

## The law

Stats. 2025, Ch. 403, Sec. 1 (SB 85, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) If no provision is made in this chapter or other law for the service of summons, or if a plaintiff, despite exercising reasonable diligence, has been unable to effect service of the summons by any of the methods authorized under this chapter, the court in which the action is pending
may, upon motion, direct that summons be served in a manner that is reasonably calculated to give actual notice to the party to be served, including by electronic mail or other electronic technology, and that proof of such service be made as prescribed by the court.

**P02** (2) A plaintiff seeking to establish reasonable diligence under this section shall set forth facts detailing all attempts to serve the defendant by each of the methods prescribed by statute, including facts demonstrating why each method was unsuccessful at every address or location where the defendant is likely to be found.

**P03** (b) This section does not apply in an action against a governmental entity or an agent or employee of the governmental entity who has been sued in an official or individual capacity.
-/

/-!
## Choices made where the text is open

- P02: the "facts of all attempts" showing is required only on the reasonable-diligence route, not where no provision for service exists. The text could also be read as requiring it always.
- P01: whether reasonable diligence was exercised is a court finding; it is taken as the given yes/no.
- P01: "may" leaves the court discretion; the rule only says whether the court is authorized.
- Plaintiff relies only on reasonable diligence (court finds diligence unsuccessful) but did not set forth the P02 facts detailing all attempts: whether P02 bars the order or the diligence flag already reflects that the showing was made is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- The P02 factual showing is required only on the diligence route, not the no-provision route. This matches the text: 'A plaintiff seeking to establish reasonable diligence'.
- The output is authorization, not a grant. 'May' leaves it to the court's discretion, and the code says it does not cover that.
-/

namespace CaliforniaLaw.CCP.S413_30

structure Case where
  /-- The chapter or other law makes no provision for service of summons on this defendant (P01). -/
  noProvisionForService : Bool := false
  /-- Plaintiff, despite reasonable diligence, was unable to serve by any authorized method.
      Reasonable diligence is a yes/no left to the court (P01). -/
  reasonableDiligenceUnsuccessful : Bool := false
  /-- Plaintiff set forth facts detailing all attempts by each statutory method and why each failed at every likely address (P02). -/
  factsSetForthAllAttempts : Bool := false
  /-- Plaintiff made a motion to the court where the action is pending (P01). -/
  motionMade : Bool := false
  /-- Proposed manner of service is reasonably calculated to give actual notice (e.g. electronic mail) (P01). -/
  reasonablyCalculatedActualNotice : Bool := false
  /-- Defendant is a governmental entity, or its agent or employee sued in an official or individual capacity (P03). -/
  governmentalDefendant : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court is authorized to direct service of summons in the proposed alternative manner (P01-P03).
    Does NOT cover whether the court in its discretion will grant it, or the proof of service it prescribes. -/
/- "If no provision is made in this chapter or other law for the service of summons, or if a
   plaintiff, despite exercising reasonable diligence, has been unable to effect service ... the
   court ... may, upon motion, direct that summons be served in a manner that is reasonably
   calculated to give actual notice ..."
   "A plaintiff seeking to establish reasonable diligence ... shall set forth facts detailing all
   attempts ..." (only the diligence route needs this showing, not the no-provision route).
   "This section does not apply in an action against a governmental entity ..." -/
def courtMayDirectAlternativeService (c : Case) : Bool :=
  !c.governmentalDefendant && c.motionMade && c.reasonablyCalculatedActualNotice &&
  (c.noProvisionForService || (c.reasonableDiligenceUnsuccessful && c.factsSetForthAllAttempts))

#guard courtMayDirectAlternativeService { noProvisionForService := true, motionMade := true, reasonablyCalculatedActualNotice := true } == true
#guard courtMayDirectAlternativeService { reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := true, motionMade := true, reasonablyCalculatedActualNotice := true } == true
#guard courtMayDirectAlternativeService { reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := false, motionMade := true, reasonablyCalculatedActualNotice := true } == false
#guard courtMayDirectAlternativeService { reasonableDiligenceUnsuccessful := false, factsSetForthAllAttempts := true, motionMade := true, reasonablyCalculatedActualNotice := true } == false
#guard courtMayDirectAlternativeService { noProvisionForService := true, motionMade := false, reasonablyCalculatedActualNotice := true } == false
#guard courtMayDirectAlternativeService { noProvisionForService := true, motionMade := true, reasonablyCalculatedActualNotice := false } == false
#guard courtMayDirectAlternativeService { noProvisionForService := true, motionMade := true, reasonablyCalculatedActualNotice := true, governmentalDefendant := true } == false
#guard courtMayDirectAlternativeService {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no provision for service, motion, reasonable notice (P01): first alternative trigger of (a)(1) met with motion and a manner reasonably calculated to give notice
#guard (courtMayDirectAlternativeService {noProvisionForService := true, motionMade := true, reasonablyCalculatedActualNotice := true} == true)

-- diligence failed with facts set forth (P01 P02): second trigger established with the P02 facts
#guard (courtMayDirectAlternativeService {reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := true, motionMade := true, reasonablyCalculatedActualNotice := true} == true)

-- neither trigger (P01): service provision exists and diligence did not fail
#guard (courtMayDirectAlternativeService {factsSetForthAllAttempts := true, motionMade := true, reasonablyCalculatedActualNotice := true} == false)

-- no provision but governmental defendant (P01 P03): section does not apply against governmental entity or its agent/employee
#guard (courtMayDirectAlternativeService {noProvisionForService := true, motionMade := true, reasonablyCalculatedActualNotice := true, governmentalDefendant := true} == false)

-- diligence failed but governmental defendant (P01 P02 P03): (b) exclusion
#guard (courtMayDirectAlternativeService {reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := true, motionMade := true, reasonablyCalculatedActualNotice := true, governmentalDefendant := true} == false)

-- no motion (P01): court acts only upon motion
#guard (courtMayDirectAlternativeService {noProvisionForService := true, reasonablyCalculatedActualNotice := true} == false)

-- manner not reasonably calculated (P01): manner must be reasonably calculated to give actual notice
#guard (courtMayDirectAlternativeService {noProvisionForService := true, motionMade := true} == false)

-- no provision, no diligence facts needed (P01 P02): P02 facts are only for establishing reasonable diligence
#guard (courtMayDirectAlternativeService {noProvisionForService := true, motionMade := true, reasonablyCalculatedActualNotice := true, factsSetForthAllAttempts := false} == true)

-- both triggers (P01 P02): either trigger suffices
#guard (courtMayDirectAlternativeService {noProvisionForService := true, reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := true, motionMade := true, reasonablyCalculatedActualNotice := true} == true)

-- all defaults (P01): nothing shown
#guard (courtMayDirectAlternativeService {} == false)

-- diligence failed, no motion (P01): motion required
#guard (courtMayDirectAlternativeService {reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := true, reasonablyCalculatedActualNotice := true} == false)

-- no provision plus diligence without facts (P01 P02): no-provision trigger suffices regardless of diligence facts
#guard (courtMayDirectAlternativeService {noProvisionForService := true, reasonableDiligenceUnsuccessful := true, motionMade := true, reasonablyCalculatedActualNotice := true} == true)

-- diligence failed, manner not reasonable (P01 P02): manner requirement
#guard (courtMayDirectAlternativeService {reasonableDiligenceUnsuccessful := true, factsSetForthAllAttempts := true, motionMade := true} == false)

end CaliforniaLaw.CCP.S413_30
