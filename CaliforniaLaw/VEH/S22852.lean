/-!
# Vehicle Code § 22852

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 17 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** (a) Whenever an authorized member of a public agency directs the storage of a vehicle, as permitted by this chapter, or upon the storage of a vehicle as permitted under this section (except as provided in subdivision (f) or (g)), the agency or person directing the storage shall provide the vehicle’s registered and legal owners of record, or their agents, with the opportunity for a poststorage hearing to determine the validity of the storage.

**P02** (b) A notice of the storage shall be mailed or personally delivered to the registered and legal owners within 48 hours, excluding weekends and holidays, and shall include all of the following information:

**P03** (1) The name, address, and telephone number of the agency providing the notice.

**P04** (2) The location of the place of storage and description of the vehicle, which shall include, if available, the name or make, the manufacturer, the license plate number, and the mileage.

**P05** (3) The authority and purpose for the removal of the vehicle.

**P06** (4) A statement that, in order to receive their poststorage hearing, the owners, or their agents, shall request the hearing in person, writing, or by telephone within 10 days of the date appearing on the notice.

**P07** (c) The poststorage hearing shall be conducted within 48 hours of the request, excluding weekends and holidays.

**P08** The public agency may authorize its own officer or employee to conduct the hearing if the hearing officer is not the same person who directed the storage of the vehicle.

**P09** (d) Failure of either the registered or legal owner, or his or her agent, to request or to attend a scheduled hearing shall satisfy the poststorage hearing requirement.

**P10** (e) The agency employing the person who directed the storage shall be responsible for the costs incurred for towing and storage if it is determined in the poststorage hearing that reasonable grounds for the storage are not established.

**P11** (f) This section does not apply to vehicles abated under the Abandoned Vehicle Abatement Program pursuant to Sections 22660 to 22668, inclusive, and Section 22710, or to vehicles impounded for investigation pursuant to Section 22655, or to vehicles removed from private property pursuant to Section 22658.

**P12** (g) This section does not apply to abandoned vehicles removed pursuant to Section 22669 that are determined by the public agency to have an estimated value of five hundred dollars ($500) or less.
-/

/-!
## Choices made where the text is open

- P12: "five hundred dollars ($500) or less" is read as 50000 cents or less (exactly $500 is excluded from the hearing duty).
- P10 gives the cost to the agency when "it is determined in the poststorage hearing" that grounds are not established. I return the full tow and storage cost whenever that finding exists and do not separately check that a hearing was required.
- P09: if the owner does not request or attend, the hearing requirement is satisfied; I did not model this (header says it is not covered).
- P01's "or upon the storage of a vehicle as permitted under this section" is taken as part of the one storageDirected fact.
- Agency cost when a hearing found no reasonable grounds but the vehicle fell within an exclusion in (f) or (g): whether P10 still applies.
-/

/-!
## Points a checker marked as unclear or missing

- P12 applies only when the public agency has determined an estimated value. The code defaults estimatedValueCents to 0, so a 22669 abandoned vehicle with no determination is treated as excluded (value <= $500). The facts cannot express 'no determination made'.
- The notice timing and contents (P02-P06), hearing timing (P07), the hearing-officer restriction (P08) and waiver by non-request or non-attendance (P09) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22852

/-- Facts about a vehicle storage and poststorage hearing (VEH 22852). -/
structure Case where
  /-- P01: true if an authorized member of a public agency directed the storage, or the vehicle was stored as permitted under this section. -/
  storageDirected : Bool := false
  /-- P11: true if the vehicle was abated under the Abandoned Vehicle Abatement Program (Sections 22660-22668, 22710). -/
  abatedUnderAbatementProgram : Bool := false
  /-- P11: true if the vehicle was impounded for investigation under Section 22655. -/
  impoundedForInvestigation : Bool := false
  /-- P11: true if the vehicle was removed from private property under Section 22658. -/
  removedFromPrivateProperty : Bool := false
  /-- P12: true if the vehicle is an abandoned vehicle removed under Section 22669. -/
  abandonedRemovedUnder22669 : Bool := false
  /-- P12: the public agency's estimated value of the vehicle, in cents. -/
  estimatedValueCents : Nat := 0
  /-- P10: true if a poststorage hearing was held and it was determined there that reasonable grounds for the storage were not established. -/
  hearingFoundNoReasonableGrounds : Bool := false
  /-- P10: cost of towing and storage incurred, in cents. -/
  towAndStorageCostCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the agency or person directing storage must offer the registered and legal owners a poststorage hearing (P01, P11, P12). Does not cover timing or whether owners attend (P09). -/
/- P01: "the agency or person directing the storage shall provide the vehicle's registered and legal owners of record, or their agents, with the opportunity for a poststorage hearing".
   P11: "This section does not apply to vehicles abated under the Abandoned Vehicle Abatement Program ..., or to vehicles impounded for investigation pursuant to Section 22655, or to vehicles removed from private property pursuant to Section 22658."
   P12: "This section does not apply to abandoned vehicles removed pursuant to Section 22669 that are determined by the public agency to have an estimated value of five hundred dollars ($500) or less."
   $500 or less = 50000 cents or less. -/
def hearingMustBeOffered (c : Case) : Bool :=
  c.storageDirected &&
    !(c.abatedUnderAbatementProgram || c.impoundedForInvestigation || c.removedFromPrivateProperty ||
      (c.abandonedRemovedUnder22669 && decide (c.estimatedValueCents ≤ 50000)))

/-- Cents of towing and storage cost the agency employing the person who directed storage must bear (P10): the full cost if the hearing found no reasonable grounds, else 0. Does not cover who bears the cost otherwise. -/
/- "The agency employing the person who directed the storage shall be responsible for the costs incurred for towing and storage if it is determined in the poststorage hearing that reasonable grounds for the storage are not established." -/
def agencyCostCents (c : Case) : Nat :=
  if c.hearingFoundNoReasonableGrounds then c.towAndStorageCostCents else 0

#guard hearingMustBeOffered { storageDirected := true } == true
#guard hearingMustBeOffered {} == false
#guard hearingMustBeOffered { storageDirected := true, abatedUnderAbatementProgram := true } == false
#guard hearingMustBeOffered { storageDirected := true, impoundedForInvestigation := true } == false
#guard hearingMustBeOffered { storageDirected := true, removedFromPrivateProperty := true } == false
#guard hearingMustBeOffered { storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 50000 } == false
#guard hearingMustBeOffered { storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 50001 } == true
#guard hearingMustBeOffered { storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 49999 } == false
#guard hearingMustBeOffered { storageDirected := true, abandonedRemovedUnder22669 := false, estimatedValueCents := 100 } == true
#guard agencyCostCents { hearingFoundNoReasonableGrounds := true, towAndStorageCostCents := 12345 } == 12345
#guard agencyCostCents { towAndStorageCostCents := 12345 } == 0
#guard agencyCostCents { hearingFoundNoReasonableGrounds := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary directed storage (P01): storage directed, no exception
#guard (hearingMustBeOffered {storageDirected := true} == true)

-- no storage (P01): no storage directed
#guard (hearingMustBeOffered {storageDirected := false} == false)

-- abatement program (P11): excluded by (f)
#guard (hearingMustBeOffered {storageDirected := true, abatedUnderAbatementProgram := true} == false)

-- impounded for investigation (P11): excluded by (f)
#guard (hearingMustBeOffered {storageDirected := true, impoundedForInvestigation := true} == false)

-- removed from private property (P11): excluded by (f)
#guard (hearingMustBeOffered {storageDirected := true, removedFromPrivateProperty := true} == false)

-- 22669 at exactly $500 (P12): $500 or less excluded
#guard (hearingMustBeOffered {storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 50000} == false)

-- 22669 at $499.99 (P12): under $500 excluded
#guard (hearingMustBeOffered {storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 49999} == false)

-- 22669 at $500.01 (P12): over $500 not excluded
#guard (hearingMustBeOffered {storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 50001} == true)

-- not 22669, low value (P12): value exclusion only for 22669 removals
#guard (hearingMustBeOffered {storageDirected := true, abandonedRemovedUnder22669 := false, estimatedValueCents := 100} == true)

-- 22669 high value but private property (P11 P12): (f) excludes regardless
#guard (hearingMustBeOffered {storageDirected := true, abandonedRemovedUnder22669 := true, estimatedValueCents := 100000, removedFromPrivateProperty := true} == false)

-- cost when no reasonable grounds (P10): agency bears full cost
#guard (agencyCostCents {storageDirected := true, hearingFoundNoReasonableGrounds := true, towAndStorageCostCents := 25000} == 25000)

-- cost when grounds established (P10): no agency liability
#guard (agencyCostCents {storageDirected := true, hearingFoundNoReasonableGrounds := false, towAndStorageCostCents := 25000} == 0)

-- cost zero (P10): nothing incurred
#guard (agencyCostCents {storageDirected := true, hearingFoundNoReasonableGrounds := true, towAndStorageCostCents := 0} == 0)

-- cost 1 cent (P10): full cost
#guard (agencyCostCents {storageDirected := true, hearingFoundNoReasonableGrounds := true, towAndStorageCostCents := 1} == 1)

end CaliforniaLaw.VEH.S22852
