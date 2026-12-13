/-!
# Code of Civil Procedure § 405.7

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** Whenever an action is commenced to declare a building uninhabitable, the plaintiff public agency, at the time of filing the complaint, shall record in the office of the recorder of the county in which the building is situated, a notice of the pendency of the action, containing the names of the parties and a description of the real property upon which the building affected by the action is situated.
-/

/-!
## Choices made where the text is open

- noticeComplies checks only time, place and contents; it does not also require that the duty to record applies (declaring action by a public agency). Confirm.
- "At the time of filing" is taken as a yes/no fact supplied by the caller; the text does not say whether a same-day recording after filing counts.
- Whether `noticeComplies` should be 1 for a fully formed notice when no notice was required (private plaintiff or other action).
-/

namespace CaliforniaLaw.CCP.S405_7

/-- An action about an uninhabitable building (CCP-405.7). -/
structure Case where
  /-- The action is commenced to declare a building uninhabitable (P01). -/
  declaresBuildingUninhabitable : Bool := false
  /-- The plaintiff is a public agency (P01). -/
  plaintiffIsPublicAgency : Bool := false
  /-- A notice of pendency was recorded at the time of filing the complaint (P01). -/
  recordedAtFiling : Bool := false
  /-- It was recorded in the recorder's office of the county where the building is situated (P01). -/
  recordedInBuildingCounty : Bool := false
  /-- The notice contains the names of the parties (P01). -/
  noticeHasPartyNames : Bool := false
  /-- The notice contains a description of the real property on which the building sits (P01). -/
  noticeHasPropertyDescription : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the plaintiff must record a notice of pendency of action, else 0. Does not cover effects of failing to record. -/
-- "Whenever an action is commenced to declare a building uninhabitable, the plaintiff
-- public agency, at the time of filing the complaint, shall record ... a notice of the
-- pendency of the action"
def mustRecordNotice (c : Case) : Nat :=
  if c.declaresBuildingUninhabitable && c.plaintiffIsPublicAgency then 1 else 0

/-- 1 if the notice recorded meets all of P01's requirements (time, place, contents), else 0. -/
-- "...at the time of filing the complaint, shall record in the office of the recorder
-- of the county in which the building is situated, a notice ... containing the names of
-- the parties and a description of the real property ..."
-- Only time, place and contents are checked here (not whether the duty applies).
def noticeComplies (c : Case) : Nat :=
  if c.recordedAtFiling && c.recordedInBuildingCounty
      && c.noticeHasPartyNames && c.noticeHasPropertyDescription then 1 else 0

#guard mustRecordNotice { declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true } == 1
#guard mustRecordNotice { declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := false } == 0
#guard mustRecordNotice { declaresBuildingUninhabitable := false, plaintiffIsPublicAgency := true } == 0
#guard mustRecordNotice {} == 0
#guard noticeComplies { recordedAtFiling := true, recordedInBuildingCounty := true, noticeHasPartyNames := true, noticeHasPropertyDescription := true } == 1
#guard noticeComplies { recordedAtFiling := false, recordedInBuildingCounty := true, noticeHasPartyNames := true, noticeHasPropertyDescription := true } == 0
#guard noticeComplies { recordedAtFiling := true, recordedInBuildingCounty := false, noticeHasPartyNames := true, noticeHasPropertyDescription := true } == 0
#guard noticeComplies { recordedAtFiling := true, recordedInBuildingCounty := true, noticeHasPartyNames := false, noticeHasPropertyDescription := true } == 0
#guard noticeComplies { recordedAtFiling := true, recordedInBuildingCounty := true, noticeHasPartyNames := true, noticeHasPropertyDescription := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public agency uninhabitability action (P01): plaintiff public agency must record
#guard (mustRecordNotice {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true} == 1)

-- private plaintiff (P01): duty is on a plaintiff public agency
#guard (mustRecordNotice {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := false} == 0)

-- other action (P01): only actions to declare a building uninhabitable
#guard (mustRecordNotice {declaresBuildingUninhabitable := false, plaintiffIsPublicAgency := true} == 0)

-- neither (P01): no condition met
#guard (mustRecordNotice {} == 0)

-- duty even when notice missing (P01): duty does not depend on what was done
#guard (mustRecordNotice {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := false} == 1)

-- fully compliant notice (P01): time, place, and contents all met
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := true, recordedInBuildingCounty := true, noticeHasPartyNames := true, noticeHasPropertyDescription := true} == 1)

-- not recorded at filing (P01): must record at time of filing
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := false, recordedInBuildingCounty := true, noticeHasPartyNames := true, noticeHasPropertyDescription := true} == 0)

-- wrong county (P01): must record in the county where the building is
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := true, recordedInBuildingCounty := false, noticeHasPartyNames := true, noticeHasPropertyDescription := true} == 0)

-- no party names (P01): must contain party names
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := true, recordedInBuildingCounty := true, noticeHasPartyNames := false, noticeHasPropertyDescription := true} == 0)

-- no property description (P01): must describe the real property
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := true, recordedInBuildingCounty := true, noticeHasPartyNames := true, noticeHasPropertyDescription := false} == 0)

-- nothing done (P01): no requirement met
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true} == 0)

-- contents only, wrong time and place (P01): time and place missing
#guard (noticeComplies {declaresBuildingUninhabitable := true, plaintiffIsPublicAgency := true, recordedAtFiling := false, recordedInBuildingCounty := false, noticeHasPartyNames := true, noticeHasPropertyDescription := true} == 0)

end CaliforniaLaw.CCP.S405_7
