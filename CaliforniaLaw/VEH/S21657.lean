/-!
# Vehicle Code § 21657

Status: **passed**

## The law

Stats. 1969, Ch. 136. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** The authorities in charge of any highway may designate any highway, roadway, part of a roadway, or specific lanes upon which vehicular traffic shall proceed in one direction at all or such times as shall be indicated by official traffic control devices.

**P02** When a roadway has been so designated, a vehicle shall be driven only in the direction designated at all or such times as shall be indicated by traffic control devices.
-/

namespace CaliforniaLaw.VEH.S21657

/-- Facts for a driver on a roadway (VEH 21657). -/
structure Case where
  /-- The authorities in charge of the highway designated this highway, roadway, part, or lane for one-way traffic (P01). -/
  designatedOneWay : Bool := false
  /-- The official traffic control devices indicate that the one-way designation applies at the time of driving (all times, or the indicated times) (P01, P02). -/
  designationInEffectNow : Bool := false
  /-- The vehicle is driven in the designated direction (P02). -/
  drivenInDesignatedDirection : Bool := true
  deriving DecidableEq, Repr

/-- True when the driver violates P02: a one-way designation is in effect and the vehicle is driven against it. It does NOT cover penalties. -/
/- "When a roadway has been so designated, a vehicle shall be driven only in the direction designated at
   all or such times as shall be indicated by traffic control devices." -/
def violatesOneWay (c : Case) : Bool :=
  c.designatedOneWay && c.designationInEffectNow && !c.drivenInDesignatedDirection

#guard violatesOneWay { designatedOneWay := true, designationInEffectNow := true, drivenInDesignatedDirection := false } = true
#guard violatesOneWay { designatedOneWay := true, designationInEffectNow := true, drivenInDesignatedDirection := true } = false
#guard violatesOneWay { designatedOneWay := true, designationInEffectNow := false, drivenInDesignatedDirection := false } = false
#guard violatesOneWay { designatedOneWay := false, designationInEffectNow := true, drivenInDesignatedDirection := false } = false
#guard violatesOneWay {} = false
#guard violatesOneWay { designatedOneWay := false, designationInEffectNow := false, drivenInDesignatedDirection := false } = false
#guard violatesOneWay { designatedOneWay := true, designationInEffectNow := true } = false
#guard violatesOneWay { designationInEffectNow := true, drivenInDesignatedDirection := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- designated, in effect, driven against (P01 P02): must be driven only in the designated direction
#guard (violatesOneWay {designatedOneWay := true, designationInEffectNow := true, drivenInDesignatedDirection := false} == true)

-- designated, in effect, driven with (P02): driven in the designated direction
#guard (violatesOneWay {designatedOneWay := true, designationInEffectNow := true, drivenInDesignatedDirection := true} == false)

-- designated, in effect, default direction (P02): default is driven in designated direction
#guard (violatesOneWay {designatedOneWay := true, designationInEffectNow := true} == false)

-- designated, not in effect now, driven against (P01 P02): applies only at the times indicated by the devices
#guard (violatesOneWay {designatedOneWay := true, designationInEffectNow := false, drivenInDesignatedDirection := false} == false)

-- designated, not in effect, driven with (P02): no violation
#guard (violatesOneWay {designatedOneWay := true, designationInEffectNow := false, drivenInDesignatedDirection := true} == false)

-- not designated, in effect flag, driven against (P02): duty arises only when the roadway has been so designated
#guard (violatesOneWay {designatedOneWay := false, designationInEffectNow := true, drivenInDesignatedDirection := false} == false)

-- not designated, not in effect, driven against (P02): no designation
#guard (violatesOneWay {designatedOneWay := false, designationInEffectNow := false, drivenInDesignatedDirection := false} == false)

-- not designated, in effect, driven with (P02): no designation
#guard (violatesOneWay {designatedOneWay := false, designationInEffectNow := true, drivenInDesignatedDirection := true} == false)

-- not designated, not in effect, driven with (P02): nothing applies
#guard (violatesOneWay {designatedOneWay := false, designationInEffectNow := false, drivenInDesignatedDirection := true} == false)

-- defaults (P02): no designation
#guard (violatesOneWay {} == false)

-- driven against, only that fact (P02): no designation in effect
#guard (violatesOneWay {drivenInDesignatedDirection := false} == false)

-- in effect and against, designation set last (P01 P02): designated one-way in effect and driven the other way
#guard (violatesOneWay {drivenInDesignatedDirection := false, designationInEffectNow := true, designatedOneWay := true} == true)

end CaliforniaLaw.VEH.S21657
