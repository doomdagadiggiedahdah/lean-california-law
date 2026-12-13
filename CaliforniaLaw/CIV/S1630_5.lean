/-!
# Civil Code § 1630.5

Status: **passed**

## The law

Stats. 1970, Ch. 1277. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** The provisions of any contract of bailment for the parking or storage of a motor vehicle shall not exempt the bailee from liability, either in whole or in part, for the theft of any motor vehicle, when such motor vehicle is parked or stored with such bailee, and the keys are required by such bailee to be left in the parked or stored vehicle.
-/

/-!
## Choices made where the text is open

- With no exemption clause in the contract I return false (nothing to bar). Say if you want the result to depend only on the other facts.
- "Theft" is not defined in the section and is taken as a yes/no fact. Does it include theft by someone who was handed the keys, such as an attendant?
- No exemption clause in the contract (hasExemptionClause false) with all other conditions met: there is nothing to bar, so whether the function should say true or false is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- The default for isParkingOrStorageBailment, vehicleWithBailee and lossIsTheftOfVehicle is true. This only affects defaults, not the rule.
-/

namespace CaliforniaLaw.CIV.S1630_5

/-- Facts about a vehicle bailment contract and a theft. -/
structure Case where
  /-- The contract is a bailment for the parking or storage of a motor vehicle (P01). -/
  isParkingOrStorageBailment : Bool := true
  /-- The vehicle was parked or stored with the bailee (P01). -/
  vehicleWithBailee : Bool := true
  /-- The bailee requires the keys to be left in the parked or stored vehicle (P01). -/
  keysRequiredLeftInVehicle : Bool := false
  /-- The loss is theft of the motor vehicle (P01). Not theft of contents or other loss. -/
  lossIsTheftOfVehicle : Bool := true
  /-- The contract has a provision exempting the bailee from liability in whole or in part (P01). -/
  hasExemptionClause : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract's exemption clause is barred from relieving the bailee of liability, in whole or in part, for the theft (true means the clause is ineffective). Does NOT decide whether the bailee is otherwise liable or the amount. -/
-- "The provisions of any contract of bailment for the parking or storage of a motor vehicle shall not exempt
-- the bailee from liability, either in whole or in part, for the theft of any motor vehicle, when such motor
-- vehicle is parked or stored with such bailee, and the keys are required by such bailee to be left in the
-- parked or stored vehicle."
-- Reading: all conditions together; with no exemption clause there is nothing to bar, so false.
def exemptionBarred (c : Case) : Bool :=
  c.hasExemptionClause && c.isParkingOrStorageBailment && c.vehicleWithBailee
    && c.keysRequiredLeftInVehicle && c.lossIsTheftOfVehicle

#guard exemptionBarred ({ hasExemptionClause := true, keysRequiredLeftInVehicle := true } : Case) == true
#guard exemptionBarred ({ hasExemptionClause := true, keysRequiredLeftInVehicle := false } : Case) == false
#guard exemptionBarred ({ hasExemptionClause := true, keysRequiredLeftInVehicle := true, lossIsTheftOfVehicle := false } : Case) == false
#guard exemptionBarred ({ hasExemptionClause := true, keysRequiredLeftInVehicle := true, vehicleWithBailee := false } : Case) == false
#guard exemptionBarred ({ hasExemptionClause := true, keysRequiredLeftInVehicle := true, isParkingOrStorageBailment := false } : Case) == false
#guard exemptionBarred ({ hasExemptionClause := false, keysRequiredLeftInVehicle := true } : Case) == false
#guard exemptionBarred ({} : Case) == false
#guard exemptionBarred ({ hasExemptionClause := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- keys required, vehicle stolen (P01): all conditions met
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true} == true)

-- keys not required (P01): keys must be required to be left
#guard (exemptionBarred {hasExemptionClause := true} == false)

-- not a parking bailment (P01): only parking or storage bailments
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, isParkingOrStorageBailment := false} == false)

-- vehicle not with bailee (P01): vehicle must be parked with bailee
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, vehicleWithBailee := false} == false)

-- loss not vehicle theft (P01): only theft of the vehicle
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, lossIsTheftOfVehicle := false} == false)

-- keys not required, not theft (P01): two conditions missing
#guard (exemptionBarred {hasExemptionClause := true, lossIsTheftOfVehicle := false} == false)

-- keys required, not bailment, not theft (P01): conditions missing
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, isParkingOrStorageBailment := false, lossIsTheftOfVehicle := false} == false)

-- keys required, not with bailee, not theft (P01): conditions missing
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, vehicleWithBailee := false, lossIsTheftOfVehicle := false} == false)

-- keys not required, not with bailee (P01): conditions missing
#guard (exemptionBarred {hasExemptionClause := true, vehicleWithBailee := false} == false)

-- keys required, not bailment, not with bailee (P01): conditions missing
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, isParkingOrStorageBailment := false, vehicleWithBailee := false} == false)

-- only clause and keys (P01): conditions missing
#guard (exemptionBarred {hasExemptionClause := true, keysRequiredLeftInVehicle := true, isParkingOrStorageBailment := false, vehicleWithBailee := false, lossIsTheftOfVehicle := false} == false)

-- clause only, nothing else (P01): no condition met
#guard (exemptionBarred {hasExemptionClause := true, isParkingOrStorageBailment := false, vehicleWithBailee := false, lossIsTheftOfVehicle := false} == false)

end CaliforniaLaw.CIV.S1630_5
