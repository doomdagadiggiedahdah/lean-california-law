/-!
# Vehicle Code § 21655.6

Status: **passed**

## The law

Stats. 1998, Ch. 653, Sec. 1 (AB 1624, 1997-98 session). In force from 1999-01-01.

**P01** (a) Whenever the Department of Transportation authorizes or permits exclusive or preferential use of highway lanes for high-occupancy vehicles on any highway located within the territory of a transportation planning agency, as defined in Section 99214 of the Public Utilities Code, or a county transportation commission, the department shall obtain the approval of the transportation planning agency or county transportation commission prior to establishing the exclusive or preferential use of the highway lanes.

**P02** (b) If the department authorizes or permits additional exclusive or preferential use of highway lanes for high-occupancy vehicles on that portion of State Highway Route 101 located within the boundaries of the City of Los Angeles, the department shall obtain the approval of the Los Angeles County Transportation Commission by at least a two-thirds majority vote of the entire membership eligible to vote prior to establishing the additional exclusion or preferential use of the highway lanes.

**P03** (c) If the department restricts or requires the restriction of the use of any lane on any federal-aid highway in the unincorporated areas of Alameda County to high-occupancy vehicles, the Metropolitan Transportation Commission shall review the use patterns of those lanes and shall determine if congestion relief is being efficiently achieved by the creation of the high-occupancy vehicle lanes.

**P04** The commission shall report its findings and recommendations in its HOV Master Plan Update for the San Francisco Bay area no later than two years after those high-occupancy vehicle lanes become operational.
-/

/-!
## Choices made where the text is open

- P02 does not say whether the Route 101 case also needs the P01 condition (within a planning agency's or commission's territory). I applied P02 whenever the department authorizes additional lanes on that portion of Route 101. A person should confirm.
- It is unclear whether the two-thirds approval in P02 replaces the simple approval in P01 or is added to it. I treated it as replacing it, since the stricter vote includes a simple approval.
- P01 says "authorizes or permits". P03 says "restricts or requires the restriction of". I treated these as different triggers, as the header does, with separate fields.
- P04 says "no later than two years after those high-occupancy vehicle lanes become operational". reportYears returns the maximum, 2, and does not track dates.
- The Los Angeles County Transportation Commission in P02 and the planning agency in P01 may be different bodies. Only the vote threshold is modelled, not who must vote.
- Additional Route 101 Los Angeles lanes when withinPlanningAgencyOrCommission is false: P02 stands alone, but the facts are inconsistent (Los Angeles is in the LA County commission's territory); left out.
- additionalLanesRoute101LosAngeles true while deptAuthorizesHovLanes is false: inconsistent facts; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is applied to additional Route 101 / City of Los Angeles HOV lanes even when the territory flag for P01 is false. The section names the LA County Transportation Commission directly, so not requiring the flag is a fair reading.
- the model does not say whether approval came before the lanes were established, does not count votes against the entire eligible membership, and does not record MTC's review/report or the date the lanes became operational. It only gives the kind of approval and the 2-year report window, which match P01, P02 and P04.
-/

namespace CaliforniaLaw.VEH.S21655_6

/-- Approval requirement. -/
inductive Approval where
  /-- No approval required by this section. -/
  | notRequired
  /-- Approval of the agency/commission required (simple approval). -/
  | required
  /-- Approval by at least a two-thirds majority vote of the entire eligible membership. -/
  | twoThirdsRequired
  deriving DecidableEq, Repr

/-- A highway lane situation. -/
structure Case where
  /-- The Department of Transportation authorizes or permits exclusive or preferential use of highway lanes for high-occupancy vehicles (P01). -/
  deptAuthorizesHovLanes : Bool := false
  /-- The highway is within the territory of a transportation planning agency (PUC 99214) or a county transportation commission (P01). -/
  withinPlanningAgencyOrCommission : Bool := false
  /-- The lanes are additional HOV lanes on the portion of State Highway Route 101 within the City of Los Angeles (P02). -/
  additionalLanesRoute101LosAngeles : Bool := false
  /-- The department restricts a lane on a federal-aid highway in unincorporated Alameda County to high-occupancy vehicles (P03). -/
  restrictsLaneAlamedaFederalAid : Bool := false
  deriving DecidableEq, Repr

/-- What approval the department must get before establishing the lanes (P01, P02). Route 101 Los Angeles additional lanes require the Los Angeles County Transportation Commission by two-thirds of entire eligible membership. -/
/- P01: "Whenever the Department of Transportation authorizes or permits exclusive or preferential
   use of highway lanes for high-occupancy vehicles on any highway located within the territory of
   a transportation planning agency ... or a county transportation commission, the department shall
   obtain the approval of the transportation planning agency or county transportation commission
   prior to establishing ..."
   P02: "If the department authorizes or permits additional exclusive or preferential use of
   highway lanes for high-occupancy vehicles on that portion of State Highway Route 101 located
   within the boundaries of the City of Los Angeles, the department shall obtain the approval of
   the Los Angeles County Transportation Commission by at least a two-thirds majority vote of the
   entire membership eligible to vote ..."
   Reading: P02 is the stricter special case and does not need the P01 territory flag. -/
def requiredApproval (c : Case) : Approval :=
  if c.deptAuthorizesHovLanes && c.additionalLanesRoute101LosAngeles then Approval.twoThirdsRequired
  else if c.deptAuthorizesHovLanes && c.withinPlanningAgencyOrCommission then Approval.required
  else Approval.notRequired

/-- Maximum number of years after the HOV lanes become operational by which the Metropolitan Transportation Commission must report its findings and recommendations in its HOV Master Plan Update (P03, P04). 0 if no such duty applies. -/
/- P03: "If the department restricts or requires the restriction of the use of any lane on any
   federal-aid highway in the unincorporated areas of Alameda County to high-occupancy vehicles,
   the Metropolitan Transportation Commission shall review the use patterns ..."
   P04: "The commission shall report its findings and recommendations in its HOV Master Plan Update
   for the San Francisco Bay area no later than two years after those high-occupancy vehicle lanes
   become operational." -/
def reportYears (c : Case) : Nat :=
  if c.restrictsLaneAlamedaFederalAid then 2 else 0

#guard requiredApproval ({} : Case) = Approval.notRequired
#guard requiredApproval ({ deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true } : Case) = Approval.required
#guard requiredApproval ({ withinPlanningAgencyOrCommission := true } : Case) = Approval.notRequired
#guard requiredApproval ({ deptAuthorizesHovLanes := true } : Case) = Approval.notRequired
#guard requiredApproval ({ deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true, additionalLanesRoute101LosAngeles := true } : Case) = Approval.twoThirdsRequired
#guard requiredApproval ({ deptAuthorizesHovLanes := true, additionalLanesRoute101LosAngeles := true } : Case) = Approval.twoThirdsRequired
#guard requiredApproval ({ additionalLanesRoute101LosAngeles := true } : Case) = Approval.notRequired
#guard reportYears ({ restrictsLaneAlamedaFederalAid := true } : Case) = 2
#guard reportYears ({} : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- HOV lanes in planning agency territory (P01): P01 requires approval of the agency or commission
#guard (requiredApproval {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true} == Approval.required)

-- HOV lanes outside any agency territory (P01): P01 only applies within the territory of an agency or commission
#guard (requiredApproval {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := false} == Approval.notRequired)

-- nothing authorized (P01): no authorization, no approval duty
#guard (requiredApproval {} == Approval.notRequired)

-- within territory but no HOV authorization (P01): the duty is triggered only when the department authorizes HOV lanes
#guard (requiredApproval {withinPlanningAgencyOrCommission := true} == Approval.notRequired)

-- additional lanes on Route 101 in Los Angeles (P01 P02): P02 requires a two-thirds vote of the entire eligible membership
#guard (requiredApproval {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true, additionalLanesRoute101LosAngeles := true} == Approval.twoThirdsRequired)

-- Alameda lane approval still simple (P01 P03): P03 adds no approval rule; P01 governs
#guard (requiredApproval {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true, restrictsLaneAlamedaFederalAid := true} == Approval.required)

-- Alameda restriction report deadline (P03 P04): report no later than two years after lanes become operational
#guard (reportYears {restrictsLaneAlamedaFederalAid := true} == 2)

-- Alameda restriction with authorization in territory (P03 P04): two years after operational
#guard (reportYears {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true, restrictsLaneAlamedaFederalAid := true} == 2)

-- no Alameda restriction no report (P03 P04): no duty to report
#guard (reportYears {} == 0)

-- HOV lanes in territory but not Alameda (P01 P04): reporting duty only for Alameda federal-aid lanes
#guard (reportYears {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true} == 0)

-- Route 101 Los Angeles no report (P02 P04): reporting duty only for Alameda lanes
#guard (reportYears {deptAuthorizesHovLanes := true, withinPlanningAgencyOrCommission := true, additionalLanesRoute101LosAngeles := true} == 0)

-- Alameda only, no approval from P01 without territory flag (P01 P03): P01 needs the territory condition; P03 adds no approval
#guard (requiredApproval {deptAuthorizesHovLanes := true, restrictsLaneAlamedaFederalAid := true} == Approval.notRequired)

end CaliforniaLaw.VEH.S21655_6
