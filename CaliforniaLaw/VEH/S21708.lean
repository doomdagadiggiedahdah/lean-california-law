/-!
# Vehicle Code § 21708

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall drive or propel any vehicle or conveyance upon, over, or across, or in any manner damage any fire hose or chemical hose used by or under the supervision and control of any organized fire department.

**P02** However, any vehicle may cross a hose provided suitable jumpers or other appliances are installed to protect the hose.
-/

/-!
## Choices made where the text is open

- Does "suitable" jumpers (P02) need a court or fire department to judge? The header gives it as a fact, so I took it as given.
- If a vehicle crosses a protected hose and still damages it, I read the act as prohibited (the exception only covers crossing). Please confirm.
- Whether a vehicle crossing on jumpers that still damages the hose is excused (crossing allowed by P02 vs. "in any manner damage" in P01).
-/

/-!
## Points a checker marked as unclear or missing

- P01 prohibits driving or propelling any 'vehicle or conveyance' over the hose, but the P02 jumper exception covers only 'any vehicle'. The facts cannot say whether the thing that crossed was a vehicle or a non-vehicle conveyance. So a non-vehicle conveyance crossing over jumpers would be treated as excused, although the words leave it prohibited.
-/

namespace CaliforniaLaw.VEH.S21708

/-- Facts about one act involving a hose (VEH 21708). -/
structure Case where
  /-- The hose is a fire hose or chemical hose used by or under the supervision and control of an organized fire department. P01 -/
  hoseIsFireDeptHose : Bool := false
  /-- The person drove or propelled a vehicle or conveyance upon, over, or across the hose. P01 -/
  droveOverHose : Bool := false
  /-- The person in any manner damaged the hose. P01 -/
  damagedHose : Bool := false
  /-- Suitable jumpers or other appliances were installed to protect the hose. P02 -/
  protectiveJumpersInstalled : Bool := false
  deriving DecidableEq, Repr

/-- True if the act is prohibited by this section. Note the jumper exception covers crossing a hose with a vehicle only; it does NOT cover penalties or other damage. -/
/- P01: "No person shall drive or propel any vehicle or conveyance upon, over, or across, or in any manner damage any fire hose or chemical hose used by or under the supervision and control of any organized fire department."
   P02: "However, any vehicle may cross a hose provided suitable jumpers or other appliances are installed to protect the hose."
   The exception removes only the crossing; damage stays prohibited. -/
def isProhibited (c : Case) : Bool :=
  c.hoseIsFireDeptHose && (c.damagedHose || (c.droveOverHose && !c.protectiveJumpersInstalled))

#guard isProhibited { hoseIsFireDeptHose := true, droveOverHose := true } == true
#guard isProhibited { hoseIsFireDeptHose := true, droveOverHose := true, protectiveJumpersInstalled := true } == false
#guard isProhibited { hoseIsFireDeptHose := true, damagedHose := true, protectiveJumpersInstalled := true } == true
#guard isProhibited { hoseIsFireDeptHose := true, damagedHose := true } == true
#guard isProhibited { droveOverHose := true } == false
#guard isProhibited { damagedHose := true } == false
#guard isProhibited { hoseIsFireDeptHose := true } == false
#guard isProhibited { hoseIsFireDeptHose := true, droveOverHose := true, damagedHose := true, protectiveJumpersInstalled := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01): no driving or damage
#guard (isProhibited {hoseIsFireDeptHose := true} == false)

-- drove over fire hose (P01): drove across fire hose
#guard (isProhibited {hoseIsFireDeptHose := true, droveOverHose := true} == true)

-- drove over with jumpers (P02): may cross with suitable jumpers
#guard (isProhibited {hoseIsFireDeptHose := true, droveOverHose := true, protectiveJumpersInstalled := true} == false)

-- damaged fire hose (P01): in any manner damage
#guard (isProhibited {hoseIsFireDeptHose := true, damagedHose := true} == true)

-- damaged with jumpers, no driving (P01 P02): jumpers excuse only crossing
#guard (isProhibited {hoseIsFireDeptHose := true, damagedHose := true, protectiveJumpersInstalled := true} == true)

-- non-fire-dept hose driven over (P01): not a fire department hose
#guard (isProhibited {droveOverHose := true} == false)

-- non-fire-dept hose damaged (P01): not a fire department hose
#guard (isProhibited {damagedHose := true} == false)

-- drove over and damaged, no jumpers (P01): both prohibited acts
#guard (isProhibited {hoseIsFireDeptHose := true, droveOverHose := true, damagedHose := true} == true)

-- fire hose, jumpers only (P01 P02): no prohibited act
#guard (isProhibited {hoseIsFireDeptHose := true, protectiveJumpersInstalled := true} == false)

-- non-fire hose, drove with jumpers (P01): not a fire department hose
#guard (isProhibited {droveOverHose := true, protectiveJumpersInstalled := true} == false)

-- non-fire hose, drove and damaged (P01): not a fire department hose
#guard (isProhibited {droveOverHose := true, damagedHose := true} == false)

-- nothing at all (P01): no facts
#guard (isProhibited {} == false)

end CaliforniaLaw.VEH.S21708
