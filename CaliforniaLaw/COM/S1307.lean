/-!
# Commercial Code § 1307

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 17 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) A bill of lading, policy or certificate of insurance, official weigher’s or inspector’s certificate, consular invoice, or any other document authorized or required by the contract to be issued by a third party is admissible as evidence of the facts stated in the document by the third party in any action arising out of the contract that authorized or required the document.

**P02** (2) In any action arising out of the contract that authorized or required the document referred to in subdivision (1):

**P03** (a) A document in due form purporting to be the document referred to in subdivision (1) is presumed to be authentic and genuine.

**P04** The presumption is a presumption affecting the burden of producing evidence.

**P05** (b) If the document is found to be authentic and
genuine, the facts stated in the document by the third party are presumed to be true.

**P06** The presumption is a presumption affecting the burden of proof.
-/

/-!
## Choices made where the text is open

- A presumption affecting the burden of producing evidence is modelled as vanishing once authenticityRebutted is true. Confirm; the Evidence Code is not in this section.
- What happens to the burden of proof (P06) once the presumption of truth arises, and how it is rebutted, is not modelled.
- Whether the document must also be "in due form" for the truth presumption: the text of (b) says only "found to be authentic and genuine", so it is not required.
- The header has no field for rebutting the truth presumption; none was modelled.
- Whether a document is "authorized or required by the contract" and "issued by a third party" are both required for admissibility; the model requires both and the "action arising out of" the contract.
- Whether the authenticity presumption still "exists" once rebutting evidence is produced (P04 calls it a presumption affecting the burden of producing evidence, but the section does not say what rebuttal does).
- Whether the presumptions in P03/P05 require the document actually to be authorized by the contract or issued by a third party, or only to purport to be.
- A document found authentic despite authenticityRebutted being true.
-/

/-!
## Points a checker marked as unclear or missing

- P05 applies when the document is 'found' authentic and genuine. The code requires an actual finding (foundAuthentic) and does not let the P03 presumption of authenticity count as one. That is a fair reading of 'found'.
- presumedAuthentic does not require issuedByThirdParty, because third-party issuance is part of what the 'purporting' document is presumed to be. It also stops once rebutting evidence is produced, which matches a presumption affecting the burden of producing evidence (P04). This is a fair reading.
- factsPresumedTrue requires the admissible conditions, including actual third-party issuance, plus a finding of authenticity. A document found authentic and genuine is in substance the third-party document, so this is consistent with P05.
- the type of presumption (producing evidence vs. burden of proof, P04/P06) is only recorded in comments. Whether a fact is 'stated in the document by the third party', as opposed to by someone else, is not modelled.
-/

namespace CaliforniaLaw.COM.S1307

/-- Facts about a third-party document offered in an action (P01-P06). -/
structure Case where
  /-- The document is of a kind authorized or required by the contract to be issued by a third party (bill of lading, insurance policy/certificate, official weigher's or inspector's certificate, consular invoice, or similar) (P01). -/
  authorizedOrRequiredByContract : Bool := false
  /-- The document was issued by a third party (not a party to the contract) (P01). -/
  issuedByThirdParty : Bool := false
  /-- The action arises out of the contract that authorized or required the document (P01-P02). -/
  actionArisesOutOfContract : Bool := false
  /-- The document is in due form and purports to be the referred-to document (P03). -/
  inDueFormPurporting : Bool := false
  /-- The document has been found to be authentic and genuine (P05). -/
  foundAuthentic : Bool := false
  /-- Evidence has been produced sufficient to rebut the presumption of authenticity (P04). -/
  authenticityRebutted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the document is admissible as evidence of the facts stated in it by the third party (P01). Does NOT cover other objections. -/
-- "A bill of lading, ... or any other document authorized or required by the contract to be issued by a third party is
--   admissible as evidence of the facts stated in the document by the third party in any action arising out of the
--   contract that authorized or required the document." (P01)
def admissible (c : Case) : Bool :=
  c.authorizedOrRequiredByContract && c.issuedByThirdParty && c.actionArisesOutOfContract

/-- Whether the document is presumed authentic and genuine (P03; presumption affecting burden of producing evidence). -/
-- "In any action arising out of the contract ...: (a) A document in due form purporting to be the document referred
--   to in subdivision (1) is presumed to be authentic and genuine. The presumption is a presumption affecting the
--   burden of producing evidence." (P02-P04)
-- Reading: the presumption does not need issuedByThirdParty (that is part of what is presumed); once rebutting
-- evidence is produced the presumption is gone.
def presumedAuthentic (c : Case) : Bool :=
  c.actionArisesOutOfContract && c.authorizedOrRequiredByContract && c.inDueFormPurporting &&
  !c.authenticityRebutted

/-- Whether the facts stated in the document by the third party are presumed true (P05; presumption affecting burden of proof). -/
-- "(b) If the document is found to be authentic and genuine, the facts stated in the document by the third party are
--   presumed to be true. The presumption is a presumption affecting the burden of proof." (P05-P06)
def factsPresumedTrue (c : Case) : Bool :=
  c.foundAuthentic && admissible c

-- Tests
#guard admissible { authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true } = true
#guard admissible { authorizedOrRequiredByContract := false, issuedByThirdParty := true, actionArisesOutOfContract := true } = false
#guard admissible { authorizedOrRequiredByContract := true, issuedByThirdParty := false, actionArisesOutOfContract := true } = false
#guard admissible { authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := false } = false
#guard presumedAuthentic { authorizedOrRequiredByContract := true, actionArisesOutOfContract := true, inDueFormPurporting := true } = true
#guard presumedAuthentic { authorizedOrRequiredByContract := true, actionArisesOutOfContract := true, inDueFormPurporting := false } = false
#guard presumedAuthentic { authorizedOrRequiredByContract := true, actionArisesOutOfContract := true, inDueFormPurporting := true, authenticityRebutted := true } = false
#guard presumedAuthentic { authorizedOrRequiredByContract := true, actionArisesOutOfContract := false, inDueFormPurporting := true } = false
#guard factsPresumedTrue { authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, foundAuthentic := true } = true
#guard factsPresumedTrue { authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, foundAuthentic := false } = false
#guard factsPresumedTrue { authorizedOrRequiredByContract := true, issuedByThirdParty := false, actionArisesOutOfContract := true, foundAuthentic := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- admissible, all conditions (P01): third-party document authorized by contract in action arising out of it
#guard (admissible {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true} == true)

-- not authorized by contract (P01): must be authorized or required by contract
#guard (admissible {authorizedOrRequiredByContract := false, issuedByThirdParty := true, actionArisesOutOfContract := true} == false)

-- not third party (P01): must be issued by third party
#guard (admissible {authorizedOrRequiredByContract := true, issuedByThirdParty := false, actionArisesOutOfContract := true} == false)

-- unrelated action (P01): action must arise out of the contract
#guard (admissible {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := false} == false)

-- presumed authentic (P02 P03): document in due form purporting to be the document
#guard (presumedAuthentic {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, inDueFormPurporting := true} == true)

-- not in due form (P03): presumption requires due form
#guard (presumedAuthentic {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, inDueFormPurporting := false} == false)

-- presumption outside the action (P02 P03): only in action arising out of the contract
#guard (presumedAuthentic {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := false, inDueFormPurporting := true} == false)

-- facts presumed true (P05): found authentic and genuine
#guard (factsPresumedTrue {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, inDueFormPurporting := true, foundAuthentic := true} == true)

-- not found authentic (P05): requires finding of authenticity
#guard (factsPresumedTrue {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, inDueFormPurporting := true, foundAuthentic := false} == false)

-- facts presumption outside action (P02 P05): only in action arising out of contract
#guard (factsPresumedTrue {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := false, inDueFormPurporting := true, foundAuthentic := true} == false)

-- all false (P01): no conditions
#guard (admissible {} == false)

-- presumed authentic all false (P03): no due-form document, no action
#guard (presumedAuthentic {} == false)

-- facts presumed all false (P05): not found authentic, no action
#guard (factsPresumedTrue {} == false)

-- admissible regardless of due form (P01): P01 admissibility does not depend on the P03/P05 facts
#guard (admissible {authorizedOrRequiredByContract := true, issuedByThirdParty := true, actionArisesOutOfContract := true, inDueFormPurporting := false, foundAuthentic := false} == true)

-- audit 1 case 0 (whole section): The presumption is triggered by a document in due form that purports to be the third-party document, in an action arising out of the contract. Whether the document really was issued by the third party is the authenticity question the presumption answers, so it is not a precondition, and nothing here rebuts the presumption.
#guard (presumedAuthentic { authorizedOrRequiredByContract := true, issuedByThirdParty := false, actionArisesOutOfContract := true, inDueFormPurporting := true } == true)

end CaliforniaLaw.COM.S1307
