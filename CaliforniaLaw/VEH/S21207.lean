/-!
# Vehicle Code § 21207

Status: **passed**

## The law

Stats. 1993, Ch. 517, Sec. 4 (SB 1095, 1993-94 session). In force from 1994-01-01.

**P01** (a) This chapter does not prohibit local authorities from establishing, by ordinance or resolution, bicycle lanes separated from any vehicular lanes upon highways, other than state highways as defined in Section 24 of the Streets and Highways Code and county highways established pursuant to Article 5 (commencing with Section 1720) of Chapter 9 of Division 2 of the Streets and Highways Code.

**P02** (b) Bicycle lanes established pursuant to this section shall be constructed in compliance with Section 891 of the Streets and Highways Code.
-/

/-!
## Choices made where the text is open

- Does the "other than state highways ... and county highways" exclusion cover both kinds (neither allowed)? I read it as excluding both.
- Non-compliance with Streets and Highways Code Section 891 (outside this section): I treat it as meaning the lane may not be established under this section, as the header says. Whether the lane is then barred or simply not covered is for a person to decide.
- The content of Section 891 and the definitions in Streets and Highways Code Section 24 and Article 5 are not in this text.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (construction per S&H Code 891) is a duty on lanes established under the section, not literally a condition of P01's permission; the code folds it into mayEstablishLane as documented. A fair combined reading of 'lawfully established and built'.
-/

namespace CaliforniaLaw.VEH.S21207

/-- A proposed local bicycle lane. -/
structure Case where
  /-- True if established by a local authority by ordinance or resolution (P01). -/
  byLocalOrdinanceOrResolution : Bool := true
  /-- True if the lane is separated from any vehicular lanes (P01). -/
  separatedFromVehicleLanes : Bool := true
  /-- True if on a state highway as defined in Streets and Highways Code Section 24 (P01). -/
  onStateHighway : Bool := false
  /-- True if on a county highway established under Streets and Highways Code Article 5 (commencing with Section 1720) of Chapter 9 of Division 2 (P01). -/
  onCountyHighway : Bool := false
  /-- True if constructed in compliance with Streets and Highways Code Section 891 (P02). -/
  compliesWithSection891 : Bool := true
  deriving DecidableEq, Repr

/-- True if this chapter does not prohibit the local authority from establishing the lane, including that it must comply with Section 891 (P01, P02). -/
-- P01: "This chapter does not prohibit local authorities from establishing, by ordinance or
-- resolution, bicycle lanes separated from any vehicular lanes upon highways, other than state
-- highways ... and county highways ..." (neither kind of highway is covered).
-- P02: "Bicycle lanes established pursuant to this section shall be constructed in compliance with
-- Section 891 of the Streets and Highways Code."
def mayEstablishLane (c : Case) : Bool :=
  c.byLocalOrdinanceOrResolution && c.separatedFromVehicleLanes
    && !c.onStateHighway && !c.onCountyHighway && c.compliesWithSection891

#guard mayEstablishLane {} = true
#guard mayEstablishLane { onStateHighway := true } = false
#guard mayEstablishLane { onCountyHighway := true } = false
#guard mayEstablishLane { onStateHighway := true, onCountyHighway := true } = false
#guard mayEstablishLane { separatedFromVehicleLanes := false } = false
#guard mayEstablishLane { byLocalOrdinanceOrResolution := false } = false
#guard mayEstablishLane { compliesWithSection891 := false } = false
#guard mayEstablishLane { compliesWithSection891 := true, onCountyHighway := false } = true
#guard mayEstablishLane { byLocalOrdinanceOrResolution := false, compliesWithSection891 := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- separated lane on local road, complies (P01 P02): all conditions met
#guard (mayEstablishLane {} == true)

-- on state highway (P01): state highways excluded
#guard (mayEstablishLane {onStateHighway := true} == false)

-- on county highway (P01): county highways under Art. 5 excluded
#guard (mayEstablishLane {onCountyHighway := true} == false)

-- on both (P01): excluded
#guard (mayEstablishLane {onStateHighway := true, onCountyHighway := true} == false)

-- not separated (P01): lanes must be separated
#guard (mayEstablishLane {separatedFromVehicleLanes := false} == false)

-- not by ordinance or resolution (P01): must be by ordinance or resolution
#guard (mayEstablishLane {byLocalOrdinanceOrResolution := false} == false)

-- not complying with 891 (P02): must comply with Section 891
#guard (mayEstablishLane {compliesWithSection891 := false} == false)

-- state highway and not 891 (P01 P02): two failures
#guard (mayEstablishLane {onStateHighway := true, compliesWithSection891 := false} == false)

-- county highway and not 891 (P01 P02): two failures
#guard (mayEstablishLane {onCountyHighway := true, compliesWithSection891 := false} == false)

-- not by ordinance, not separated (P01): two failures
#guard (mayEstablishLane {byLocalOrdinanceOrResolution := false, separatedFromVehicleLanes := false} == false)

-- not separated, not 891 (P01 P02): two failures
#guard (mayEstablishLane {separatedFromVehicleLanes := false, compliesWithSection891 := false} == false)

-- everything fails (P01 P02): all fail
#guard (mayEstablishLane {byLocalOrdinanceOrResolution := false, separatedFromVehicleLanes := false, onStateHighway := true, onCountyHighway := true, compliesWithSection891 := false} == false)

-- explicit all good (P01 P02): all conditions met
#guard (mayEstablishLane {byLocalOrdinanceOrResolution := true, separatedFromVehicleLanes := true, onStateHighway := false, onCountyHighway := false, compliesWithSection891 := true} == true)

end CaliforniaLaw.VEH.S21207
