/-!
# Commercial Code § 3105

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 12 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) “Issue” means:
(1) the first delivery of an instrument by the maker or drawer, whether to a holder or nonholder, for the purpose of giving rights on the instrument to any person; or

**P02** (2) if agreed by the payee, the first transmission by the drawer to the payee of an image of an item and information derived from the item that enables the depositary bank to collect the item by transferring or presenting under federal law an electronic check.

**P03** (b) An unissued instrument, or an unissued incomplete instrument that is completed, is
binding on the maker or drawer, but nonissuance is a defense.

**P04** An instrument that is conditionally issued or is issued for a special purpose is binding on the maker or drawer, but failure of the condition or special purpose to be fulfilled is a defense.

**P05** (c) “Issuer” applies to issued and unissued instruments and means a maker or drawer of an instrument.
-/

/-!
## Choices made where the text is open

- Whether an instrument that is unissued and incomplete-then-completed differs from other unissued ones: we gave both the nonissuance defense, since both are "unissued".
- If conditionalOrSpecialPurposeIssue is true but the instrument is not issued, we still report a defense (nonissuance). Please confirm.
- A case marked as conditionally / special-purpose issued but with neither issue flag (P01, P02) set: whether it counts as unissued (nonissuance defense) or as conditionally issued is contradictory on these facts.
-/

/-!
## Points a checker marked as unclear or missing

- Two things are not given as outputs: that the instrument is 'binding on the maker or drawer' in every case (P03/P04), and the P05 definition of 'issuer' (maker or drawer, issued or unissued). Who is bound, and who counts as issuer, cannot be asked.
- `incompleteInstrumentCompleted` is never used. That is harmless, because P03 gives the same nonissuance defense either way.
-/

namespace CaliforniaLaw.COM.S3105

/-- Facts about one instrument (COM 3105). -/
structure Case where
  /-- True if the maker or drawer made the first delivery of the instrument, to a holder or nonholder, for the purpose of giving rights on it to any person (P01). -/
  firstDeliveryForGivingRights : Bool := false
  /-- True if the payee agreed to electronic presentment and the drawer made the first transmission to the payee of an image of the item and information enabling the depositary bank to collect it as an electronic check under federal law (P02). -/
  payeeAgreedAndFirstElectronicTransmission : Bool := false
  /-- True if the instrument was incomplete when made and has since been completed (P03). -/
  incompleteInstrumentCompleted : Bool := false
  /-- True if the instrument was issued conditionally or for a special purpose (P04). -/
  conditionalOrSpecialPurposeIssue : Bool := false
  /-- True if that condition or special purpose has been fulfilled; only relevant when conditionalOrSpecialPurposeIssue is true (P04). -/
  conditionOrPurposeFulfilled : Bool := false
  deriving DecidableEq, Repr

/-- True if the instrument is "issued" under subdivision (a): either first delivery by maker/drawer for giving rights (P01), or the agreed first electronic transmission (P02). -/
/- "'Issue' means: (1) the first delivery of an instrument by the maker or drawer, whether to a holder or nonholder, for the purpose of giving rights on the instrument to any person; or (2) if agreed by the payee, the first transmission by the drawer to the payee of an image of an item ... electronic check." -/
def isIssued (c : Case) : Bool :=
  c.firstDeliveryForGivingRights || c.payeeAgreedAndFirstElectronicTransmission

/-- True if the maker or drawer has a defense under subdivision (b): nonissuance of an unissued instrument (P03), or failure of the condition or special purpose of a conditionally/special-purpose issued instrument (P04). The instrument is binding on the maker or drawer either way; this does not cover other defenses. -/
/- "An unissued instrument, or an unissued incomplete instrument that is completed, is binding on the maker or drawer, but nonissuance is a defense. An instrument that is conditionally issued or is issued for a special purpose is binding on the maker or drawer, but failure of the condition or special purpose to be fulfilled is a defense."
   Completed or not, an unissued instrument has the nonissuance defense. -/
def hasIssuanceDefense (c : Case) : Bool :=
  !isIssued c || (c.conditionalOrSpecialPurposeIssue && !c.conditionOrPurposeFulfilled)

#guard isIssued { firstDeliveryForGivingRights := true } == true
#guard isIssued { payeeAgreedAndFirstElectronicTransmission := true } == true
#guard isIssued {} == false
#guard hasIssuanceDefense {} == true
#guard hasIssuanceDefense { incompleteInstrumentCompleted := true } == true
#guard hasIssuanceDefense { firstDeliveryForGivingRights := true } == false
#guard hasIssuanceDefense { firstDeliveryForGivingRights := true, conditionalOrSpecialPurposeIssue := true } == true
#guard hasIssuanceDefense { firstDeliveryForGivingRights := true, conditionalOrSpecialPurposeIssue := true, conditionOrPurposeFulfilled := true } == false
#guard hasIssuanceDefense { payeeAgreedAndFirstElectronicTransmission := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened: not issued (P01 P02): no first delivery and no agreed electronic transmission
#guard (isIssued {} == false)

-- first delivery for giving rights (P01): first delivery by maker or drawer to give rights is issue
#guard (isIssued {firstDeliveryForGivingRights := true} == true)

-- agreed electronic transmission (P02): agreed first transmission of image and information is issue
#guard (isIssued {payeeAgreedAndFirstElectronicTransmission := true} == true)

-- both ways of issue (P01 P02): either ground suffices
#guard (isIssued {firstDeliveryForGivingRights := true, payeeAgreedAndFirstElectronicTransmission := true} == true)

-- completed incomplete but never delivered: not issued (P01 P03): completion is not delivery or transmission
#guard (isIssued {incompleteInstrumentCompleted := true} == false)

-- unissued instrument: nonissuance defense (P03): nonissuance is a defense
#guard (hasIssuanceDefense {} == true)

-- unissued incomplete instrument completed: defense (P03): unissued incomplete instrument that is completed is binding but nonissuance is a defense
#guard (hasIssuanceDefense {incompleteInstrumentCompleted := true} == true)

-- issued by delivery, unconditional: no defense (P01 P03): issued and no condition, so neither defense applies
#guard (hasIssuanceDefense {firstDeliveryForGivingRights := true} == false)

-- issued electronically, unconditional: no defense (P02 P03): issued under (a)(2), no condition
#guard (hasIssuanceDefense {payeeAgreedAndFirstElectronicTransmission := true} == false)

-- issued conditionally, condition failed (P01 P04): failure of condition is a defense
#guard (hasIssuanceDefense {firstDeliveryForGivingRights := true, conditionalOrSpecialPurposeIssue := true} == true)

-- issued conditionally, condition fulfilled (P01 P04): condition fulfilled, no failure
#guard (hasIssuanceDefense {firstDeliveryForGivingRights := true, conditionalOrSpecialPurposeIssue := true, conditionOrPurposeFulfilled := true} == false)

-- electronic issue for special purpose, purpose failed (P02 P04): failure of special purpose is a defense
#guard (hasIssuanceDefense {payeeAgreedAndFirstElectronicTransmission := true, conditionalOrSpecialPurposeIssue := true} == true)

-- issued, completed, unconditional: no defense (P01 P03): nonissuance defense only for unissued instruments
#guard (hasIssuanceDefense {firstDeliveryForGivingRights := true, incompleteInstrumentCompleted := true} == false)

-- fulfilled flag without conditional issue (P01 P04): not conditionally issued; issued so no nonissuance defense
#guard (hasIssuanceDefense {firstDeliveryForGivingRights := true, conditionOrPurposeFulfilled := true} == false)

end CaliforniaLaw.COM.S3105
