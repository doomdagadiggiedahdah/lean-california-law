/-!
# Labor Code § 1138.2

Status: **passed**

## The law

Stats. 1999, Ch. 616, Sec. 1 (AB 1268, 1999-00 session). In force from 2000-01-01.

**P01** No restraining order or injunctive relief shall be granted to any complainant involved in the labor dispute in question who has failed to comply with any obligation imposed by law, or who has failed to make every reasonable effort to settle that dispute either by negotiation or with the aid of any available governmental machinery of mediation or voluntary arbitration.
-/

/-!
## Choices made where the text is open

- "every reasonable effort" is a judgment for the court; the header gives it as a yes/no fact.
- The "or" between "negotiation" and "governmental mediation or voluntary arbitration" is collapsed into the single fact madeEveryReasonableEffort; a person should confirm that is enough.
-/

/-!
## Points a checker marked as unclear or missing

- The code uses a single flag for 'made every reasonable effort ... by negotiation or ... mediation or voluntary arbitration'. It therefore cannot tell whether one route is enough or whether available governmental machinery also had to be tried. The flag's doc reads the routes as alternatives, which is fair.
-/

namespace CaliforniaLaw.LAB.S1138_2

/-- Facts about a complainant seeking a restraining order or injunction (LAB 1138.2). -/
structure Case where
  /-- The complainant is involved in the labor dispute in question (P01). -/
  involvedInDispute : Bool := true
  /-- The complainant failed to comply with an obligation imposed by law (P01). -/
  failedLegalObligation : Bool := false
  /-- The complainant made every reasonable effort to settle the dispute by negotiation or available governmental mediation or voluntary arbitration (P01). -/
  madeEveryReasonableEffort : Bool := false
  deriving DecidableEq, Repr

/-- True if this section bars granting restraining order or injunctive relief to the complainant. Does NOT cover the requirements of LAB 1138.1. -/
-- P01: "No restraining order or injunctive relief shall be granted to any complainant involved in
-- the labor dispute in question who has failed to comply with any obligation imposed by law, or who
-- has failed to make every reasonable effort to settle that dispute ..."
-- Reading: barred if involved in the dispute AND (failed a legal obligation OR did not make every
-- reasonable effort). The two failures are alternatives.
def reliefBarred (c : Case) : Bool :=
  c.involvedInDispute && (c.failedLegalObligation || !c.madeEveryReasonableEffort)

#guard reliefBarred { failedLegalObligation := false, madeEveryReasonableEffort := true } = false
#guard reliefBarred { failedLegalObligation := true, madeEveryReasonableEffort := true } = true
#guard reliefBarred { failedLegalObligation := false, madeEveryReasonableEffort := false } = true
#guard reliefBarred { failedLegalObligation := true, madeEveryReasonableEffort := false } = true
#guard reliefBarred { involvedInDispute := false, failedLegalObligation := true } = false
#guard reliefBarred { involvedInDispute := false, madeEveryReasonableEffort := true } = false
#guard reliefBarred {} = true
#guard reliefBarred { madeEveryReasonableEffort := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no reasonable effort (P01): failed to make every reasonable effort to settle
#guard (reliefBarred {involvedInDispute := true, failedLegalObligation := false, madeEveryReasonableEffort := false} == true)

-- complied and made effort (P01): neither bar applies
#guard (reliefBarred {involvedInDispute := true, failedLegalObligation := false, madeEveryReasonableEffort := true} == false)

-- failed obligation despite effort (P01): failed legal obligation
#guard (reliefBarred {involvedInDispute := true, failedLegalObligation := true, madeEveryReasonableEffort := true} == true)

-- both failures (P01): either failure bars
#guard (reliefBarred {involvedInDispute := true, failedLegalObligation := true, madeEveryReasonableEffort := false} == true)

-- not involved in dispute (P01): applies only to complainants involved in the dispute
#guard (reliefBarred {involvedInDispute := false, failedLegalObligation := true, madeEveryReasonableEffort := false} == false)

-- not involved, no failures (P01): outside section and no failure
#guard (reliefBarred {involvedInDispute := false, failedLegalObligation := false, madeEveryReasonableEffort := true} == false)

-- not involved, no effort (P01): applies only to complainants involved
#guard (reliefBarred {involvedInDispute := false, failedLegalObligation := false, madeEveryReasonableEffort := false} == false)

-- not involved, failed obligation, effort made (P01): applies only to complainants involved
#guard (reliefBarred {involvedInDispute := false, failedLegalObligation := true, madeEveryReasonableEffort := true} == false)

-- defaults (P01): involved, no effort made
#guard (reliefBarred {} == true)

-- only effort set (P01): involved, complied, made effort
#guard (reliefBarred {madeEveryReasonableEffort := true} == false)

-- only failure set (P01): failed obligation and no effort
#guard (reliefBarred {failedLegalObligation := true} == true)

-- failure with effort, defaults (P01): legal obligation bar alone suffices
#guard (reliefBarred {failedLegalObligation := true, madeEveryReasonableEffort := true} == true)

end CaliforniaLaw.LAB.S1138_2
