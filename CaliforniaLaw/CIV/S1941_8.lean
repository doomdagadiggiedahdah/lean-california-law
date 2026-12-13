/-!
# Civil Code § 1941.8

Status: **passed**

## The law

Stats. 2025, Ch. 547, Sec. 2 (SB 610, 2025-26 session). In force from 2026-01-01.

**P01** (a) Subject to subdivision (e), for any structure intended for human habitation, it shall be the duty of a landlord to undertake one or both of the following actions as may be necessary to remediate any dilapidations that arise as a result of a disaster:

**P02** (1) Removal of debris caused by the disaster.

**P03** (2) Mitigation of hazards arising from the disaster, including, but not limited to, the presence of mold, smoke, smoke residue, smoke odor, ash, asbestos, or water damage.

**P04** (b) Until a determination has been made by a local public health agency or official that the debris from the disaster, including, but not limited to, ash, sludge, or runoff, does not contain toxic substances, the presence of the debris at
a rental unit shall be presumed to render the
rental unit untenantable pursuant to Section 1941.1.

**P05** (c) The landlord shall comply with subdivision (a) within a reasonable time after the property sustains damage, and shall follow any and all cleaning protocols issued by government officials, including contracting with licensed
remediation companies where required.

**P06** If the tenant has provided the landlord with a postal or email address, the landlord shall notify the tenant in writing that the landlord has complied with subdivision (a) and that the tenant may view and, if
requested, obtain copies of any environmental studies, testing, or reports conducted.

**P07** (d) Unless
lawfully terminated by either party, the tenancy shall remain in effect and the tenant shall have the right to return to the rental unit at the same rental rate in effect immediately prior to the disaster as soon as it is safe and practicable.

**P08** (e) Nothing in this section shall require a landlord to rebuild a residential rental property or any portion thereof that has sustained damage as a result of a disaster.

**P09** (f) The rights, obligations, and remedies under this section are cumulative and in addition to any other rights, obligations, or remedies available under federal, state, or local law.

**P10** (g) Nothing in this section preempts any local ordinance from providing for additional protections for tenants or imposing additional obligations on the landlord.

**P11** (h) For purposes of this section, “disaster” means a natural or manmade emergency resulting from an earthquake, flood, fire, riot, storm, drought, plant or animal infestation or disease, pandemic or epidemic disease outbreak, or other natural or manmade disaster for which a state of
emergency has been declared by the President of the United States or the Governor.
-/

/-!
## Choices made where the text is open

- "Reasonable time" for the landlord to comply, and "all cleaning protocols issued by government officials" are not modelled. They are left to a court or officials.
- Does the notice duty in (c) arise only after the landlord has actually complied with (a)? It is modelled as arising whenever the remediation duty exists and the tenant gave an address.
- Does the (b) presumption require the unit to be intended for habitation, or any declared disaster? Only a declared disaster plus debris is required.
- Does the (d) right to return require a declared disaster? It is applied as the header describes it, with only the termination and safe-and-practicable conditions checked.
- Is the duty in (a) triggered by dilapidations only, or by debris or hazards alone? Dilapidations from the disaster plus debris or hazards are required.
- The header has no field for compliance with cleaning protocols or timing. If wanted, a person must decide.
- Debris or hazards present but `dilapidationsFromDisaster` false: debris may itself be a dilapidation.
- Dilapidations from a disaster but neither debris nor hazards present: whether any P01 duty exists.
- Presumption of untenantability for a structure not intended for human habitation.
- Right to return at the pre-disaster rent where the event was not a declared disaster.
-/

/-!
## Points a checker marked as unclear or missing

- P11 says 'for which a state of emergency has been declared by the President ... or the Governor'. This may apply to every listed cause (earthquake, fire, flood and so on) or only to 'other natural or manmade disaster'. The code merges everything into one disasterWithDeclaredEmergency flag, which picks the reading that every cause needs a declaration. Under the other reading, a fire with no declared emergency would still be a disaster, and the facts cannot express that case.
- The code requires dilapidationsFromDisaster as well as debris or hazards being present. Disaster debris or hazards at the structure arguably are themselves dilapidations arising from the disaster. If so, the code would deny the duty when debris is present but dilapidationsFromDisaster is false.
- P11 — the code folds the definition into one Bool, disasterWithDeclaredEmergency, so every disaster needs a declared state of emergency. A fair reading is that the declaration clause qualifies only the catch-all 'other natural or manmade disaster'. On that reading, an undeclared earthquake or fire would still count, and the facts cannot express it. The code's reading is also fair.
- P01 'as may be necessary' — there is no fact for whether a particular action is necessary. The code treats debris or hazards being present as enough, which is reasonable.
- P05 (reasonable time, cleaning protocols, licensed remediation companies) is not modeled. The code says so.
-/

namespace CaliforniaLaw.CIV.S1941_8

/-- Facts about one structure, landlord and tenant after a possible disaster. -/
structure Case where
  /-- The structure is intended for human habitation (P01). -/
  intendedForHumanHabitation : Bool := false
  /-- The event is a natural or manmade emergency (earthquake, flood, fire, riot, storm, drought, infestation or disease, pandemic or epidemic, or other) for which the President of the United States or the Governor declared a state of emergency (P11). -/
  disasterWithDeclaredEmergency : Bool := false
  /-- Dilapidations arose as a result of the disaster (P01). -/
  dilapidationsFromDisaster : Bool := false
  /-- Debris caused by the disaster is present (P02). -/
  debrisPresent : Bool := false
  /-- Hazards arising from the disaster are present (mold, smoke, residue, odor, ash, asbestos, water damage, etc.) (P03). -/
  hazardsPresent : Bool := false
  /-- A local public health agency or official has determined the debris (ash, sludge, runoff, etc.) does not contain toxic substances (P04). -/
  publicHealthClearedDebris : Bool := false
  /-- The remedy sought would amount to rebuilding the property or a portion of it (P08). -/
  remedyIsRebuilding : Bool := false
  /-- The tenant gave the landlord a postal or email address (P06). -/
  tenantProvidedAddress : Bool := false
  /-- The tenancy was lawfully terminated by either party (P07). -/
  tenancyLawfullyTerminated : Bool := false
  /-- It is safe and practicable for the tenant to return (P07). -/
  safeAndPracticableToReturn : Bool := false
  /-- Monthly rent in effect immediately before the disaster, in cents (P07). -/
  rentBeforeDisasterCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the landlord has the P01 to P03 duty to remove debris and/or mitigate hazards. False when only
a rebuilding obligation is in question (P08). Does NOT say whether the landlord acted within a reasonable time (P05). -/
-- "Subject to subdivision (e), for any structure intended for human habitation, it shall be the duty of a landlord to undertake one or both of the following actions as may be necessary to remediate any dilapidations that arise as a result of a disaster: (1) Removal of debris caused by the disaster. (2) Mitigation of hazards arising from the disaster ..."
-- "Nothing in this section shall require a landlord to rebuild ..."
-- "disaster" means an emergency ... "for which a state of emergency has been declared by the President of the United States or the Governor."
-- Reading: "as may be necessary" means some debris or hazard must be present.
-- Subdivision (e) only removes rebuilding from the duty; debris removal and hazard mitigation
-- remain a duty even if the remedy sought also includes rebuilding, so remedyIsRebuilding is not a bar.
def landlordHasRemediationDuty (c : Case) : Bool :=
  c.intendedForHumanHabitation && c.disasterWithDeclaredEmergency && c.dilapidationsFromDisaster
    && (c.debrisPresent || c.hazardsPresent)

/-- Whether the debris at the rental unit is presumed to make it untenantable under Section 1941.1 (P04). -/
-- "Until a determination has been made by a local public health agency or official that the debris from the disaster ... does not contain toxic substances, the presence of the debris at a rental unit shall be presumed to render the rental unit untenantable pursuant to Section 1941.1."
-- Reading: needs a declared-emergency disaster (P11) but not the habitation or dilapidation facts.
def presumedUntenantable (c : Case) : Bool :=
  c.disasterWithDeclaredEmergency && c.debrisPresent && !c.publicHealthClearedDebris

/-- Whether the landlord must notify the tenant in writing of compliance and of the right to view and obtain copies of environmental studies (P06). -/
-- "If the tenant has provided the landlord with a postal or email address, the landlord shall notify the tenant in writing that the landlord has complied with subdivision (a) and that the tenant may view and, if requested, obtain copies of any environmental studies, testing, or reports conducted."
-- Reading: only where the subdivision (a) duty exists.
def mustNotifyTenantInWriting (c : Case) : Bool :=
  c.tenantProvidedAddress && landlordHasRemediationDuty c

/-- The monthly rent in cents the tenant pays on returning (the pre-disaster rent), or none if the tenant has no right to return now (tenancy lawfully terminated or not yet safe and practicable) (P07). -/
-- "Unless lawfully terminated by either party, the tenancy shall remain in effect and the tenant shall have the right to return to the rental unit at the same rental rate in effect immediately prior to the disaster as soon as it is safe and practicable."
def rentOnReturnCents (c : Case) : Option Nat :=
  if c.tenancyLawfullyTerminated || !c.safeAndPracticableToReturn then none
  else some c.rentBeforeDisasterCents

def testBase : Case :=
  { intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true,
    dilapidationsFromDisaster := true, debrisPresent := true }

#guard landlordHasRemediationDuty testBase = true
#guard landlordHasRemediationDuty { testBase with remedyIsRebuilding := true, hazardsPresent := true } = true
#guard landlordHasRemediationDuty { testBase with remedyIsRebuilding := true, debrisPresent := false } = false
#guard landlordHasRemediationDuty { testBase with intendedForHumanHabitation := false } = false
#guard landlordHasRemediationDuty { testBase with disasterWithDeclaredEmergency := false } = false
#guard landlordHasRemediationDuty { testBase with debrisPresent := false } = false
#guard landlordHasRemediationDuty { testBase with debrisPresent := false, hazardsPresent := true } = true
#guard presumedUntenantable testBase = true
#guard presumedUntenantable { testBase with publicHealthClearedDebris := true } = false
#guard presumedUntenantable { testBase with debrisPresent := false } = false
#guard mustNotifyTenantInWriting { testBase with tenantProvidedAddress := true } = true
#guard mustNotifyTenantInWriting testBase = false
#guard rentOnReturnCents { testBase with safeAndPracticableToReturn := true, rentBeforeDisasterCents := 150000 } = some 150000
#guard rentOnReturnCents { testBase with safeAndPracticableToReturn := true, tenancyLawfullyTerminated := true } = none
#guard rentOnReturnCents { testBase with rentBeforeDisasterCents := 150000 } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- debris after declared disaster (P01 P02 P11): duty to remove debris
#guard (landlordHasRemediationDuty {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true} == true)

-- hazards after declared disaster (P01 P03 P11): duty to mitigate hazards
#guard (landlordHasRemediationDuty {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, hazardsPresent := true} == true)

-- not for human habitation (P01): structure must be intended for habitation
#guard (landlordHasRemediationDuty {intendedForHumanHabitation := false, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true} == false)

-- no declared emergency (P11): not a disaster as defined
#guard (landlordHasRemediationDuty {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := false, dilapidationsFromDisaster := true, debrisPresent := true} == false)

-- only rebuilding (P01 P08): Subdivision (e) only removes a duty to rebuild. It does not remove the separate duty in (a)(1) to remove disaster debris, and debris is present here. So the landlord still has a remediation duty.
#guard !(landlordHasRemediationDuty {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, remedyIsRebuilding := true} == false)

-- debris not cleared (P04): presumed until health agency determination
#guard (presumedUntenantable {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true} == true)

-- debris cleared by health official (P04): determination ends presumption
#guard (presumedUntenantable {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, publicHealthClearedDebris := true} == false)

-- no debris (P04): presumption concerns debris
#guard (presumedUntenantable {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, hazardsPresent := true} == false)

-- debris without declared emergency (P04 P11): not debris from a disaster
#guard (presumedUntenantable {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := false, debrisPresent := true} == false)

-- notice with address (P06): address given
#guard (mustNotifyTenantInWriting {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, tenantProvidedAddress := true} == true)

-- no address given (P06): notice only if address provided
#guard (mustNotifyTenantInWriting {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, tenantProvidedAddress := false} == false)

-- address but no disaster (P06 P11): no subdivision (a) duty to report on
#guard (mustNotifyTenantInWriting {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := false, dilapidationsFromDisaster := true, debrisPresent := true, tenantProvidedAddress := true} == false)

-- return when safe (P07): same pre-disaster rent
#guard (rentOnReturnCents {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, safeAndPracticableToReturn := true, rentBeforeDisasterCents := 150000} == some 150000)

-- tenancy terminated (P07): unless lawfully terminated
#guard (rentOnReturnCents {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, tenancyLawfullyTerminated := true, safeAndPracticableToReturn := true, rentBeforeDisasterCents := 150000} == (none : Option Nat))

-- not yet safe (P07): return as soon as safe and practicable
#guard (rentOnReturnCents {intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, safeAndPracticableToReturn := false, rentBeforeDisasterCents := 150000} == (none : Option Nat))

-- audit 1 case 0 (whole section): Subdivision (e) only takes rebuilding out of the duty. Here disaster debris and hazards are present, and removing debris and mitigating hazards are not rebuilding, so the (a) duty still applies even though the remedy sought also includes rebuilding.
#guard (landlordHasRemediationDuty { intendedForHumanHabitation := true, disasterWithDeclaredEmergency := true, dilapidationsFromDisaster := true, debrisPresent := true, hazardsPresent := true, remedyIsRebuilding := true } == true)

end CaliforniaLaw.CIV.S1941_8
