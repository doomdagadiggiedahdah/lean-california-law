/-!
# Vehicle Code § 23109.3

Status: **passed**

## The law

Stats. 2024, Ch. 501, Sec. 2 (AB 1978, 2023-24 session). In force from 2025-01-01.

**P01** If a peace officer arrests a person for a violation of subdivision (d) of Section 23109 and causes the removal and seizure of the vehicle used to commit the violation pursuant to paragraph (1) of subdivision (h) of Section 22651, the peace officer shall not be required to take the person into custody.
-/

namespace CaliforniaLaw.VEH.S23109_3

/-- Facts about an arrest (Veh. Code 23109.3). -/
structure Case where
  /-- A peace officer arrested the person for a violation of Veh. Code 23109(d) (P01). -/
  arrestedFor23109d : Bool := false
  /-- The officer caused removal and seizure of the vehicle used, under Veh. Code 22651(h)(1) (P01). -/
  vehicleSeizedUnder22651h1 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the officer is excused from being required to take the arrested person into custody (P01). True means not required; does not say custody is forbidden. -/
-- "If a peace officer arrests a person for a violation of subdivision (d) of Section 23109 and
-- causes the removal and seizure of the vehicle used to commit the violation pursuant to paragraph
-- (1) of subdivision (h) of Section 22651, the peace officer shall not be required to take the
-- person into custody."
def custodyNotRequired (c : Case) : Bool :=
  c.arrestedFor23109d && c.vehicleSeizedUnder22651h1

#guard custodyNotRequired { arrestedFor23109d := true, vehicleSeizedUnder22651h1 := true }
#guard !custodyNotRequired { arrestedFor23109d := true }
#guard !custodyNotRequired { vehicleSeizedUnder22651h1 := true }
#guard !custodyNotRequired {}
#guard !custodyNotRequired { arrestedFor23109d := false, vehicleSeizedUnder22651h1 := false }
#guard !custodyNotRequired { arrestedFor23109d := true, vehicleSeizedUnder22651h1 := false }
#guard !custodyNotRequired { arrestedFor23109d := false, vehicleSeizedUnder22651h1 := true }
#guard custodyNotRequired { arrestedFor23109d := true, vehicleSeizedUnder22651h1 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- arrest and seizure (P01): both conditions met
#guard (custodyNotRequired {arrestedFor23109d := true, vehicleSeizedUnder22651h1 := true} == true)

-- arrest only (P01): vehicle not seized under 22651(h)(1)
#guard (custodyNotRequired {arrestedFor23109d := true} == false)

-- seizure only (P01): no arrest for 23109(d)
#guard (custodyNotRequired {vehicleSeizedUnder22651h1 := true} == false)

-- neither (P01): no condition met
#guard (custodyNotRequired {} == false)

-- both, decide form (P01): both conditions met
#guard (decide (custodyNotRequired {arrestedFor23109d := true, vehicleSeizedUnder22651h1 := true} = true))

-- arrest only, negation (P01): seizure missing
#guard (!custodyNotRequired {arrestedFor23109d := true, vehicleSeizedUnder22651h1 := false})

-- seizure only, decide form (P01): arrest missing
#guard (decide (custodyNotRequired {arrestedFor23109d := false, vehicleSeizedUnder22651h1 := true} = false))

-- neither, explicit (P01): no condition met
#guard (custodyNotRequired {arrestedFor23109d := false, vehicleSeizedUnder22651h1 := false} == false)

-- both, fields reordered (P01): both conditions met
#guard (custodyNotRequired {vehicleSeizedUnder22651h1 := true, arrestedFor23109d := true} == true)

-- arrest only, explicit (P01): seizure missing
#guard (custodyNotRequired {arrestedFor23109d := true, vehicleSeizedUnder22651h1 := false} == false)

-- seizure only, explicit (P01): arrest missing
#guard (custodyNotRequired {arrestedFor23109d := false, vehicleSeizedUnder22651h1 := true} == false)

-- neither, negation (P01): no condition met
#guard (!custodyNotRequired {})

end CaliforniaLaw.VEH.S23109_3
