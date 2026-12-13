/-!
# Commercial Code § 7105

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Upon request of a person entitled under an electronic document of title, the issuer of the electronic document may issue a tangible document of title as a substitute for the electronic document if:

**P02** (1) the person entitled under the electronic document surrenders control of the document to the issuer; and

**P03** (2) the tangible document when issued contains a statement that it is issued in substitution for the electronic document.

**P04** (b) Upon issuance of a tangible document of title in substitution for an electronic document of title in accordance with subdivision (a):

**P05** (1) the electronic document ceases to have any effect or validity; and

**P06** (2) the person that procured issuance of the tangible
document warrants to all subsequent persons entitled under the tangible document that the warrantor was a person entitled under the electronic document when the warrantor surrendered control of the electronic document to the issuer.

**P07** (c) Upon request of a person entitled under a tangible document of title, the issuer of the tangible document may issue an electronic document of title as a substitute for the tangible document if:

**P08** (1) the person entitled under the tangible document surrenders possession of the document to the issuer; and

**P09** (2) the electronic document when issued contains a statement that it is issued in substitution for the tangible document.

**P10** (d) Upon issuance of an electronic document of title in substitution for a tangible document of title in accordance with subdivision (c):

**P11** (1) the tangible document ceases to have any effect or validity; and

**P12** (2) the person that procured issuance of the electronic document warrants to all subsequent persons entitled under the electronic document that the warrantor was a person entitled under the tangible document when the warrantor surrendered possession of the tangible document to the issuer.
-/

/-!
## Choices made where the text is open

- "may issue ... if" is read as: the issuer is permitted exactly when all three conditions hold. The text does not say whether issuing without them is allowed under other law.
- (b) and (d) end the original's effect only "in accordance with" (a) or (c). I read that as all conditions met, including actual entitlement of the requester. If the issuer issues a substitute to a person who was only apparently entitled, does the original still have effect? I say yes.
- Surrender of "control" (electronic) and of "possession" (tangible) are treated as the same single field originalSurrendered.
- The header has no field for whether the request was actually made; I treat the request as part of requestedByPersonEntitled.
-/

/-!
## Points a checker marked as unclear or missing

- The code uses one field, originalSurrendered, for both 'surrender of control' (electronic original) and 'surrender of possession' (tangible original). Read according to direction, this is equivalent.
- The warranty in P06/P12 (the procurer warrants to later persons entitled that it was entitled when it surrendered) is not modeled. No function answers who warrants what.
-/

namespace CaliforniaLaw.COM.S7105

/-- Which way a document of title is being substituted (P01, P07). -/
inductive Direction where
  /-- Electronic document replaced by a tangible one (P01-P06). -/
  | electronicToTangible
  /-- Tangible document replaced by an electronic one (P07-P12). -/
  | tangibleToElectronic
  deriving DecidableEq, Repr

/-- One request to substitute a document of title (P01-P12). -/
structure Case where
  /-- Direction of substitution. -/
  direction : Direction := Direction.electronicToTangible
  /-- True if the requester is in fact (actually, not merely apparently) a person entitled under the original document (P01, P07). -/
  requestedByPersonEntitled : Bool := false
  /-- True if the person surrendered control (electronic original) or possession (tangible original) of the original to the issuer (P02, P08). -/
  originalSurrendered : Bool := false
  /-- True if the substitute document when issued contains a statement that it is issued in substitution for the original (P03, P09). -/
  substituteHasStatement : Bool := false
  /-- True if the substitute document was actually issued. -/
  substituteIssued : Bool := false
  /-- True if the substitute was issued by the issuer of the original document (P01, P07), not by some other person. -/
  issuedByOriginalIssuer : Bool := true
  deriving DecidableEq, Repr

/-- 1 if the issuer of the original document is permitted under this section to issue the substitute (requires actual entitlement of requester, surrender, and statement), else 0. The issuer is never obliged to. Ignores substituteIssued and issuedByOriginalIssuer. -/
-- (a) "Upon request of a person entitled under an electronic document of title, the issuer ... may
-- issue a tangible document of title as a substitute ... if: (1) the person entitled ... surrenders
-- control of the document to the issuer; and (2) the tangible document when issued contains a
-- statement that it is issued in substitution". (c) is the same in the other direction (possession).
-- Both directions have the same conditions, so direction does not change the result.
def issuerMayIssue (c : Case) : Nat :=
  if c.requestedByPersonEntitled && c.originalSurrendered && c.substituteHasStatement then 1 else 0

/-- 1 if the original document still has effect and validity after the facts (substitute issued or not), 0 if it has ceased to have effect because a substitute was issued by the original issuer in accordance with the section (all conditions met, substituteIssued and issuedByOriginalIssuer true). Does NOT cover the warranty. -/
-- (b)(1) "Upon issuance of a tangible document of title in substitution ... in accordance with
-- subdivision (a): the electronic document ceases to have any effect or validity"; (d)(1) likewise.
def originalStillEffective (c : Case) : Nat :=
  if c.substituteIssued && c.issuedByOriginalIssuer && issuerMayIssue c == 1 then 0 else 1

#guard issuerMayIssue { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true } == 1
#guard issuerMayIssue { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, direction := Direction.tangibleToElectronic } == 1
#guard issuerMayIssue { requestedByPersonEntitled := false, originalSurrendered := true, substituteHasStatement := true } == 0
#guard issuerMayIssue { requestedByPersonEntitled := true, originalSurrendered := false, substituteHasStatement := true } == 0
#guard issuerMayIssue { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := false } == 0
#guard issuerMayIssue {} == 0
#guard originalStillEffective { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true } == 0
#guard originalStillEffective { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true, direction := Direction.tangibleToElectronic } == 0
#guard originalStillEffective { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := false } == 1
#guard originalStillEffective { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := false, substituteIssued := true } == 1
#guard originalStillEffective { requestedByPersonEntitled := false, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true } == 1
#guard originalStillEffective { requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true, issuedByOriginalIssuer := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- e->t all conditions met (P01 P02 P03): entitled requester, control surrendered, statement included
#guard (issuerMayIssue {direction := Direction.electronicToTangible, requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true} == 1)

-- e->t requester not entitled (P01): request must come from a person entitled
#guard (issuerMayIssue {direction := Direction.electronicToTangible, requestedByPersonEntitled := false, originalSurrendered := true, substituteHasStatement := true} == 0)

-- e->t control not surrendered (P02): surrender of control required
#guard (issuerMayIssue {direction := Direction.electronicToTangible, requestedByPersonEntitled := true, originalSurrendered := false, substituteHasStatement := true} == 0)

-- e->t no substitution statement (P03): statement required
#guard (issuerMayIssue {direction := Direction.electronicToTangible, requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := false} == 0)

-- t->e all conditions met (P07 P08 P09): mirror conditions in (c)
#guard (issuerMayIssue {direction := Direction.tangibleToElectronic, requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true} == 1)

-- t->e possession not surrendered (P08): surrender of possession required
#guard (issuerMayIssue {direction := Direction.tangibleToElectronic, requestedByPersonEntitled := true, originalSurrendered := false, substituteHasStatement := true} == 0)

-- t->e not entitled (P07): request must come from a person entitled
#guard (issuerMayIssue {direction := Direction.tangibleToElectronic, requestedByPersonEntitled := false, originalSurrendered := true, substituteHasStatement := true} == 0)

-- t->e no statement (P09): statement required
#guard (issuerMayIssue {direction := Direction.tangibleToElectronic, requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := false} == 0)

-- may issue ignores whether issued (P01): permission depends only on the three conditions
#guard (issuerMayIssue {requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := false, issuedByOriginalIssuer := false} == 1)

-- default nothing done (P01 P05): no conditions met, nothing issued
#guard (issuerMayIssue {} == 0 && originalStillEffective {} == 1)

-- e->t substitute issued in accordance (P04 P05): electronic document ceases to have effect
#guard (originalStillEffective {direction := Direction.electronicToTangible, requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true, issuedByOriginalIssuer := true} == 0)

-- t->e substitute issued in accordance (P10 P11): tangible document ceases to have effect
#guard (originalStillEffective {direction := Direction.tangibleToElectronic, requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true, issuedByOriginalIssuer := true} == 0)

-- conditions met but not issued (P04 P05): cessation occurs only upon issuance
#guard (originalStillEffective {requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := false} == 1)

-- issued by someone other than issuer (P01 P04): only issuance by the issuer per (a) counts
#guard (originalStillEffective {requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true, issuedByOriginalIssuer := false} == 1)

-- issued without statement (P03 P04): not in accordance with (a)
#guard (originalStillEffective {requestedByPersonEntitled := true, originalSurrendered := true, substituteHasStatement := false, substituteIssued := true} == 1)

-- t->e issued without surrender (P08 P10): not in accordance with (c)
#guard (originalStillEffective {direction := Direction.tangibleToElectronic, requestedByPersonEntitled := true, originalSurrendered := false, substituteHasStatement := true, substituteIssued := true} == 1)

-- issued to non-entitled requester (P01 P04): not in accordance with (a)
#guard (originalStillEffective {requestedByPersonEntitled := false, originalSurrendered := true, substituteHasStatement := true, substituteIssued := true} == 1)

end CaliforniaLaw.COM.S7105
