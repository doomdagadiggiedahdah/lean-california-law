/-!
# Vehicle Code § 23135

Status: **passed**

## The law

Stats. 1978, Ch. 421. In force from between 1978-01-01 and 1980-01-01 (exact day not in files).

**P01** It is unlawful for any person to operate upon a highway any vehicle which was originally manufactured as a motorized bicycle, as defined in Section 406, and which has been modified in such a manner that it no longer conforms to the definition of a motorized bicycle.
-/

/-!
## Choices made where the text is open

- The Section 406 definition of a motorized bicycle is not in this section; the model relies on the header's single yes/no field (modifiedNoLongerConforms). The header may be missing a separate fact for "originally manufactured as" meeting the Section 406 definition at the time of manufacture, since the definition may have changed over time.
- "Operate" is read as covering any person operating the vehicle on a highway, with no mental-state requirement.
-/

namespace CaliforniaLaw.VEH.S23135

/-- Facts about one vehicle and its operation (P01). -/
structure Case where
  /-- The vehicle was originally manufactured as a motorized bicycle as defined in Section 406 (P01). -/
  originallyMotorizedBicycle : Bool := false
  /-- The vehicle has been modified so that it no longer conforms to the Section 406 definition of a motorized bicycle (P01). Decided by Section 406; one yes/no field. -/
  modifiedNoLongerConforms : Bool := false
  /-- The person operates the vehicle upon a highway (P01). -/
  operatedOnHighway : Bool := false
  deriving DecidableEq, Repr

/-- True when operating the vehicle is unlawful under this section. Does not cover penalties. -/
/- "It is unlawful for any person to operate upon a highway any vehicle which was originally manufactured as
   a motorized bicycle, as defined in Section 406, and which has been modified in such a manner that it no
   longer conforms to the definition of a motorized bicycle." All three facts are required. -/
def unlawfulToOperate (c : Case) : Bool :=
  c.originallyMotorizedBicycle && c.modifiedNoLongerConforms && c.operatedOnHighway

#guard unlawfulToOperate {} == false
#guard unlawfulToOperate { originallyMotorizedBicycle := true, modifiedNoLongerConforms := true, operatedOnHighway := true } == true
#guard unlawfulToOperate { originallyMotorizedBicycle := true, modifiedNoLongerConforms := true } == false
#guard unlawfulToOperate { originallyMotorizedBicycle := true, operatedOnHighway := true } == false
#guard unlawfulToOperate { modifiedNoLongerConforms := true, operatedOnHighway := true } == false
#guard unlawfulToOperate { operatedOnHighway := true } == false
#guard unlawfulToOperate { originallyMotorizedBicycle := true } == false
#guard unlawfulToOperate { modifiedNoLongerConforms := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): modified motorized bicycle on highway
#guard (unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := true, operatedOnHighway := true} == true)

-- not on highway (P01): only upon a highway
#guard (unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := true, operatedOnHighway := false} == false)

-- still conforms (P01): must no longer conform
#guard (unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := false, operatedOnHighway := true} == false)

-- not originally motorized bicycle (P01): must be originally manufactured as one
#guard (unlawfulToOperate {originallyMotorizedBicycle := false, modifiedNoLongerConforms := true, operatedOnHighway := true} == false)

-- defaults (P01): no elements
#guard (unlawfulToOperate {} == false)

-- only highway (P01): other elements missing
#guard (unlawfulToOperate {operatedOnHighway := true} == false)

-- only originally motorized bicycle (P01): not modified, not on highway
#guard (unlawfulToOperate {originallyMotorizedBicycle := true} == false)

-- only modified (P01): not originally a motorized bicycle, not on highway
#guard (unlawfulToOperate {modifiedNoLongerConforms := true} == false)

-- unmodified motorized bicycle on highway (P01): nothing unlawful
#guard (unlawfulToOperate {originallyMotorizedBicycle := true, operatedOnHighway := false, modifiedNoLongerConforms := false} == false)

-- non-conforming other vehicle on highway (P01): two elements missing
#guard (unlawfulToOperate {originallyMotorizedBicycle := false, modifiedNoLongerConforms := true, operatedOnHighway := false} == false)

-- highway flips result (P01): highway is a required element
#guard (unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := true, operatedOnHighway := true} != unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := true, operatedOnHighway := false})

-- modification flips result (P01): non-conformity is a required element
#guard (unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := true, operatedOnHighway := true} != unlawfulToOperate {originallyMotorizedBicycle := true, modifiedNoLongerConforms := false, operatedOnHighway := true})

end CaliforniaLaw.VEH.S23135
