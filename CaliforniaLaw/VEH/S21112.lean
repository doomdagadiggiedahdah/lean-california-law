/-!
# Vehicle Code § 21112

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Local authorities may by ordinance license and regulate the location of stands on streets and highways for use by taxicabs and other public carriers for hire in their respective jurisdictions.

**P02** No such ordinance shall be effective as to any state highway until approved in writing by the Department of Transportation.

**P03** Where maintenance of any state highway is delegated by such department to a city, such approval is not required.
-/

/-!
## Choices made where the text is open

- P03 says approval "is not required" when maintenance is delegated to a city; read as making the ordinance effective without approval on that highway.
- Whether an ordinance is effective on a state highway before approval for any purpose other than stand location is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- P03 names only delegation to a city. The single fact maintenanceDelegatedToCity follows that wording, so delegation to a county gets no exception.
-/

namespace CaliforniaLaw.VEH.S21112

/-- A local ordinance licensing and regulating taxicab/public-carrier stands (P01-P03). -/
structure Case where
  /-- The ordinance licenses and regulates the location of stands on streets and highways for taxicabs or other public carriers for hire, enacted by a local authority within its jurisdiction (P01). -/
  isStandLocationOrdinance : Bool := true
  /-- The street or highway in question is a state highway (P02). -/
  isStateHighway : Bool := false
  /-- The Department of Transportation approved the ordinance in writing (P02). -/
  dotApprovedInWriting : Bool := false
  /-- The Department of Transportation has delegated maintenance of that state highway to a city (P03). -/
  maintenanceDelegatedToCity : Bool := false
  deriving DecidableEq, Repr

/-- True if the ordinance is effective as to the street or highway in question under this section: it is a stand-location ordinance, and for a state highway it has written Department approval or maintenance is delegated to a city. Does not cover other validity requirements. -/
-- "No such ordinance shall be effective as to any state highway until approved in writing by the
-- Department of Transportation." "Where maintenance of any state highway is delegated by such
-- department to a city, such approval is not required."
def ordinanceEffective (c : Case) : Bool :=
  c.isStandLocationOrdinance &&
  (!c.isStateHighway || c.dotApprovedInWriting || c.maintenanceDelegatedToCity)

#guard ordinanceEffective {} == true
#guard ordinanceEffective { isStateHighway := true } == false
#guard ordinanceEffective { isStateHighway := true, dotApprovedInWriting := true } == true
#guard ordinanceEffective { isStateHighway := true, maintenanceDelegatedToCity := true } == true
#guard ordinanceEffective { isStateHighway := false, dotApprovedInWriting := false } == true
#guard ordinanceEffective { isStandLocationOrdinance := false } == false
#guard ordinanceEffective { isStandLocationOrdinance := false, isStateHighway := true, dotApprovedInWriting := true } == false
#guard ordinanceEffective { isStateHighway := true, dotApprovedInWriting := true, maintenanceDelegatedToCity := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local street (P01): no state-highway approval needed
#guard (ordinanceEffective {} == true)

-- not a stand ordinance (P01): not authorized by P01
#guard (ordinanceEffective {isStandLocationOrdinance := false} == false)

-- state highway, no approval (P02): needs written approval
#guard (ordinanceEffective {isStateHighway := true} == false)

-- state highway, approved (P02): approved in writing
#guard (ordinanceEffective {isStateHighway := true, dotApprovedInWriting := true} == true)

-- state highway, maintenance delegated to city (P03): approval not required
#guard (ordinanceEffective {isStateHighway := true, maintenanceDelegatedToCity := true} == true)

-- state highway, both approved and delegated (P02 P03): either suffices
#guard (ordinanceEffective {isStateHighway := true, dotApprovedInWriting := true, maintenanceDelegatedToCity := true} == true)

-- not stand ordinance, state highway approved (P01 P02): must be a stand ordinance
#guard (ordinanceEffective {isStandLocationOrdinance := false, isStateHighway := true, dotApprovedInWriting := true} == false)

-- local street with approval (P02): approval irrelevant off state highway
#guard (ordinanceEffective {dotApprovedInWriting := true} == true)

-- not stand ordinance, state highway delegated (P01 P03): must be a stand ordinance
#guard (ordinanceEffective {isStandLocationOrdinance := false, isStateHighway := true, maintenanceDelegatedToCity := true} == false)

-- not stand ordinance, state highway, approved and delegated (P01 P02 P03): must be a stand ordinance
#guard (ordinanceEffective {isStandLocationOrdinance := false, isStateHighway := true, dotApprovedInWriting := true, maintenanceDelegatedToCity := true} == false)

-- local street, delegated flag (P01): not a state highway
#guard (ordinanceEffective {maintenanceDelegatedToCity := true} == true)

-- not stand ordinance, local street, approved (P01): must be a stand ordinance
#guard (ordinanceEffective {isStandLocationOrdinance := false, dotApprovedInWriting := true} == false)

-- not stand ordinance, state highway, no approval (P01 P02): fails both
#guard (ordinanceEffective {isStandLocationOrdinance := false, isStateHighway := true} == false)

end CaliforniaLaw.VEH.S21112
