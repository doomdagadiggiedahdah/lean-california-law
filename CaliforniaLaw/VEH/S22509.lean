/-!
# Vehicle Code § 22509

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities within the reasonable exercise of their police powers may adopt rules and regulations by ordinance or resolution providing that no person driving, or in control of, or in charge of, a motor vehicle shall permit it to stand on any highway unattended when upon any grade exceeding 3 percent within any business or residence district without blocking the wheels of the vehicle by turning them against the curb or by other means.
-/

/-!
## Choices made where the text is open

- Whether a local rule is "within the reasonable exercise of their police powers" is for a court; I take localRuleAdopted as already meaning a valid rule.
- Header gap: the section only authorizes the rule; the actual local rule's content may differ. I assume it mirrors the section.
-/

/-!
## Points a checker marked as unclear or missing

- grade is in tenths of a percent, so a grade like 3.05% (which exceeds 3%) cannot be represented exactly. If entered as 30 it gives no violation, though the words would apply.
-/

namespace CaliforniaLaw.VEH.S22509

/-- Facts about one unattended motor vehicle and the local rule (P01). -/
structure Case where
  /-- A local authority has adopted, by ordinance or resolution, a rule requiring wheels to be blocked on grades over 3 percent (P01). The adoption must be within the reasonable exercise of police powers. -/
  localRuleAdopted : Bool := false
  /-- The person is driving, in control of, or in charge of a motor vehicle (P01). -/
  personInControl : Bool := false
  /-- The person permits the vehicle to stand unattended (P01). -/
  standsUnattended : Bool := false
  /-- The vehicle is standing on a highway (P01). -/
  onHighway : Bool := false
  /-- Grade of the road where the vehicle stands, in tenths of a percent (e.g. 3.5 percent = 35) (P01). -/
  gradeTenthsPercent : Nat := 0
  /-- The location is within a business or residence district (P01). -/
  inBusinessOrResidenceDistrict : Bool := false
  /-- The wheels are blocked by turning them against the curb or by other means (P01). -/
  wheelsBlocked : Bool := false
  deriving DecidableEq, Repr

/-- True if the local rule authorized by this section makes it a violation for the person to leave the vehicle as described. Grade must exceed 3 percent (more than 30 tenths). Does NOT cover penalties or other parking rules. -/
/- Law (P01): "Local authorities within the reasonable exercise of their police powers may adopt rules and
   regulations by ordinance or resolution providing that no person driving, or in control of, or in charge
   of, a motor vehicle shall permit it to stand on any highway unattended when upon any grade exceeding 3
   percent within any business or residence district without blocking the wheels of the vehicle by turning
   them against the curb or by other means." -/
def violatesLocalRule (c : Case) : Bool :=
  c.localRuleAdopted && c.personInControl && c.standsUnattended && c.onHighway &&
    decide (c.gradeTenthsPercent > 30) && c.inBusinessOrResidenceDistrict && !c.wheelsBlocked

-- Tests
#guard violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 31, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 30, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 29, inBusinessOrResidenceDistrict := true }
#guard violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 100, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 50, inBusinessOrResidenceDistrict := true, wheelsBlocked := true }
#guard !violatesLocalRule { personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 50, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 50, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, personInControl := true, onHighway := true, gradeTenthsPercent := 50, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, gradeTenthsPercent := 50, inBusinessOrResidenceDistrict := true }
#guard !violatesLocalRule { localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 50 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, grade 3.1 percent (P01): grade exceeds 3 percent, unattended, on highway, in district, wheels not blocked
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 31, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == true)

-- grade exactly 3 percent (P01): grade must exceed 3 percent; exactly 3 does not
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 30, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- grade 2.9 percent (P01): under 3 percent
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 29, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- flat road (P01): no grade
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 0, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- steep grade 8 percent (P01): well over 3 percent
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == true)

-- wheels blocked on steep grade (P01): blocking the wheels satisfies the rule
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := true, wheelsBlocked := true} == false)

-- wheels blocked at 3.1 percent (P01): blocked wheels, no violation
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 31, inBusinessOrResidenceDistrict := true, wheelsBlocked := true} == false)

-- no local rule adopted (P01): section only authorizes a local rule; without one nothing is violated
#guard (violatesLocalRule {localRuleAdopted := false, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- vehicle attended (P01): rule covers standing unattended only
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := false, onHighway := true, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- not on highway (P01): rule covers standing on a highway
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := false, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- outside business or residence district (P01): rule limited to business or residence districts
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := false, wheelsBlocked := false} == false)

-- person not in control (P01): applies only to person driving, in control of or in charge of vehicle
#guard (violatesLocalRule {localRuleAdopted := true, personInControl := false, standsUnattended := true, onHighway := true, gradeTenthsPercent := 80, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

-- no rule and grade at limit (P01): two conditions missing
#guard (violatesLocalRule {localRuleAdopted := false, personInControl := true, standsUnattended := true, onHighway := true, gradeTenthsPercent := 30, inBusinessOrResidenceDistrict := true, wheelsBlocked := false} == false)

end CaliforniaLaw.VEH.S22509
