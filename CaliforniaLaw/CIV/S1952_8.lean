/-!
# Civil Code § 1952.8

Status: **passed**

## The law

Stats. 1976, Ch. 1030. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** On and after the effective date of this section, no owner of a gasoline service station shall enter into a lease with any person for the leasing of the station for the purpose of operating a gasoline service station, unless (a) the station is equipped with a vapor control system for the control of gasoline vapor emissions during gasoline marketing operations, including storage, transport, and transfer operations, if such vapor control system is required by law or by any rule or regulation of the State Air Resources Board or of the air pollution control district in which the station is located or (b) no vapor control system has been certified by the board prior to the date of the lease.

**P02** A lease entered into in violation of this section shall be voidable at the option of the lessee.
-/

/-!
## Choices made where the text is open

- Clause (a) "equipped ... if such vapor control system is required": I read it as satisfied if the station is equipped OR no system is required. The text could also mean (a) needs an actual requirement plus equipment.
- Clause (b) "no vapor control system has been certified ... prior to the date of the lease": taken as the header's systemCertifiedBeforeLease being false.
- Whether the statute's "or" between (a) and (b) means either one alone saves the lease: I read it so.
- "On and after the effective date": the exact effective date is not in the files; the header's leaseCoveredByTiming covers it.
- No vapor control system required, station not equipped, and a system certified before the lease: whether clause (a) is satisfied when no system is required ("equipped ... if such vapor control system is required") is open to two readings.
-/

/-!
## Points a checker marked as unclear or missing

- condition (a) 'equipped with a vapor control system ... if such vapor control system is required' is read by the code as 'equipped OR not required'. That is the natural reading of the conditional, and it matches mine.
- leaseCoveredByTiming combines three separate scope conditions: an owner of a gas station, a lease for the purpose of operating a gasoline service station, and a lease entered on or after the effective date. None of them can be tested separately, but the outcome is the same as long as the caller sets the flag correctly.
-/

namespace CaliforniaLaw.CIV.S1952_8

/-- Facts about one lease of a gasoline service station (P01-P02). -/
structure Case where
  /-- The owner entered into the lease for the purpose of operating a gasoline service station, on or after the section's effective date (P01). -/
  leaseCoveredByTiming : Bool := true
  /-- A vapor control system is required by law or by rule or regulation of the State Air Resources Board or the local air pollution control district (P01). -/
  vaporControlRequired : Bool := false
  /-- The station is equipped with a vapor control system for controlling gasoline vapor emissions (P01). -/
  stationEquipped : Bool := false
  /-- The Board had certified a vapor control system before the date of the lease (P01). -/
  systemCertifiedBeforeLease : Bool := false
  deriving DecidableEq, Repr

/-- Whether the lease is voidable at the lessee's option (P02): the lease is covered, and neither (a) the station is equipped when a system is required (a system is not required counts as satisfied only if no requirement exists), nor (b) no system had been certified before the lease date. -/
-- "no owner ... shall enter into a lease ... unless (a) the station is equipped with a vapor
-- control system ... if such vapor control system is required by law or by any rule or regulation
-- ... or (b) no vapor control system has been certified by the board prior to the date of the
-- lease." "A lease entered into in violation of this section shall be voidable at the option of the lessee."
-- (a) is read as: equipped, or no system is required. Either (a) or (b) saves the lease.
def leaseVoidableByLessee (c : Case) : Bool :=
  let a := c.stationEquipped || !c.vaporControlRequired
  let b := !c.systemCertifiedBeforeLease
  c.leaseCoveredByTiming && !(a || b)

#guard leaseVoidableByLessee {} = false
#guard leaseVoidableByLessee { vaporControlRequired := true, systemCertifiedBeforeLease := true } = true
#guard leaseVoidableByLessee { vaporControlRequired := true, systemCertifiedBeforeLease := true, stationEquipped := true } = false
#guard leaseVoidableByLessee { vaporControlRequired := true, systemCertifiedBeforeLease := false } = false
#guard leaseVoidableByLessee { systemCertifiedBeforeLease := true } = false
#guard leaseVoidableByLessee { vaporControlRequired := true, systemCertifiedBeforeLease := true, leaseCoveredByTiming := false } = false
#guard leaseVoidableByLessee { stationEquipped := true, systemCertifiedBeforeLease := true } = false
#guard leaseVoidableByLessee { vaporControlRequired := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- required, unequipped, certified (P01 P02): neither exception met
#guard (leaseVoidableByLessee {vaporControlRequired := true, stationEquipped := false, systemCertifiedBeforeLease := true} == true)

-- required, equipped, certified (P01): exception (a): station equipped
#guard (leaseVoidableByLessee {vaporControlRequired := true, stationEquipped := true, systemCertifiedBeforeLease := true} == false)

-- required, unequipped, none certified (P01): exception (b): no system certified before lease
#guard (leaseVoidableByLessee {vaporControlRequired := true, stationEquipped := false, systemCertifiedBeforeLease := false} == false)

-- not covered by timing (P01): only leases on/after effective date
#guard (leaseVoidableByLessee {leaseCoveredByTiming := false, vaporControlRequired := true, systemCertifiedBeforeLease := true} == false)

-- required, equipped, none certified (P01): both exceptions
#guard (leaseVoidableByLessee {vaporControlRequired := true, stationEquipped := true, systemCertifiedBeforeLease := false} == false)

-- all defaults (P01): no certified system
#guard (leaseVoidableByLessee {} == false)

-- not covered, all bad (P01): not covered
#guard (leaseVoidableByLessee {leaseCoveredByTiming := false, vaporControlRequired := true, stationEquipped := false, systemCertifiedBeforeLease := false} == false)

-- not covered, equipped (P01): not covered
#guard (leaseVoidableByLessee {leaseCoveredByTiming := false, vaporControlRequired := true, stationEquipped := true, systemCertifiedBeforeLease := true} == false)

-- required, unequipped, certified, explicit covered (P01 P02): violation: voidable at lessee's option
#guard (leaseVoidableByLessee {leaseCoveredByTiming := true, vaporControlRequired := true, stationEquipped := false, systemCertifiedBeforeLease := true} == true)

-- not required, unequipped, none certified (P01): exception (b) holds
#guard (leaseVoidableByLessee {vaporControlRequired := false, stationEquipped := false, systemCertifiedBeforeLease := false} == false)

-- not required, equipped, none certified (P01): exception (b) holds
#guard (leaseVoidableByLessee {vaporControlRequired := false, stationEquipped := true, systemCertifiedBeforeLease := false} == false)

-- not required, equipped, certified (P01): station equipped
#guard (leaseVoidableByLessee {vaporControlRequired := false, stationEquipped := true, systemCertifiedBeforeLease := true} == false)

end CaliforniaLaw.CIV.S1952_8
