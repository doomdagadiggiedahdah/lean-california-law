/-!
# Code of Civil Procedure § 373.5

Status: **passed**

## The law

Stats. 1961, Ch. 435. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** If under the terms of a written instrument, or otherwise, a person or persons of a designated class who are not ascertained or who are not in being, or a person or persons who are unknown, may be or may become legally or equitably interested in any property, real or personal, the court in which any action, petition or proceeding of any kind relative to or affecting the property is pending, may, upon the representation of any party thereto, or of any person interested, appoint a suitable person to appear and act therein as guardian ad litem of the person or persons not ascertained, not in being, or who are unknown; and the judgment, order or decree in the proceedings, made
after the appointment, shall be conclusive upon all persons for whom the guardian ad litem was appointed.

**P02** The guardian ad litem shall have power, with the approval of the court in which the action, petition or proceeding is pending, to compromise the same, to agree to the order or judgment to be entered therein for or against the persons for whom the guardian ad litem was appointed, and to satisfy any judgment or order in favor of the persons, or release, or discharge any claim of the persons pursuant to the compromise.

**P03** The court shall have the same power with respect to the money or other property to be paid or delivered under such order or judgment as is provided in Section 372 of this code.

**P04** The reasonable expenses of the guardian ad litem, including compensation and counsel fees, shall be determined by the court and paid as it may order, either out of the property or by plaintiff or petitioner.

**P05** If the expenses are to be
paid by the plaintiff or petitioner, execution therefor may issue in the name of the guardian ad litem.
-/

/-!
## Choices made where the text is open

- Who counts as a "suitable person" is left to the court; the rule only says the court may appoint once the facts are met, and does not model suitability.
- Section 372 (P03) is not in the files, so the court's power over money or property paid under the order is not modelled.
- Whether an order made after an appointment is conclusive when the facts supporting appointment (pending proceeding, property, unknown persons, representation) are recorded as absent.
- Whether the court may appoint on its own motion without any representation (P01 says "upon the representation"; tested as required, but other readings exist only if the court acts sua sponte).
-/

/-!
## Points a checker marked as unclear or missing

- The appointment's 'suitable person' requirement and the court's discretion ('may') are not modeled. courtMayAppointGuardian only reports that the power exists, which is a fair reading.
- P03-P05 (Section 372 power over proceeds, the court setting GAL expenses paid from the property or by the plaintiff/petitioner, execution in the GAL's name) are not modeled at all.
-/

namespace CaliforniaLaw.CCP.S373_5

/-- Facts about one pending proceeding concerning property (CCP 373.5). -/
structure Case where
  /-- An action, petition or proceeding relating to or affecting the property is pending
  in the court (P01). -/
  proceedingPending : Bool := false
  /-- The property is real or personal property (P01). -/
  concernsProperty : Bool := false
  /-- Some person or persons of a designated class not ascertained or not in being, or
  some unknown person or persons, may be or become legally or equitably interested in the
  property (P01). -/
  unascertainedOrUnknownInterested : Bool := false
  /-- A party or a person interested made a representation asking for a guardian ad
  litem (P01). -/
  representationMade : Bool := false
  /-- The court has appointed a suitable person as guardian ad litem (P01). -/
  guardianAppointed : Bool := false
  /-- The judgment, order or decree in question was made after the appointment (P01). -/
  orderMadeAfterAppointment : Bool := false
  /-- The court approved the compromise, agreed order or judgment, satisfaction, release
  or discharge (P02). -/
  courtApprovedAct : Bool := false
  deriving DecidableEq, Repr

/-- True if the court may appoint a guardian ad litem for the absent or unknown persons.
It does NOT cover who pays the guardian's expenses (the court decides, P04). -/
-- "the court in which any action, petition or proceeding of any kind relative to or
-- affecting the property is pending, may, upon the representation of any party thereto, or
-- of any person interested, appoint a suitable person to appear and act therein as
-- guardian ad litem"
def courtMayAppointGuardian (c : Case) : Bool :=
  c.proceedingPending && c.concernsProperty && c.unascertainedOrUnknownInterested
    && c.representationMade

/-- True if the judgment, order or decree is conclusive on all persons the guardian ad
litem was appointed for (appointed, and order made after the appointment). -/
-- "the judgment, order or decree in the proceedings, made after the appointment, shall be
-- conclusive upon all persons for whom the guardian ad litem was appointed."
def orderConclusiveOnAbsentPersons (c : Case) : Bool :=
  c.guardianAppointed && c.orderMadeAfterAppointment

/-- True if the guardian ad litem has power to compromise the proceeding, agree to the
judgment, satisfy a judgment, or release or discharge claims under the compromise: a
guardian is appointed and the court approved. -/
-- "The guardian ad litem shall have power, with the approval of the court ..., to
-- compromise the same, to agree to the order or judgment ..."
def guardianMayCompromise (c : Case) : Bool :=
  c.guardianAppointed && c.courtApprovedAct

#guard courtMayAppointGuardian { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true } = true
#guard courtMayAppointGuardian { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true } = false
#guard courtMayAppointGuardian { proceedingPending := true, concernsProperty := true, representationMade := true } = false
#guard courtMayAppointGuardian { concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true } = false
#guard courtMayAppointGuardian { proceedingPending := true, unascertainedOrUnknownInterested := true, representationMade := true } = false
#guard orderConclusiveOnAbsentPersons { guardianAppointed := true, orderMadeAfterAppointment := true } = true
#guard orderConclusiveOnAbsentPersons { guardianAppointed := true } = false
#guard orderConclusiveOnAbsentPersons { orderMadeAfterAppointment := true } = false
#guard guardianMayCompromise { guardianAppointed := true, courtApprovedAct := true } = true
#guard guardianMayCompromise { guardianAppointed := true } = false
#guard guardianMayCompromise { courtApprovedAct := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all appointment conditions met (P01): pending proceeding about property, unknown/unascertained interested persons, representation made: court may appoint
#guard (courtMayAppointGuardian { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true } == true)

-- no representation made (P01): appointment is 'upon the representation of any party ... or of any person interested'
#guard (courtMayAppointGuardian { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := false } == false)

-- no pending proceeding (P01): the court in which the proceeding is pending is the one that may appoint
#guard (courtMayAppointGuardian { proceedingPending := false, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true } == false)

-- no unknown or unascertained persons (P01): guardian is for persons not ascertained, not in being, or unknown
#guard (courtMayAppointGuardian { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := false, representationMade := true } == false)

-- not about property (P01): the interest must be in property, real or personal
#guard (courtMayAppointGuardian { proceedingPending := true, concernsProperty := false, unascertainedOrUnknownInterested := true, representationMade := true } == false)

-- nothing at all (P01): no condition met
#guard (courtMayAppointGuardian {} == false)

-- order after appointment is conclusive (P01): judgment made after the appointment shall be conclusive
#guard (orderConclusiveOnAbsentPersons { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := true, orderMadeAfterAppointment := true } == true)

-- order before appointment not conclusive (P01): only orders made after the appointment are made conclusive
#guard (orderConclusiveOnAbsentPersons { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := true, orderMadeAfterAppointment := false } == false)

-- no guardian appointed, not conclusive (P01): conclusive only on persons for whom a guardian was appointed
#guard (orderConclusiveOnAbsentPersons { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := false, orderMadeAfterAppointment := false } == false)

-- guardian with court approval may compromise (P02): power exists with the approval of the court
#guard (guardianMayCompromise { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := true, orderMadeAfterAppointment := true, courtApprovedAct := true } == true)

-- guardian without court approval (P02): power only with the approval of the court
#guard (guardianMayCompromise { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := true, orderMadeAfterAppointment := true, courtApprovedAct := false } == false)

-- court approval but no guardian (P02): the power belongs to the guardian ad litem; none appointed
#guard (guardianMayCompromise { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := false, courtApprovedAct := true } == false)

-- compromise power does not depend on timing of an order (P02): P02 requires only the guardian and court approval
#guard (guardianMayCompromise { proceedingPending := true, concernsProperty := true, unascertainedOrUnknownInterested := true, representationMade := true, guardianAppointed := true, orderMadeAfterAppointment := false, courtApprovedAct := true } == true)

end CaliforniaLaw.CCP.S373_5
