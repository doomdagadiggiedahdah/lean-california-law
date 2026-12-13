/-!
# Vehicle Code § 23113

Status: **passed**

## The law

Stats. 1999, Ch. 421, Sec. 2 (SB 681, 1999-00 session). In force from 2000-01-01.

**P01** (a) Any person who drops, dumps, deposits, places, or throws, or causes or permits to be dropped, dumped, deposited, placed, or thrown, upon any highway or street any material described in Section 23112 or in subdivision (d) of Section 23114 shall immediately remove the material or cause the material to be removed.

**P02** (b) If the person fails to comply with subdivision (a), the governmental agency responsible for the maintenance of the street or highway on which the material has been deposited may remove the material and collect, by civil action, if necessary, the actual cost of the removal operation in addition to any other damages authorized by law from the person made responsible under subdivision (a).

**P03** (c) A member of the Department of the California Highway Patrol may direct a responsible party to remove the aggregate material described in subdivision (d) of Section 23114 from a highway when that material has escaped or been released from a vehicle.

**P04** (d) Notwithstanding any other provision of law, a government agency described in subdivision (b), the Department of the California Highway Patrol, or the employees or officers of those agencies, may not be held liable for any damage to material, to cargo, or to personal property caused by a negligent act or omission of the employee or officer when the employee or officer is acting within the scope and purpose of subdivision (b) or (c).

**P05** Nothing in this subdivision affects liability for purposes of establishing gross negligence or willful misconduct.

**P06** This subdivision applies to the negligent performance of a ministerial act, and does not affect liability under any provision of law, including liability, if any, derived from the failure to preserve evidence in a civil or criminal action.
-/

/-!
## Choices made where the text is open

- P06 "applies to the negligent performance of a ministerial act": I read it as limiting the immunity to ministerial acts, so a discretionary act gets no immunity from this section. It could instead mean the immunity also covers ministerial acts. Confirm.
- P03 says "responsible party"; the header's chpMayDirectRemoval does not require personResponsible, so I did not.
- P02 requires the person to have failed to comply with (a); I treat "not removed immediately" as failing to comply, with no later cure.
- Whether the immunity covers acts within the scope of (b) or (c) is taken from the header field negligentDamageByAgency.
- agencyImmune when there was no negligent damage by the agency at all: there is nothing to be immune from, so true/false is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P06 'applies to the negligent performance of a ministerial act' is read as limiting immunity to ministerial acts. This is a fair reading.
- 'Other damages authorized by law' in P02 are not modeled; only the actual removal cost is returned.
-/

namespace CaliforniaLaw.VEH.S23113

/-- Where the material is (P01, P03). -/
inductive Place where
  /-- On a highway (P01, P03). -/
  | highway
  /-- On a street that is not a highway (P01). -/
  | streetOnly
  deriving DecidableEq, Repr

/-- Facts about material on a highway or street (VEH 23113). -/
structure Case where
  /-- The material is described in Section 23112 or in Section 23114(d) (P01). Defined elsewhere; one yes/no field. -/
  materialCovered : Bool := false
  /-- Where the material is (P01, P03). -/
  place : Place := Place.highway
  /-- The material is aggregate material described in Section 23114(d) that escaped or was released from a vehicle (P03). -/
  isEscapedAggregate : Bool := false
  /-- The person dropped, dumped, deposited, placed, or threw the material on a highway or street, or caused or permitted it (P01). -/
  personResponsible : Bool := false
  /-- The responsible person immediately removed the material or had it removed (P01, P02). -/
  removedImmediately : Bool := false
  /-- The governmental agency responsible for maintaining the street or highway removed the material (P02). -/
  agencyRemoved : Bool := false
  /-- The agency's actual cost of removal, in cents (P02). -/
  removalCostCents : Nat := 0
  /-- A California Highway Patrol member directed the responsible party to remove the aggregate material (P03). -/
  chpDirectedRemoval : Bool := false
  /-- Damage to material, cargo, or personal property was caused by a negligent act or omission of an agency, CHP, or their employee or officer acting within the scope and purpose of (b) or (c) (P04). -/
  negligentDamageByAgency : Bool := false
  /-- The negligent act was the negligent performance of a ministerial act (not a discretionary one) (P06). -/
  actWasMinisterial : Bool := true
  /-- The agency's conduct amounted to gross negligence or willful misconduct (P05). -/
  grossNegligenceOrWillful : Bool := false
  /-- The claim is for liability from failure to preserve evidence in a civil or criminal action (P06). -/
  failureToPreserveEvidence : Bool := false
  deriving DecidableEq, Repr

/- P01: "Any person who drops, dumps, deposits, places, or throws, or causes or permits ... upon
   any highway or street any material described in Section 23112 or in subdivision (d) of Section
   23114 shall immediately remove the material or cause the material to be removed." -/
/-- Whether the person must immediately remove the material (P01): covered material, and the person dropped it or caused or permitted it. -/
def mustRemoveImmediately (c : Case) : Bool :=
  c.materialCovered && c.personResponsible

/- P02: "If the person fails to comply with subdivision (a), the governmental agency ... may remove
   the material and collect ... the actual cost of the removal operation". -/
/-- Actual removal cost in cents the agency may collect by civil action (P02): the cost if the person failed to comply and the agency removed it, else 0. Does NOT cover other damages authorized by law. -/
def recoverableCostCents (c : Case) : Nat :=
  if mustRemoveImmediately c && !c.removedImmediately && c.agencyRemoved then c.removalCostCents else 0

/- P03: "A member of the Department of the California Highway Patrol may direct a responsible party
   to remove the aggregate material described in subdivision (d) of Section 23114 from a highway
   when that material has escaped or been released from a vehicle." -/
/-- Whether a CHP member may direct the responsible party to remove the material (P03): aggregate material escaped or released from a vehicle, on a highway (not a street only). -/
def chpMayDirectRemoval (c : Case) : Bool :=
  c.isEscapedAggregate && c.place == Place.highway

/- P04: no liability for "damage ... caused by a negligent act or omission".
   P05: "Nothing in this subdivision affects liability for ... gross negligence or willful misconduct."
   P06: "This subdivision applies to the negligent performance of a ministerial act, and does not
   affect liability ... derived from the failure to preserve evidence". -/
/-- Whether the agency, CHP, or their employees are immune from liability for the negligent damage (P04-P06): applies to negligent ministerial acts; not for gross negligence or willful misconduct or for failure to preserve evidence. -/
def agencyImmune (c : Case) : Bool :=
  c.negligentDamageByAgency && c.actWasMinisterial &&
  !c.grossNegligenceOrWillful && !c.failureToPreserveEvidence

#guard mustRemoveImmediately ({} : Case) = false
#guard mustRemoveImmediately { materialCovered := true, personResponsible := true } = true
#guard mustRemoveImmediately { materialCovered := true } = false
#guard mustRemoveImmediately { personResponsible := true } = false
#guard mustRemoveImmediately { materialCovered := true, personResponsible := true, place := Place.streetOnly } = true
#guard recoverableCostCents { materialCovered := true, personResponsible := true, agencyRemoved := true, removalCostCents := 12345 } = 12345
#guard recoverableCostCents { materialCovered := true, personResponsible := true, agencyRemoved := true, removedImmediately := true, removalCostCents := 12345 } = 0
#guard recoverableCostCents { materialCovered := true, personResponsible := true, agencyRemoved := false, removalCostCents := 12345 } = 0
#guard recoverableCostCents { materialCovered := false, personResponsible := true, agencyRemoved := true, removalCostCents := 12345 } = 0
#guard chpMayDirectRemoval { isEscapedAggregate := true } = true
#guard chpMayDirectRemoval { isEscapedAggregate := true, place := Place.streetOnly } = false
#guard chpMayDirectRemoval ({} : Case) = false
#guard agencyImmune { negligentDamageByAgency := true } = true
#guard agencyImmune { negligentDamageByAgency := true, grossNegligenceOrWillful := true } = false
#guard agencyImmune { negligentDamageByAgency := true, failureToPreserveEvidence := true } = false
#guard agencyImmune { negligentDamageByAgency := true, actWasMinisterial := false } = false
#guard agencyImmune ({} : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered material dumped on highway (P01): must remove
#guard (mustRemoveImmediately { materialCovered := true, personResponsible := true, place := Place.highway } == true)

-- covered material on street (P01): highway or street
#guard (mustRemoveImmediately { materialCovered := true, personResponsible := true, place := Place.streetOnly } == true)

-- material not covered (P01): only 23112 / 23114(d) material
#guard (mustRemoveImmediately { materialCovered := false, personResponsible := true } == false)

-- person not responsible (P01): did not drop or cause it
#guard (mustRemoveImmediately { materialCovered := true, personResponsible := false } == false)

-- agency removes after failure (P02): actual cost
#guard (recoverableCostCents { materialCovered := true, personResponsible := true, removedImmediately := false, agencyRemoved := true, removalCostCents := 12345 } == 12345)

-- agency removes on street (P02): street or highway
#guard (recoverableCostCents { materialCovered := true, personResponsible := true, place := Place.streetOnly, agencyRemoved := true, removalCostCents := 50000 } == 50000)

-- person removed immediately (P02): no failure to comply
#guard (recoverableCostCents { materialCovered := true, personResponsible := true, removedImmediately := true, agencyRemoved := true, removalCostCents := 12345 } == 0)

-- agency did not remove (P02): no removal cost
#guard (recoverableCostCents { materialCovered := true, personResponsible := true, agencyRemoved := false, removalCostCents := 12345 } == 0)

-- uncovered material removed by agency (P01 P02): no duty under (a)
#guard (recoverableCostCents { materialCovered := false, personResponsible := true, agencyRemoved := true, removalCostCents := 12345 } == 0)

-- CHP aggregate on highway (P03): aggregate escaped on highway
#guard (chpMayDirectRemoval { isEscapedAggregate := true, place := Place.highway } == true)

-- CHP aggregate on street only (P03): highway only
#guard (chpMayDirectRemoval { isEscapedAggregate := true, place := Place.streetOnly } == false)

-- CHP non-aggregate (P03): only escaped aggregate
#guard (chpMayDirectRemoval { isEscapedAggregate := false, place := Place.highway, materialCovered := true } == false)

-- immune for negligent ministerial act (P04 P06): negligence within scope
#guard (agencyImmune { negligentDamageByAgency := true, actWasMinisterial := true } == true)

-- gross negligence (P05): not affected
#guard (agencyImmune { negligentDamageByAgency := true, grossNegligenceOrWillful := true } == false)

-- non-ministerial act (P06): applies to ministerial acts
#guard (agencyImmune { negligentDamageByAgency := true, actWasMinisterial := false } == false)

-- failure to preserve evidence (P06): does not affect that liability
#guard (agencyImmune { negligentDamageByAgency := true, failureToPreserveEvidence := true } == false)

end CaliforniaLaw.VEH.S23113
