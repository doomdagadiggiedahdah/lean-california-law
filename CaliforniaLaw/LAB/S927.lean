/-!
# Labor Code § 927

Status: **passed**

## The law

Stats. 2024, Ch. 259, Sec. 1 (AB 2602, 2023-24 session). In force from 2025-01-01.

**P01** (a) A provision in an agreement between an individual and any other person for the performance of personal or professional services is unenforceable only as it relates to a new performance, fixed on or after January 1, 2025, by a digital replica of the individual if the provision meets all of the following conditions:

**P02** (1) The provision allows for the creation and use of a digital replica of the individual’s voice or likeness in place of work the individual would otherwise have performed in person.

**P03** (2) (A) Except as provided in subparagraph (B), the provision does not include a reasonably
specific description of the intended uses of the digital replica.

**P04** (B) Failure to include a reasonably specific description of the intended uses of a digital replica does not render the provision unenforceable if the uses are consistent with the terms of the contract for the performance of personal or professional services and the fundamental character of the photography or soundtrack as recorded or performed.

**P05** (3) The individual was not represented in any of the following manners:

**P06** (A) By legal counsel who negotiated on behalf of the individual licensing the individual’s digital replica rights, and the commercial terms are stated clearly and conspicuously in a contract
or other writing signed or initialed by the individual.

**P07** (B) By a labor union representing workers who do the proposed work, and the terms of their collective bargaining agreement expressly addresses uses of digital replicas.

**P08** (b) This section does not affect provisions of a contract other than a provision that falls under subdivision (a) and does not impact, abrogate, or otherwise affect any exclusivity grants contained in, or related to, a provision subject to subdivision (a).

**P09** (c) (1) As used in this section, “digital replica” means a
computer-generated, highly realistic electronic representation that is readily identifiable as the voice or visual likeness of an individual that is embodied in a sound recording, image, audiovisual work, or transmission in which the actual individual either did not actually perform or appear, or the actual individual did perform or appear, but the fundamental character of the performance or appearance has been materially altered.

**P10** (2) “Digital replica” does not include the electronic reproduction, use of a sample of one sound recording or audiovisual work into another, remixing, mastering, or digital remastering of a sound recording or audiovisual work authorized by the copyrightholder.
-/

/-!
## Choices made where the text is open

- P02: I require that the thing be a "digital replica" under (c) in order for the provision to be unenforceable. The condition list in (a) does not say so directly, but (a) is about "a new performance ... by a digital replica".
- P04: the header has one flag for "consistent with the contract terms and the fundamental character of the photography or soundtrack". I read the "and" as both together, inside that one flag.
- P06: I read (3)(A) as counsel AND clear signed terms. If counsel negotiated but the terms are not clear and signed, the individual counts as not represented in manner (A).
- P07: I read (3)(B) as union AND a CBA that expressly addresses digital replicas.
- P01: "new performance, fixed on or after January 1, 2025" uses the header date performanceFixedDate. If the fixing date is unknown the rule cannot be applied.
- P09: "readily identifiable", "highly realistic" and "materially altered" are court questions. I use the header's yes/no flags.
- P10: "authorized by the copyrightholder" is folded into excludedReproduction. A person must decide who checks authorization.
- Individual represented by counsel who negotiated, but commercial terms not stated clearly and conspicuously in a signed/initialed writing: unclear whether this is "represented in" manner (A). Left out.
- Individual represented by a union whose CBA does not expressly address digital replicas: unclear whether this is "represented in" manner (B). Left out.
- Terms clearly stated and signed but no counsel: depends on same reading. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04's two consistency prongs (consistent with the contract terms, and consistent with the fundamental character of the photography or soundtrack) are folded into the single fact usesConsistentWithContract.
- P10's 'authorized by the copyrightholder' is treated as part of excludedReproduction. That is a fair reading of the exclusion.
- P01 limits unenforceability to a 'new performance'. There is no fact for whether the performance is new, as opposed to an existing performance being reused.
- P08 (other provisions and exclusivity grants are unaffected) is only described in the docstring and is not computed.
-/

namespace CaliforniaLaw.LAB.S927

/-- A calendar date. -/
structure Date where
  year : Nat := 2025
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one provision in an agreement for personal or professional services. -/
structure Case where
  /-- The provision is in an agreement between an individual and another person for the performance of personal or professional services (P01). -/
  isServicesAgreement : Bool := true
  /-- Date the new performance by digital replica was fixed (P01). -/
  performanceFixedDate : Date := {}
  /-- The provision allows creating and using a digital replica of the individual's voice or likeness in place of work the individual would otherwise have performed in person (P02). -/
  allowsReplicaInPlaceOfWork : Bool := false
  /-- The representation is computer-generated, highly realistic and readily identifiable as the individual's voice or visual likeness (P09). -/
  highlyRealisticIdentifiable : Bool := false
  /-- The individual did not perform or appear in it, or did but the fundamental character was materially altered (P09). -/
  notActuallyPerformedOrMateriallyAltered : Bool := false
  /-- It is only an electronic reproduction, sample use, remixing, mastering or remastering authorized by the copyright holder, which is excluded from "digital replica" (P10). -/
  excludedReproduction : Bool := false
  /-- The provision includes a reasonably specific description of the intended uses of the replica (P03). -/
  hasSpecificUseDescription : Bool := false
  /-- The intended uses are consistent with the terms of the services contract and the fundamental character of the photography or soundtrack as recorded or performed (P04). -/
  usesConsistentWithContract : Bool := false
  /-- The individual was represented by legal counsel who negotiated the licensing of the digital replica rights on the individual's behalf (P06). -/
  representedByCounsel : Bool := false
  /-- The commercial terms are stated clearly and conspicuously in a contract or writing signed or initialed by the individual (P06). -/
  termsClearAndSigned : Bool := false
  /-- The individual was represented by a labor union representing workers who do the proposed work (P07). -/
  representedByUnion : Bool := false
  /-- The collective bargaining agreement expressly addresses uses of digital replicas (P07). -/
  cbaAddressesReplicas : Bool := false
  deriving DecidableEq, Repr

/- Helper: is the thing a "digital replica"?
   "'digital replica' means a computer-generated, highly realistic electronic representation that is readily identifiable as the voice or visual likeness of an individual ... in which the actual individual either did not actually perform or appear, or ... did perform or appear, but the fundamental character of the performance or appearance has been materially altered."
   "'Digital replica' does not include the electronic reproduction, use of a sample ... remixing, mastering, or digital remastering ... authorized by the copyrightholder." -/
def isDigitalReplica (c : Case) : Bool :=
  c.highlyRealisticIdentifiable && c.notActuallyPerformedOrMateriallyAltered && !c.excludedReproduction

/-- Whether the provision is unenforceable under subdivision (a), only as to the new performance by digital replica (P01-P10). 1 = unenforceable, 0 = not made unenforceable by this section. Does NOT affect other contract provisions or exclusivity grants (P08), nor other grounds of unenforceability. -/
/- "(a) A provision in an agreement between an individual and any other person for the performance of personal or professional services is unenforceable only as it relates to a new performance, fixed on or after January 1, 2025, by a digital replica of the individual if the provision meets all of the following conditions:
   (1) The provision allows for the creation and use of a digital replica ... in place of work the individual would otherwise have performed in person.
   (2)(A) Except as provided in subparagraph (B), the provision does not include a reasonably specific description of the intended uses of the digital replica.
   (B) Failure to include a reasonably specific description ... does not render the provision unenforceable if the uses are consistent with the terms of the contract ... and the fundamental character of the photography or soundtrack as recorded or performed.
   (3) The individual was not represented in any of the following manners: (A) By legal counsel who negotiated ... and the commercial terms are stated clearly and conspicuously in a contract or other writing signed or initialed by the individual. (B) By a labor union ... and the terms of their collective bargaining agreement expressly addresses uses of digital replicas."
   Reading: all of conditions (1), (2), (3) must hold. (2) holds when there is no specific description AND the (B) exception does not apply.
   (3) holds when NEITHER (A) (counsel AND clear signed terms) NOR (B) (union AND CBA addressing replicas) applies.
   The thing must be a digital replica (the definition). -/
def unenforceable (c : Case) : Nat :=
  let dateOk := decide (20250101 ≤ c.performanceFixedDate.year * 10000 + c.performanceFixedDate.month * 100 + c.performanceFixedDate.day)
  let cond2 := !c.hasSpecificUseDescription && !c.usesConsistentWithContract
  let repA := c.representedByCounsel && c.termsClearAndSigned
  let repB := c.representedByUnion && c.cbaAddressesReplicas
  let cond3 := !repA && !repB
  if c.isServicesAgreement && dateOk && isDigitalReplica c && c.allowsReplicaInPlaceOfWork && cond2 && cond3 then 1 else 0

-- Tests
/- Helper: a provision meeting every condition, fixed 2025-01-01. -/
def base : Case := { allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true }

#guard unenforceable base == 1
#guard unenforceable { base with performanceFixedDate := { year := 2024, month := 12, day := 31 } } == 0
#guard unenforceable { base with performanceFixedDate := { year := 2025, month := 1, day := 1 } } == 1
#guard unenforceable { base with performanceFixedDate := { year := 2026, month := 5, day := 9 } } == 1
#guard unenforceable { base with isServicesAgreement := false } == 0
#guard unenforceable { base with allowsReplicaInPlaceOfWork := false } == 0
#guard unenforceable { base with highlyRealisticIdentifiable := false } == 0
#guard unenforceable { base with notActuallyPerformedOrMateriallyAltered := false } == 0
#guard unenforceable { base with excludedReproduction := true } == 0
#guard unenforceable { base with hasSpecificUseDescription := true } == 0
#guard unenforceable { base with usesConsistentWithContract := true } == 0
#guard unenforceable { base with representedByCounsel := true } == 1
#guard unenforceable { base with termsClearAndSigned := true } == 1
#guard unenforceable { base with representedByCounsel := true, termsClearAndSigned := true } == 0
#guard unenforceable { base with representedByUnion := true } == 1
#guard unenforceable { base with representedByUnion := true, cbaAddressesReplicas := true } == 0
#guard unenforceable { base with cbaAddressesReplicas := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, fixed 2025-01-01 (P01 P02 P03 P05 P09): fixed on January 1, 2025, all conditions met
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 1)

-- fixed 2024-12-31 (P01): only new performances fixed on or after January 1, 2025
#guard (unenforceable {performanceFixedDate := {year := 2024, month := 12, day := 31}, allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 0)

-- fixed 2025-01-02 (P01): after January 1, 2025
#guard (unenforceable {performanceFixedDate := {year := 2025, month := 1, day := 2}, allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 1)

-- fixed 2026-06-15 (P01): after January 1, 2025
#guard (unenforceable {performanceFixedDate := {year := 2026, month := 6, day := 15}, allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 1)

-- fixed 2023-06-01 (P01): before January 1, 2025
#guard (unenforceable {performanceFixedDate := {year := 2023, month := 6, day := 1}, allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 0)

-- not a services agreement (P01): applies to agreements for personal or professional services
#guard (unenforceable {isServicesAgreement := false, allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 0)

-- provision does not allow replica in place of work (P02): condition (1) not met
#guard (unenforceable {allowsReplicaInPlaceOfWork := false, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true} == 0)

-- specific use description included (P03): condition (2)(A) not met
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, hasSpecificUseDescription := true} == 0)

-- no description but uses consistent (P04): (2)(B) exception: failure does not render provision unenforceable
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, usesConsistentWithContract := true} == 0)

-- description and consistent (P03 P04): condition (2) not met either way
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, hasSpecificUseDescription := true, usesConsistentWithContract := true} == 0)

-- counsel negotiated and terms signed (P05 P06): represented in manner (A), condition (3) fails
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, representedByCounsel := true, termsClearAndSigned := true} == 0)

-- union with CBA on replicas (P05 P07): represented in manner (B), condition (3) fails
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, representedByUnion := true, cbaAddressesReplicas := true} == 0)

-- both counsel and union (P05 P06 P07): represented, condition (3) fails
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, representedByCounsel := true, termsClearAndSigned := true, representedByUnion := true, cbaAddressesReplicas := true} == 0)

-- excluded reproduction (P10): not a digital replica
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, excludedReproduction := true} == 0)

-- not highly realistic (P09): not a digital replica
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := false, notActuallyPerformedOrMateriallyAltered := true} == 0)

-- actually performed unaltered (P09): not a digital replica
#guard (unenforceable {allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := false} == 0)

-- pre-2025 and represented (P01 P06): fails both date and representation
#guard (unenforceable {performanceFixedDate := {year := 2024, month := 12, day := 31}, allowsReplicaInPlaceOfWork := true, highlyRealisticIdentifiable := true, notActuallyPerformedOrMateriallyAltered := true, representedByCounsel := true, termsClearAndSigned := true} == 0)

-- nothing (P01): provision does not allow a replica
#guard (unenforceable {} == 0)

end CaliforniaLaw.LAB.S927
