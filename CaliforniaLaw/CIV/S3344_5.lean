/-!
# Civil Code § 3344.5

Status: **passed**

## The law

Stats. 1993, Ch. 334, Sec. 1 (AB 1117, 1993-94 session). In force from 1994-01-01.

**P01** (a) Any person whose signature is used in violation of, and any candidate for elective office whose election or defeat is expressly advocated in any campaign advertisement that violates, subdivision (b) of Section 115.1 of the Penal Code, shall have a civil cause of action against any person committing the violation.

**P02** (b) If a mass mailing or other printed matter that violates subdivision (b) of Section 115.1 of the Penal Code expressly advocates the election or defeat of
more than one candidate only a person whose signature is used and the candidate or candidates to whom the unauthorized signature directly relates shall have a civil cause of action pursuant to this section.

**P03** (c) Any person bringing a cause of action pursuant to this section may recover damages in an amount of two times the cost of the communication, but not to exceed fifty thousand dollars ($50,000), with regard to which the unauthorized signature was used.

**P04** (d) As used in this section, “signature” means either of the following:

**P05** (1) A handwritten or mechanical signature, or a copy thereof.

**P06** (2) Any representation of a person’s name, including, but not limited to, a printed or typewritten representation, that serves the same purpose as a handwritten or
mechanical signature.
-/

/-!
## Choices made where the text is open

- P01: does a candidate claimant also need the thing used to be a "signature" (isSignature)? I required it for both signer and candidate, since the violation concerns an unauthorized signature.
- P03: "the cost of the communication" is taken as the one cost field given; if a signer is one of several candidates' mailings, whose cost counts is not stated.
- P06: whether a printed name "serves the same purpose as a handwritten or mechanical signature" is for a court; modelled as the single isSignature fact.
- P02: if several candidates are advocated, a candidate whose name is not the one signed gets no claim; a signer always keeps the claim. This is the plain reading of "only a person whose signature is used and the candidate or candidates ...".
- A candidate claimant when isSignature is false but the 115.1(b) violation is given as true: it is unclear whether the "signature" definition limits a candidate's claim.
-/

/-!
## Points a checker marked as unclear or missing

- the code requires isSignature for a candidate's claim as well. A violation of 115.1(b) involves an unauthorized signature, so this is a fair reading.
- P02 limits only a 'mass mailing or other printed matter'. A field states that the communication is printed matter and advocates several candidates, so a non-printed multi-candidate ad has to be entered as advocatesMultipleCandidates=false for the result to be right. The facts do not separate these two conditions.
-/

namespace CaliforniaLaw.CIV.S3344_5

/-- Who is claiming (P01, P02). -/
inductive Claimant where
  /-- A person whose signature was used (P01). -/
  | signer
  /-- A candidate whose election or defeat is expressly advocated in the communication (P01). -/
  | candidate
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a civil claim for an unauthorized signature in campaign material (P01 to P06). -/
structure Case where
  /-- The communication violates Penal Code 115.1(b). Decided under that other section; one yes/no field (P01). -/
  violatesPenalCode115_1b : Bool := false
  /-- Who the claimant is (P01). -/
  claimant : Claimant := Claimant.other
  /-- The thing used is a "signature": handwritten or mechanical signature or copy, or a representation of a name serving the same purpose (P04 to P06). -/
  isSignature : Bool := false
  /-- The mass mailing or printed matter expressly advocates election or defeat of more than one candidate (P02). -/
  advocatesMultipleCandidates : Bool := false
  /-- The unauthorized signature directly relates to this claimant candidate (P02). -/
  signatureDirectlyRelatesToClaimant : Bool := false
  /-- Cost of the communication in which the signature was used, in cents (P03). -/
  communicationCostCents : Nat := 0
  deriving DecidableEq, Repr

-- (b) "only a person whose signature is used and the candidate or candidates to whom the
-- unauthorized signature directly relates shall have a civil cause of action"
-- Helper: whether this claimant is a person the section allows to sue.
-- A signer always may; a candidate may unless several candidates are advocated and the
-- signature does not directly relate to this candidate; anyone else may not.
def claimantQualifies (c : Case) : Bool :=
  match c.claimant with
  | Claimant.signer => true
  | Claimant.candidate => !c.advocatesMultipleCandidates || c.signatureDirectlyRelatesToClaimant
  | Claimant.other => false

/-- True if the claimant has a civil cause of action under this section against the person committing the violation. Does NOT cover amount. -/
-- (a) "Any person whose signature is used in violation of, and any candidate for elective office
-- whose election or defeat is expressly advocated in any campaign advertisement that violates,
-- subdivision (b) of Section 115.1 of the Penal Code, shall have a civil cause of action"
-- (d) "'signature' means ... A handwritten or mechanical signature, or a copy thereof ... Any
-- representation of a person's name ... that serves the same purpose"
-- Reading: the thing used must be a signature for both kinds of claimant (plainest reading).
def hasCauseOfAction (c : Case) : Bool :=
  c.violatesPenalCode115_1b && c.isSignature && claimantQualifies c

/-- Maximum damages in cents the claimant may recover: two times the cost of the communication, capped at 5,000,000 cents ($50,000); 0 if there is no cause of action. Does NOT cover other relief. -/
-- (c) "may recover damages in an amount of two times the cost of the communication, but not to
-- exceed fifty thousand dollars ($50,000)"
def maxDamagesCents (c : Case) : Nat :=
  if hasCauseOfAction c then min (2 * c.communicationCostCents) 5000000 else 0

-- Tests
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true } : Case) = true
#guard hasCauseOfAction ({ violatesPenalCode115_1b := false, claimant := Claimant.signer, isSignature := true } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := false } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.other, isSignature := true } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true } : Case) = true
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true, advocatesMultipleCandidates := true } : Case) = false
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true, advocatesMultipleCandidates := true, signatureDirectlyRelatesToClaimant := true } : Case) = true
#guard hasCauseOfAction ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, advocatesMultipleCandidates := true } : Case) = true
#guard maxDamagesCents ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 100000 } : Case) = 200000
#guard maxDamagesCents ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 2500000 } : Case) = 5000000
#guard maxDamagesCents ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 2500001 } : Case) = 5000000
#guard maxDamagesCents ({ violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 2499999 } : Case) = 4999998
#guard maxDamagesCents ({ violatesPenalCode115_1b := true, claimant := Claimant.other, isSignature := true, communicationCostCents := 100 } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signer, violation (P01): signer whose signature used
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true} == true)

-- no violation (P01): requires a 115.1(b) violation
#guard (hasCauseOfAction {claimant := Claimant.signer, isSignature := true} == false)

-- other claimant (P01): not signer or candidate
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.other, isSignature := true} == false)

-- candidate, single candidate (P01): candidate advocated
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true} == true)

-- multiple, candidate not related (P02): only candidates the signature directly relates to
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true, advocatesMultipleCandidates := true} == false)

-- multiple, candidate related (P02): directly related candidate
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true, advocatesMultipleCandidates := true, signatureDirectlyRelatesToClaimant := true} == true)

-- multiple, signer (P02): signer keeps action
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, advocatesMultipleCandidates := true} == true)

-- multiple, other (P02): not signer or candidate
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.other, isSignature := true, advocatesMultipleCandidates := true, signatureDirectlyRelatesToClaimant := true} == false)

-- signer, not a signature (P01 P04): no signature used
#guard (hasCauseOfAction {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := false} == false)

-- damages at cap (P03): 2 x 2500000 = cap
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 2500000} == 5000000)

-- damages one under cap (P03): 2 x 2499999
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 2499999} == 4999998)

-- damages over cap (P03): capped
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 2500001} == 5000000)

-- damages far over cap (P03): capped
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true, communicationCostCents := 10000000} == 5000000)

-- damages zero cost (P03): 2 x 0
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.signer, isSignature := true} == 0)

-- damages no cause (P03): no violation
#guard (maxDamagesCents {claimant := Claimant.signer, isSignature := true, communicationCostCents := 100000} == 0)

-- damages related candidate (P02 P03): 2 x 1000000
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true, advocatesMultipleCandidates := true, signatureDirectlyRelatesToClaimant := true, communicationCostCents := 1000000} == 2000000)

-- damages unrelated candidate (P02 P03): no cause of action
#guard (maxDamagesCents {violatesPenalCode115_1b := true, claimant := Claimant.candidate, isSignature := true, advocatesMultipleCandidates := true, communicationCostCents := 1000000} == 0)

end CaliforniaLaw.CIV.S3344_5
