/-!
# Vehicle Code § 22524

Status: **passed**

## The law

Stats. 1988, Ch. 1267, Sec. 7. In force from 1989-07-01.

**P01** (a) The abandonment of any vehicle in a manner as provided in Section 22523 shall constitute a prima facie presumption that the last registered owner of record is responsible for the abandonment and is thereby liable for the cost of removal and disposition of the vehicle.

**P02** (b) An owner who has made a bona fide sale or transfer of a vehicle and has delivered possession of the vehicle to a purchaser may overcome the presumption prescribed in subdivision (a) by demonstrating that he or she has complied with Section 5900 or
providing other proof satisfactory to the court.

**P03** (c) This section shall become operative on July 1, 1989.
-/

/-!
## Choices made where the text is open

- P02: "complied with Section 5900 or providing other proof satisfactory to the court" is read as: the owner must have made a bona fide sale or transfer AND delivered possession, AND (shown compliance with 5900 OR other satisfactory proof). The court's satisfaction is an input fact.
- P03: the section is read as having no effect for abandonments before July 1, 1989 (presumption none). Whether the date that matters is the abandonment, the removal or the proceeding is not stated.
- The text says the presumption is "prima facie" but does not say who bears the burden after it is overcome; not modelled.
- Abandonment before July 1, 1989: P03 sets when the section becomes operative, but does not say whether it turns on the date of abandonment or of the proceeding.
-/

/-!
## Points a checker marked as unclear or missing

- P03 makes the section operative on July 1, 1989. Keying that date to the abandonment date is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22524

/-- Result of the presumption about who is responsible for an abandoned vehicle (P01, P02). -/
inductive Presumption where
  /-- No presumption arises against this person. -/
  | none
  /-- The last registered owner is presumed responsible and liable for removal and disposition costs (P01). -/
  | presumedLiable
  /-- The presumption arose but was overcome (P02). -/
  | overcome
  deriving DecidableEq, Repr

/-- An abandoned vehicle and its last registered owner of record (P01-P03). -/
structure Case where
  /-- The vehicle was abandoned in a manner provided in Section 22523 (P01). -/
  abandonedPer22523 : Bool := false
  /-- The person is the last registered owner of record (P01). -/
  isLastRegisteredOwner : Bool := false
  /-- The abandonment occurred on or after July 1, 1989 (P03). -/
  onOrAfterJuly1_1989 : Bool := true
  /-- The owner made a bona fide sale or transfer of the vehicle (P02). -/
  bonaFideSaleOrTransfer : Bool := false
  /-- The owner delivered possession of the vehicle to the purchaser (P02). -/
  deliveredPossession : Bool := false
  /-- The owner demonstrated compliance with Section 5900 (P02). -/
  compliedWith5900 : Bool := false
  /-- The owner provided other proof satisfactory to the court (P02). -/
  otherProofSatisfactoryToCourt : Bool := false
  deriving DecidableEq, Repr

/-- Whether the presumption arises and whether it is overcome (P01-P03). Does NOT decide the
amount of costs. -/
/- (a): "The abandonment of any vehicle in a manner as provided in Section 22523 shall
constitute a prima facie presumption that the last registered owner of record is responsible".
(b): "An owner who has made a bona fide sale or transfer of a vehicle and has delivered
possession of the vehicle to a purchaser may overcome the presumption ... by demonstrating that
he or she has complied with Section 5900 or providing other proof satisfactory to the court."
(c): operative July 1, 1989. -/
def presumptionStatus (c : Case) : Presumption :=
  if !(c.abandonedPer22523 && c.isLastRegisteredOwner && c.onOrAfterJuly1_1989) then Presumption.none
  else if c.bonaFideSaleOrTransfer && c.deliveredPossession &&
      (c.compliedWith5900 || c.otherProofSatisfactoryToCourt)
  then Presumption.overcome
  else Presumption.presumedLiable

def liableCase : Case := { abandonedPer22523 := true, isLastRegisteredOwner := true }

#guard presumptionStatus {} == Presumption.none
#guard presumptionStatus liableCase == Presumption.presumedLiable
#guard presumptionStatus { liableCase with abandonedPer22523 := false } == Presumption.none
#guard presumptionStatus { liableCase with isLastRegisteredOwner := false } == Presumption.none
#guard presumptionStatus { liableCase with onOrAfterJuly1_1989 := false } == Presumption.none
#guard presumptionStatus { liableCase with bonaFideSaleOrTransfer := true, deliveredPossession := true, compliedWith5900 := true } == Presumption.overcome
#guard presumptionStatus { liableCase with bonaFideSaleOrTransfer := true, deliveredPossession := true, otherProofSatisfactoryToCourt := true } == Presumption.overcome
#guard presumptionStatus { liableCase with bonaFideSaleOrTransfer := true, deliveredPossession := true } == Presumption.presumedLiable
#guard presumptionStatus { liableCase with bonaFideSaleOrTransfer := true, compliedWith5900 := true } == Presumption.presumedLiable
#guard presumptionStatus { liableCase with deliveredPossession := true, compliedWith5900 := true } == Presumption.presumedLiable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- abandoned, last owner (P01): prima facie presumption
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true} == Presumption.presumedLiable)

-- not abandoned (P01): no abandonment
#guard (presumptionStatus {isLastRegisteredOwner := true} == Presumption.none)

-- not last owner (P01): presumption is against last registered owner
#guard (presumptionStatus {abandonedPer22523 := true} == Presumption.none)

-- sale, delivery, 5900 (P02): overcome
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, deliveredPossession := true, compliedWith5900 := true} == Presumption.overcome)

-- sale, delivery, other proof (P02): other satisfactory proof
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, deliveredPossession := true, otherProofSatisfactoryToCourt := true} == Presumption.overcome)

-- both proofs (P02): either suffices
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, deliveredPossession := true, compliedWith5900 := true, otherProofSatisfactoryToCourt := true} == Presumption.overcome)

-- sale and delivery, no proof (P02): must demonstrate 5900 or other proof
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, deliveredPossession := true} == Presumption.presumedLiable)

-- no delivery (P02): must have delivered possession
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, compliedWith5900 := true} == Presumption.presumedLiable)

-- no bona fide sale (P02): must have bona fide sale or transfer
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, deliveredPossession := true, compliedWith5900 := true} == Presumption.presumedLiable)

-- no delivery, other proof (P02): delivery missing
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, otherProofSatisfactoryToCourt := true} == Presumption.presumedLiable)

-- proof only, no sale or delivery (P02): only an owner who sold and delivered may overcome
#guard (presumptionStatus {abandonedPer22523 := true, isLastRegisteredOwner := true, compliedWith5900 := true, otherProofSatisfactoryToCourt := true} == Presumption.presumedLiable)

-- not abandoned with full proof (P01 P02): presumption never arose
#guard (presumptionStatus {isLastRegisteredOwner := true, bonaFideSaleOrTransfer := true, deliveredPossession := true, compliedWith5900 := true} == Presumption.none)

-- not last owner with full proof (P01 P02): presumption never arose
#guard (presumptionStatus {abandonedPer22523 := true, bonaFideSaleOrTransfer := true, deliveredPossession := true, otherProofSatisfactoryToCourt := true} == Presumption.none)

end CaliforniaLaw.VEH.S22524
