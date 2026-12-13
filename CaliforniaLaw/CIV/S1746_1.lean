/-!
# Civil Code § 1746.1

Status: **passed**

## The law

Stats. 2005, Ch. 638, Sec. 2 (AB 1179, 2005-06 session). In force from 2006-01-01.

**P01** (a) A person may not sell or rent a video game that has been labeled as a violent video game to a minor.

**P02** (b) Proof that a defendant, or his or her employee or agent, demanded, was shown, and reasonably relied upon evidence that a purchaser or renter of a violent video game was not a minor or that the manufacturer failed to label a violent video game as required pursuant to Section 1746.2 shall be an affirmative defense to any action brought pursuant to this title.

**P03** That
evidence may include, but is not limited to, a driver’s license or an identification card issued to the purchaser or renter by a state or by the Armed Forces of the United States.

**P04** (c) This section shall not apply if the violent video game is sold or rented to a minor by the minor’s parent, grandparent, aunt, uncle, or legal guardian.
-/

/-!
## Choices made where the text is open

- Affirmative defense: I read "not a minor or that the manufacturer failed to label" as an either-or on what the evidence showed, with demanded, shown and relied all required. A court may read it differently.
- Whether the evidence was of a kind that makes reliance "reasonable" (for example a driver's license under P03) is left to a court; it is taken as the given fact reasonablyRelied.
- "Aunt, uncle" is taken to cover any aunt or uncle (including by marriage); the header gives no detail.
-/

/-!
## Points a checker marked as unclear or missing

- P02: the code requires demanded AND shown AND reasonably relied for both branches: evidence of non-minority, or evidence that the manufacturer failed to label. The alternative reading makes the manufacturer's failure to label a separate defense with no demand or reliance needed. Grammatically, 'evidence that ... or that ...' supports the code's reading.
-/

namespace CaliforniaLaw.CIV.S1746_1

/-- Kind of transaction (P01). -/
inductive Transaction where
  /-- A sale. -/
  | sale
  /-- A rental. -/
  | rental
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Relationship of the seller/renter to the minor (P04). -/
inductive Relationship where
  /-- The minor's parent. -/
  | parent
  /-- The minor's grandparent. -/
  | grandparent
  /-- The minor's aunt or uncle. -/
  | auntOrUncle
  /-- The minor's legal guardian. -/
  | legalGuardian
  /-- Anyone else. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about one transaction of a video game (CIV 1746.1). -/
structure Case where
  /-- Sale, rental or other (P01). -/
  transaction : Transaction := Transaction.other
  /-- The game has been labeled as a violent video game (P01). -/
  labeledViolent : Bool := false
  /-- The buyer or renter is a minor (P01). -/
  buyerIsMinor : Bool := false
  /-- Relationship of the person selling or renting to the minor (P04). -/
  sellerRelationship : Relationship := Relationship.none
  /-- The defendant, employee or agent demanded evidence of age or of labeling (P02). -/
  demandedEvidence : Bool := false
  /-- The defendant, employee or agent was shown such evidence (P02). -/
  wasShownEvidence : Bool := false
  /-- The defendant reasonably relied on the evidence (P02). -/
  reasonablyRelied : Bool := false
  /-- The evidence showed the purchaser or renter was not a minor (P02, P03). -/
  evidenceShowedNotMinor : Bool := false
  /-- The evidence showed the manufacturer failed to label the game as required by Section 1746.2 (P02). -/
  evidenceShowedMakerFailedToLabel : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the family exception of P04. -/
def familyExempt (c : Case) : Bool :=
  c.sellerRelationship != Relationship.none

-- "(a) A person may not sell or rent a video game that has been labeled as a violent video game to a minor."
-- "(c) This section shall not apply if the violent video game is sold or rented to a minor by the minor's parent, grandparent, aunt, uncle, or legal guardian."
/--True if the transaction is a sale or rental of a labeled violent video game to a minor and is not within the family exception of P04 (parent, grandparent, aunt, uncle, legal guardian). Ignores the affirmative defense. Does NOT cover remedies. -/
def violatesProhibition (c : Case) : Bool :=
  (c.transaction == Transaction.sale || c.transaction == Transaction.rental)
    && c.labeledViolent && c.buyerIsMinor && !familyExempt c

-- "Proof that a defendant, or his or her employee or agent, demanded, was shown, and reasonably relied upon
-- evidence that a purchaser or renter ... was not a minor or that the manufacturer failed to label ... shall be an affirmative defense"
-- Reading: demanded AND shown AND relied, and the evidence showed (not a minor OR maker failed to label).
/--True if the defendant proved demanding, being shown, and reasonably relying on evidence that the purchaser or renter was not a minor or that the manufacturer failed to label the game (P02). Does NOT decide whether the prohibition was otherwise violated. -/
def hasAffirmativeDefense (c : Case) : Bool :=
  c.demandedEvidence && c.wasShownEvidence && c.reasonablyRelied
    && (c.evidenceShowedNotMinor || c.evidenceShowedMakerFailedToLabel)

#guard violatesProhibition { transaction := .sale, labeledViolent := true, buyerIsMinor := true } = true
#guard violatesProhibition { transaction := .rental, labeledViolent := true, buyerIsMinor := true } = true
#guard violatesProhibition { transaction := .other, labeledViolent := true, buyerIsMinor := true } = false
#guard violatesProhibition { transaction := .sale, labeledViolent := false, buyerIsMinor := true } = false
#guard violatesProhibition { transaction := .sale, labeledViolent := true, buyerIsMinor := false } = false
#guard violatesProhibition { transaction := .sale, labeledViolent := true, buyerIsMinor := true, sellerRelationship := .auntOrUncle } = false
#guard violatesProhibition { transaction := .sale, labeledViolent := true, buyerIsMinor := true, sellerRelationship := .legalGuardian } = false
#guard hasAffirmativeDefense { demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedNotMinor := true } = true
#guard hasAffirmativeDefense { demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedMakerFailedToLabel := true } = true
#guard hasAffirmativeDefense { demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := false, evidenceShowedNotMinor := true } = false
#guard hasAffirmativeDefense { demandedEvidence := false, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedNotMinor := true } = false
#guard hasAffirmativeDefense { demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sale to minor by stranger (P01): prohibited sale
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := true, buyerIsMinor := true} == true)

-- rental to minor (P01): prohibited rental
#guard (violatesProhibition {transaction := Transaction.rental, labeledViolent := true, buyerIsMinor := true} == true)

-- other transaction (P01): only sale or rent
#guard (violatesProhibition {transaction := Transaction.other, labeledViolent := true, buyerIsMinor := true} == false)

-- not labeled (P01): must be labeled violent
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := false, buyerIsMinor := true} == false)

-- adult buyer (P01): must be a minor
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := true, buyerIsMinor := false} == false)

-- parent sells (P04): family exception
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := true, buyerIsMinor := true, sellerRelationship := Relationship.parent} == false)

-- grandparent rents (P04): family exception
#guard (violatesProhibition {transaction := Transaction.rental, labeledViolent := true, buyerIsMinor := true, sellerRelationship := Relationship.grandparent} == false)

-- aunt sells (P04): family exception
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := true, buyerIsMinor := true, sellerRelationship := Relationship.auntOrUncle} == false)

-- guardian sells (P04): family exception
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := true, buyerIsMinor := true, sellerRelationship := Relationship.legalGuardian} == false)

-- violation despite defense facts (P01 P02): violatesProhibition ignores defense
#guard (violatesProhibition {transaction := Transaction.sale, labeledViolent := true, buyerIsMinor := true, demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedNotMinor := true} == true)

-- full defense age (P02 P03): all elements
#guard (hasAffirmativeDefense {demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedNotMinor := true} == true)

-- full defense label (P02): label failure alternative
#guard (hasAffirmativeDefense {demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedMakerFailedToLabel := true} == true)

-- not demanded (P02): must demand
#guard (hasAffirmativeDefense {demandedEvidence := false, wasShownEvidence := true, reasonablyRelied := true, evidenceShowedNotMinor := true} == false)

-- not shown (P02): must be shown
#guard (hasAffirmativeDefense {demandedEvidence := true, wasShownEvidence := false, reasonablyRelied := true, evidenceShowedNotMinor := true} == false)

-- not reasonably relied (P02): must reasonably rely
#guard (hasAffirmativeDefense {demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := false, evidenceShowedNotMinor := true} == false)

-- evidence shows nothing (P02): evidence must show not minor or failure to label
#guard (hasAffirmativeDefense {demandedEvidence := true, wasShownEvidence := true, reasonablyRelied := true} == false)

end CaliforniaLaw.CIV.S1746_1
