/-!
# Civil Code § 1670

Status: **passed**

## The law

Stats. 1978, Ch. 1374. In force from between 1978-01-01 and 1980-01-01 (exact day not in files).

**P01** Any dispute arising from a construction contract with a public agency, which contract contains a provision that one party to the contract or one party’s agent or employee shall decide any disputes arising under that contract, shall be resolved by submitting the dispute to independent arbitration, if mutually agreeable, otherwise by litigation in a court of competent jurisdiction.
-/

/-!
## Choices made where the text is open

- "if mutually agreeable, otherwise by litigation": I read this as arbitration only when both parties agree, and litigation in all other cases. It could also mean arbitration is a preference that a court may waive.
- "public agency" is not defined in this section. The header takes it as a fact.
- The section does not say when mutual agreement must be given (at contract time or when the dispute arises). The header has one flag and I used it.
- The section has no in-force day (between 1978-01-01 and 1980-01-01). Not modelled.
-/

namespace CaliforniaLaw.CIV.S1670

/-- A dispute under a contract (P01). -/
structure Case where
  /-- The dispute arises from a construction contract (P01). -/
  constructionContract : Bool := true
  /-- A public agency is a party to the contract (P01). -/
  publicAgencyParty : Bool := true
  /-- The contract provides that one party, or one party's agent or employee, shall decide disputes arising under it (P01). -/
  oneSidedDecisionClause : Bool := true
  /-- Both parties mutually agree to independent arbitration (P01). -/
  mutuallyAgreeableToArbitration : Bool := false
  deriving DecidableEq, Repr

/-- How the dispute must be resolved (P01). -/
inductive Resolution where
  /-- This section does not apply. -/
  | notCovered
  /-- Submit to independent arbitration. -/
  | arbitration
  /-- Litigation in a court of competent jurisdiction. -/
  | litigation
  deriving DecidableEq, Repr

/-- The required method of resolving the dispute (P01). Does NOT cover the merits or procedure.
"Any dispute arising from a construction contract with a public agency, which contract contains a provision that one party ... shall decide any disputes arising under that contract, shall be resolved by submitting the dispute to independent arbitration, if mutually agreeable, otherwise by litigation in a court of competent jurisdiction."
Plainest reading: "if mutually agreeable" attaches to arbitration only. -/
def resolution (c : Case) : Resolution :=
  if c.constructionContract && c.publicAgencyParty && c.oneSidedDecisionClause then
    (if c.mutuallyAgreeableToArbitration then Resolution.arbitration else Resolution.litigation)
  else Resolution.notCovered

#guard resolution {} = Resolution.litigation
#guard resolution { mutuallyAgreeableToArbitration := true } = Resolution.arbitration
#guard resolution { constructionContract := false } = Resolution.notCovered
#guard resolution { publicAgencyParty := false } = Resolution.notCovered
#guard resolution { oneSidedDecisionClause := false } = Resolution.notCovered
#guard resolution { oneSidedDecisionClause := false, mutuallyAgreeableToArbitration := true } = Resolution.notCovered
#guard resolution { constructionContract := false, publicAgencyParty := false, oneSidedDecisionClause := false } = Resolution.notCovered
#guard resolution { publicAgencyParty := false, mutuallyAgreeableToArbitration := true } = Resolution.notCovered

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered, not agreeable (P01): otherwise by litigation
#guard (resolution {} == Resolution.litigation)

-- covered, agreeable (P01): independent arbitration if mutually agreeable
#guard (resolution {mutuallyAgreeableToArbitration := true} == Resolution.arbitration)

-- not construction (P01): construction contracts only
#guard (resolution {constructionContract := false} == Resolution.notCovered)

-- no public agency (P01): public agency contracts only
#guard (resolution {publicAgencyParty := false} == Resolution.notCovered)

-- no one-sided clause (P01): clause required
#guard (resolution {oneSidedDecisionClause := false} == Resolution.notCovered)

-- not construction, agreeable (P01): section does not apply
#guard (resolution {constructionContract := false, mutuallyAgreeableToArbitration := true} == Resolution.notCovered)

-- no public agency, agreeable (P01): section does not apply
#guard (resolution {publicAgencyParty := false, mutuallyAgreeableToArbitration := true} == Resolution.notCovered)

-- no clause, agreeable (P01): section does not apply
#guard (resolution {oneSidedDecisionClause := false, mutuallyAgreeableToArbitration := true} == Resolution.notCovered)

-- nothing applies (P01): section does not apply
#guard (resolution {constructionContract := false, publicAgencyParty := false, oneSidedDecisionClause := false} == Resolution.notCovered)

-- explicit all true, not agreeable (P01): litigation
#guard (resolution {constructionContract := true, publicAgencyParty := true, oneSidedDecisionClause := true, mutuallyAgreeableToArbitration := false} == Resolution.litigation)

-- explicit all true, agreeable (P01): arbitration
#guard (resolution {constructionContract := true, publicAgencyParty := true, oneSidedDecisionClause := true, mutuallyAgreeableToArbitration := true} == Resolution.arbitration)

-- construction and clause but private (P01): public agency required
#guard (resolution {constructionContract := true, publicAgencyParty := false, oneSidedDecisionClause := true} == Resolution.notCovered)

end CaliforniaLaw.CIV.S1670
