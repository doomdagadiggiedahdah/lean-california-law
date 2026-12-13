/-!
# Vehicle Code § 22363

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Notwithstanding any speed limit that may be in effect upon the highway, the Department of Transportation in respect to state highways, or a local authority with respect to highways under its jurisdiction, may determine and declare a prima facie speed limit of 40, 35, 30, or 25 miles per hour, whichever is found most appropriate and is reasonable and safe based on the prevailing snow or ice conditions upon such highway or any portion thereof.

**P02** Signs may be placed and removed as snow or ice conditions vary.
-/

/-!
## Choices made where the text is open

- "Whichever is found most appropriate" is a finding by the authority; I take it as the input foundReasonableAndSafe and do not check it against the limit chosen.
-/

/-!
## Points a checker marked as unclear or missing

- The authority enum combines who the authority is with which highway it acts on. The authority/jurisdiction match therefore has to be decided before the case reaches the code, which is acceptable.
-/

namespace CaliforniaLaw.VEH.S22363

/-- Who is declaring the limit. -/
inductive Authority where
  /-- Department of Transportation, for a state highway (P01). -/
  | departmentOfTransportationStateHighway
  /-- A local authority, for a highway under its jurisdiction (P01). -/
  | localAuthorityOwnHighway
  /-- Anyone else, or a highway outside that authority's jurisdiction. -/
  | other
  deriving DecidableEq, Repr

/-- A proposed snow or ice prima facie speed limit. -/
structure Case where
  /-- Who declares the limit (P01). -/
  authority : Authority := Authority.other
  /-- The limit proposed, in miles per hour (P01). -/
  proposedLimitMph : Nat := 0
  /-- Snow or ice conditions are present on the highway or portion (P01). -/
  snowOrIceConditions : Bool := false
  /-- The proposed limit is found most appropriate, reasonable and safe based on those conditions (P01). A finding by the authority. -/
  foundReasonableAndSafe : Bool := false
  deriving DecidableEq, Repr

/-- True if the authority may declare the proposed limit as a prima facie speed limit under this section: a proper authority, snow or ice conditions, the finding made, and a limit of 40, 35, 30, or 25 mph. Does NOT cover signing or enforcement. -/
-- "Notwithstanding any speed limit that may be in effect upon the highway, the Department
-- of Transportation in respect to state highways, or a local authority with respect to
-- highways under its jurisdiction, may determine and declare a prima facie speed limit of
-- 40, 35, 30, or 25 miles per hour, whichever is found most appropriate and is reasonable
-- and safe based on the prevailing snow or ice conditions ..."
def mayDeclareLimit (c : Case) : Bool :=
  let properAuthority :=
    match c.authority with
    | Authority.departmentOfTransportationStateHighway => true
    | Authority.localAuthorityOwnHighway => true
    | Authority.other => false
  let allowedLimit :=
    c.proposedLimitMph == 40 || c.proposedLimitMph == 35 ||
    c.proposedLimitMph == 30 || c.proposedLimitMph == 25
  properAuthority && c.snowOrIceConditions && c.foundReasonableAndSafe && allowedLimit

#guard mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 40, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard mayDeclareLimit { authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 25, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 35, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 30, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard !mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 45, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard !mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 20, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard !mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 41, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard !mayDeclareLimit { authority := Authority.other, proposedLimitMph := 30, snowOrIceConditions := true, foundReasonableAndSafe := true }
#guard !mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 30, snowOrIceConditions := false, foundReasonableAndSafe := true }
#guard !mayDeclareLimit { authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 30, snowOrIceConditions := true, foundReasonableAndSafe := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Caltrans 40 (P01): 40 is listed
#guard (mayDeclareLimit {authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 40, snowOrIceConditions := true, foundReasonableAndSafe := true} == true)

-- local 35 (P01): 35 is listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 35, snowOrIceConditions := true, foundReasonableAndSafe := true} == true)

-- local 30 (P01): 30 is listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 30, snowOrIceConditions := true, foundReasonableAndSafe := true} == true)

-- Caltrans 25 (P01): 25 is listed
#guard (mayDeclareLimit {authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 25, snowOrIceConditions := true, foundReasonableAndSafe := true} == true)

-- 41 (P01): not listed
#guard (mayDeclareLimit {authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 41, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- 39 (P01): only 40, 35, 30, 25
#guard (mayDeclareLimit {authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 39, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- 45 (P01): not listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 45, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- 24 (P01): below 25 not listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 24, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- 26 (P01): not listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 26, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- 20 (P01): not listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 20, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- 0 (P01): not listed
#guard (mayDeclareLimit {authority := Authority.localAuthorityOwnHighway, proposedLimitMph := 0, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- other authority (P01): only Caltrans or local authority on its highways
#guard (mayDeclareLimit {authority := Authority.other, proposedLimitMph := 35, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

-- no snow or ice (P01): based on snow or ice conditions
#guard (mayDeclareLimit {authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 35, foundReasonableAndSafe := true} == false)

-- no finding (P01): must be found reasonable and safe
#guard (mayDeclareLimit {authority := Authority.departmentOfTransportationStateHighway, proposedLimitMph := 35, snowOrIceConditions := true} == false)

-- other authority, bad limit (P01): both fail
#guard (mayDeclareLimit {authority := Authority.other, proposedLimitMph := 45, snowOrIceConditions := true, foundReasonableAndSafe := true} == false)

end CaliforniaLaw.VEH.S22363
