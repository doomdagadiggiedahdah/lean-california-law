/-!
# Vehicle Code § 21252

Status: **passed**

## The law

Stats. 1999, Ch. 140, Sec. 6 (SB 186, 1999-00 session). In force from 2000-01-01.

**P01** A vehicle dealer, selling a low-speed vehicle, shall provide to the buyer a disclosure statement regarding the operation of the vehicle that is in compliance with existing provisions of the California Code of Regulations.
-/

/-!
## Choices made where the text is open

- P01: "existing provisions of the California Code of Regulations" could mean the regulations in force when the section was enacted (2000) or those in force now. The header has one flag, so I did not decide.
- P01: the section does not say when the statement must be given (before sale, at sale). The header has no timing field.
-/

/-!
## Points a checker marked as unclear or missing

- there is no fact for whether a sale to a buyer actually happened; it is implied by the Case being 'one sale'. There is also no operative date (2000-01-01), so a sale before 2000 would still be treated as requiring disclosure.
-/

namespace CaliforniaLaw.VEH.S21252

/-- Facts about one sale. -/
structure Case where
  /-- The seller is a vehicle dealer (P01). -/
  sellerIsVehicleDealer : Bool := false
  /-- The vehicle sold is a low-speed vehicle (P01). -/
  isLowSpeedVehicle : Bool := false
  /-- The dealer provided the buyer a disclosure statement on operation of the vehicle (P01). -/
  disclosureProvided : Bool := false
  /-- The statement complies with existing provisions of the California Code of Regulations (P01). -/
  disclosureCompliesWithRegulations : Bool := false
  deriving DecidableEq, Repr

/-- Whether the dealer is required to provide the buyer a disclosure statement (P01). 1 = required, 0 = not required. Does NOT cover the content of the statement or the penalty for failing. -/
/- "A vehicle dealer, selling a low-speed vehicle, shall provide to the buyer a disclosure statement regarding the operation of the vehicle..." -/
def disclosureRequired (c : Case) : Nat :=
  if c.sellerIsVehicleDealer && c.isLowSpeedVehicle then 1 else 0

/-- Whether the dealer has satisfied the requirement (P01). 1 = satisfied or not required, 0 = required but not satisfied. -/
/- "...a disclosure statement regarding the operation of the vehicle that is in compliance with existing provisions of the California Code of Regulations."
   Satisfied only if a statement was provided AND it complies. -/
def dutySatisfied (c : Case) : Nat :=
  if disclosureRequired c == 1 then
    (if c.disclosureProvided && c.disclosureCompliesWithRegulations then 1 else 0)
  else 1

-- Tests
#guard disclosureRequired { sellerIsVehicleDealer := true, isLowSpeedVehicle := true } == 1
#guard disclosureRequired { sellerIsVehicleDealer := true } == 0
#guard disclosureRequired { isLowSpeedVehicle := true } == 0
#guard disclosureRequired {} == 0
#guard dutySatisfied { sellerIsVehicleDealer := true, isLowSpeedVehicle := true } == 0
#guard dutySatisfied { sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := true } == 0
#guard dutySatisfied { sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureCompliesWithRegulations := true } == 0
#guard dutySatisfied { sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := true, disclosureCompliesWithRegulations := true } == 1
#guard dutySatisfied { sellerIsVehicleDealer := true } == 1
#guard dutySatisfied { isLowSpeedVehicle := true } == 1
#guard dutySatisfied {} == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dealer selling LSV must disclose (P01): vehicle dealer selling a low-speed vehicle
#guard (disclosureRequired {sellerIsVehicleDealer := true, isLowSpeedVehicle := true} == 1)

-- non-dealer selling LSV (P01): duty is on a vehicle dealer
#guard (disclosureRequired {sellerIsVehicleDealer := false, isLowSpeedVehicle := true} == 0)

-- dealer selling other vehicle (P01): duty concerns low-speed vehicles
#guard (disclosureRequired {sellerIsVehicleDealer := true, isLowSpeedVehicle := false} == 0)

-- neither (P01): no condition met
#guard (disclosureRequired {} == 0)

-- disclosure facts don't create duty (P01): not dealer, not LSV
#guard (disclosureRequired {disclosureProvided := true, disclosureCompliesWithRegulations := true} == 0)

-- required, compliant statement provided (P01): compliant statement provided
#guard (dutySatisfied {sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := true, disclosureCompliesWithRegulations := true} == 1)

-- required, nothing provided (P01): required but not provided
#guard (dutySatisfied {sellerIsVehicleDealer := true, isLowSpeedVehicle := true} == 0)

-- required, provided but noncompliant (P01): statement must comply with regulations
#guard (dutySatisfied {sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := true, disclosureCompliesWithRegulations := false} == 0)

-- required, compliance flag but not provided (P01): must actually be provided to the buyer
#guard (dutySatisfied {sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := false, disclosureCompliesWithRegulations := true} == 0)

-- not required, nothing provided (P01): not required counts as satisfied
#guard (dutySatisfied {sellerIsVehicleDealer := true, isLowSpeedVehicle := false} == 1)

-- non-dealer, nothing provided (P01): not required
#guard (dutySatisfied {sellerIsVehicleDealer := false, isLowSpeedVehicle := true} == 1)

-- nothing at all (P01): not required
#guard (dutySatisfied {} == 1)

-- not required, noncompliant provided (P01): not a dealer, no duty
#guard (dutySatisfied {isLowSpeedVehicle := true, disclosureProvided := true} == 1)

-- required and satisfied together (P01): duty exists and is met
#guard (disclosureRequired {sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := true, disclosureCompliesWithRegulations := true} == 1 && dutySatisfied {sellerIsVehicleDealer := true, isLowSpeedVehicle := true, disclosureProvided := true, disclosureCompliesWithRegulations := true} == 1)

end CaliforniaLaw.VEH.S21252
