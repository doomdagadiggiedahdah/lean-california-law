/-!
# Vehicle Code § 22511.2

Status: **passed**

## The law

Stats. 2019, Ch. 819, Sec. 2 (AB 1100, 2019-20 session). In force from 2020-01-01.

**P01** (a) A parking space served by electric vehicle supply equipment or a parking space designated as a future electric vehicle charging space shall count as at least one standard automobile parking space for the purpose of complying with any applicable minimum parking space requirements established by a local jurisdiction.

**P02** (b) An
accessible parking space with an access aisle served by electric vehicle supply equipment or an accessible parking space with an aisle designated as a future electric vehicle charging space shall count as at least two standard automobile parking spaces for the purpose of complying with any applicable minimum parking space requirements established by a local jurisdiction.

**P03** (c) This section does not modify the approval requirements for an electric
vehicle charging station pursuant to Section 65850.7 of the Government Code.

**P04** (d) The following definitions apply for purposes of this section:

**P05** (1) “Electric vehicle
supply equipment” has the same definition as that term is used in the latest published version of the California Electrical Code, that is in effect, and applies to any level or capacity of supply equipment installed specifically for the purpose of transferring energy between the premises wiring and the electric vehicle.

**P06** (2) “Electric vehicle charging space” means a space designated by a local jurisdiction for charging electric vehicles.

**P07** (3) “Local jurisdiction” means a city, including a charter city, county, or city and county.
-/

/-!
## Choices made where the text is open

- "At least" one or two spaces: the rule returns the minimum (1 or 2). A local jurisdiction may count more; that is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- for spaces with no EVSE and no future-EV designation (and accessible spaces without EV), the code returns 1; the section says nothing about such spaces, so this is outside its scope rather than wrong.
- the result is a minimum ('at least'), as the doc says; the section sets only a floor.
- whether the minimum parking requirement is one established by a 'local jurisdiction' (city, charter city, county, city and county) is not a fact; the code assumes it is.
-/

namespace CaliforniaLaw.VEH.S22511_2

/-- Facts about one parking space counted toward a local minimum parking requirement (P01-P02). -/
structure Case where
  /-- True if the space is served by electric vehicle supply equipment (P01, P05). -/
  servedByEVSE : Bool := false
  /-- True if the space is designated as a future electric vehicle charging space (P01, P06). -/
  designatedFutureEVSpace : Bool := false
  /-- True if the space is an accessible parking space with an access aisle (P02). -/
  accessibleWithAisle : Bool := false
  deriving DecidableEq, Repr

/-- The minimum number of standard automobile parking spaces this one space counts as toward a local jurisdiction's minimum parking requirement:
2 if an accessible space with aisle that is EV-served or designated future EV; 1 if another EV-served or designated future EV space;
1 otherwise (an ordinary space counts as itself). Does NOT cover Gov. Code 65850.7 approvals. -/
-- (a) "A parking space served by electric vehicle supply equipment or a parking space designated as a future
-- electric vehicle charging space shall count as at least one standard automobile parking space ..."
-- (b) "An accessible parking space with an access aisle served by electric vehicle supply equipment or an accessible
-- parking space with an aisle designated as a future electric vehicle charging space shall count as at least two ..."
def standardSpacesCounted (c : Case) : Nat :=
  if (c.servedByEVSE || c.designatedFutureEVSpace) && c.accessibleWithAisle then 2 else 1

#guard standardSpacesCounted {} == 1
#guard standardSpacesCounted { servedByEVSE := true } == 1
#guard standardSpacesCounted { designatedFutureEVSpace := true } == 1
#guard standardSpacesCounted { servedByEVSE := true, designatedFutureEVSpace := true } == 1
#guard standardSpacesCounted { accessibleWithAisle := true } == 1
#guard standardSpacesCounted { accessibleWithAisle := true, servedByEVSE := true } == 2
#guard standardSpacesCounted { accessibleWithAisle := true, designatedFutureEVSpace := true } == 2
#guard standardSpacesCounted { accessibleWithAisle := true, servedByEVSE := true, designatedFutureEVSpace := true } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary space (P01): counts as itself
#guard (standardSpacesCounted {} == 1)

-- EVSE space (P01 P05): at least one standard space
#guard (standardSpacesCounted { servedByEVSE := true } == 1)

-- future EV space (P01 P06): at least one standard space
#guard (standardSpacesCounted { designatedFutureEVSpace := true } == 1)

-- EVSE and future EV, not accessible (P01): still subdivision (a)
#guard (standardSpacesCounted { servedByEVSE := true, designatedFutureEVSpace := true } == 1)

-- accessible without EV (P02): no EV, so (b) does not apply
#guard (standardSpacesCounted { accessibleWithAisle := true } == 1)

-- accessible with EVSE (P02): at least two
#guard (standardSpacesCounted { accessibleWithAisle := true, servedByEVSE := true } == 2)

-- accessible future EV (P02): at least two
#guard (standardSpacesCounted { accessibleWithAisle := true, designatedFutureEVSpace := true } == 2)

-- accessible with both (P02): two, not added
#guard (standardSpacesCounted { accessibleWithAisle := true, servedByEVSE := true, designatedFutureEVSpace := true } == 2)

-- accessible EVSE explicit no future (P02): (b)
#guard (standardSpacesCounted { accessibleWithAisle := true, servedByEVSE := true, designatedFutureEVSpace := false } == 2)

-- accessible EVSE not one (P02): (b) gives two
#guard (standardSpacesCounted { accessibleWithAisle := true, servedByEVSE := true } != 1)

-- explicit all false (P01): ordinary
#guard (standardSpacesCounted { accessibleWithAisle := false, servedByEVSE := false, designatedFutureEVSpace := false } == 1)

-- non-accessible EVSE not two (P01): (a) only
#guard (standardSpacesCounted { accessibleWithAisle := false, servedByEVSE := true } == 1)

end CaliforniaLaw.VEH.S22511_2
