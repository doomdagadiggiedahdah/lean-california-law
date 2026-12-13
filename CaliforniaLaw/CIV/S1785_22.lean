/-!
# Civil Code § 1785.22

Status: **passed**

## The law

Stats. 1992, Ch. 1194, Sec. 10 (AB 1629, 1991-92 session). In force from 1993-07-01.

**P01** (a) A person may not procure a consumer credit report for the purpose of reselling the report or any information therein unless the person discloses to the consumer credit reporting agency which issues the report the identity of the ultimate end user and each permissible purpose for which the report is furnished to the end user of the consumer credit report or information therein.

**P02** (b) A person that procures a consumer credit report for the
purpose of reselling the report or any information therein shall do all of the following:

**P03** (1) Establish and comply with reasonable procedures designed to ensure that the consumer credit report or information is resold by the person only for a purpose for which the report may be furnished under this title.

**P04** These procedures shall include all of the following:

**P05** (A) Identification of each prospective user of the resold consumer credit report or information.

**P06** (B) Certification of each purpose for which the consumer credit report or information will be used.

**P07** (C) Certification that the consumer credit report or information will be used for no other purpose.

**P08** (2) Before reselling the consumer credit
report or information, the person shall make reasonable efforts to verify the identities and certifications made under paragraph (1).
-/

/-!
## Choices made where the text is open

- What counts as "reasonable" procedures and "reasonable efforts" to verify is left to a court. I use the header's yes/no facts.
- Should failing the (A)-(C) items also count as failing (b)(1)? I count each separately, as the header says, so one gap may count twice.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'establish and comply' is merged into one Bool. That is fine for counting failures if both are needed, but establishing without complying counts the same as neither.
- P08 verification is required 'before reselling'. The facts have no field for whether a resale has actually happened, so a procurer who has not resold yet is counted as failing if verifiedBeforeResale is false.
-/

namespace CaliforniaLaw.CIV.S1785_22

/-- Facts about one person who procured a consumer credit report. -/
structure Case where
  /-- P01-P02: the report was procured for the purpose of reselling it or information in it. If false, nothing here applies. -/
  procuredForResale : Bool := false
  /-- P01 (a): the person disclosed to the reporting agency the identity of the ultimate end user. -/
  disclosedEndUserIdentity : Bool := true
  /-- P01 (a): the person disclosed to the agency each permissible purpose for which the report is furnished to the end user. -/
  disclosedEachPermissiblePurpose : Bool := true
  /-- P03 (b)(1): the person established and complies with reasonable procedures to ensure resale only for a purpose permitted under this title. -/
  hasAndFollowsReasonableProcedures : Bool := true
  /-- P05 (b)(1)(A): the procedures identify each prospective user. -/
  proceduresIdentifyUsers : Bool := true
  /-- P06 (b)(1)(B): the procedures certify each purpose of use. -/
  proceduresCertifyPurposes : Bool := true
  /-- P07 (b)(1)(C): the procedures certify use for no other purpose. -/
  proceduresCertifyNoOtherPurpose : Bool := true
  /-- P08 (b)(2): before resale, the person made reasonable efforts to verify the identities and certifications. -/
  verifiedBeforeResale : Bool := true
  deriving DecidableEq, Repr

/-- Number of failures (0 to 6) among: (a) disclosure to the agency (counts 1 if either disclosure field is false), (b)(1) reasonable procedures, (b)(1)(A), (b)(1)(B), (b)(1)(C), and (b)(2) verification. 0 if not procured for resale. Does NOT cover penalties or remedies. -/
-- (a) "unless the person discloses ... the identity of the ultimate end user and each permissible
-- purpose" -- both needed, so either missing is one failure.
-- (b)(1) "Establish and comply with reasonable procedures"; "These procedures shall include all of
-- the following: (A) Identification ... (B) Certification of each purpose ... (C) Certification
-- that [it] will be used for no other purpose."
-- (b)(2) "Before reselling ..., the person shall make reasonable efforts to verify ..."
def failureCount (c : Case) : Nat :=
  if c.procuredForResale then
    (if c.disclosedEndUserIdentity && c.disclosedEachPermissiblePurpose then 0 else 1) +
    (if c.hasAndFollowsReasonableProcedures then 0 else 1) +
    (if c.proceduresIdentifyUsers then 0 else 1) +
    (if c.proceduresCertifyPurposes then 0 else 1) +
    (if c.proceduresCertifyNoOtherPurpose then 0 else 1) +
    (if c.verifiedBeforeResale then 0 else 1)
  else 0

#guard failureCount { } = 0
#guard failureCount { procuredForResale := true } = 0
#guard failureCount { procuredForResale := false, disclosedEndUserIdentity := false, verifiedBeforeResale := false } = 0
#guard failureCount { procuredForResale := true, disclosedEndUserIdentity := false } = 1
#guard failureCount { procuredForResale := true, disclosedEndUserIdentity := false, disclosedEachPermissiblePurpose := false } = 1
#guard failureCount { procuredForResale := true, verifiedBeforeResale := false } = 1
#guard failureCount { procuredForResale := true, proceduresIdentifyUsers := false, proceduresCertifyPurposes := false } = 2
#guard failureCount { procuredForResale := true, disclosedEndUserIdentity := false, hasAndFollowsReasonableProcedures := false, proceduresIdentifyUsers := false, proceduresCertifyPurposes := false, proceduresCertifyNoOtherPurpose := false, verifiedBeforeResale := false } = 6

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Not for resale, defaults (P01 P02): nothing applies unless procured for resale
#guard (failureCount {} == 0)

-- Not for resale, everything missing (P01 P02): duties only attach to resale procurement
#guard (failureCount {procuredForResale := false, disclosedEndUserIdentity := false, disclosedEachPermissiblePurpose := false, hasAndFollowsReasonableProcedures := false, proceduresIdentifyUsers := false, proceduresCertifyPurposes := false, proceduresCertifyNoOtherPurpose := false, verifiedBeforeResale := false} == 0)

-- Resale, all compliant (P01 P02 P03 P05 P06 P07 P08): all duties met
#guard (failureCount {procuredForResale := true} == 0)

-- No end user identity (P01): must disclose identity of ultimate end user
#guard (failureCount {procuredForResale := true, disclosedEndUserIdentity := false} == 1)

-- No permissible purpose disclosure (P01): must disclose each permissible purpose
#guard (failureCount {procuredForResale := true, disclosedEachPermissiblePurpose := false} == 1)

-- Both disclosures missing count once (P01): (a) counts as one failure
#guard (failureCount {procuredForResale := true, disclosedEndUserIdentity := false, disclosedEachPermissiblePurpose := false} == 1)

-- No reasonable procedures (P03): (b)(1)
#guard (failureCount {procuredForResale := true, hasAndFollowsReasonableProcedures := false} == 1)

-- Procedures don't identify users (P04 P05): (b)(1)(A)
#guard (failureCount {procuredForResale := true, proceduresIdentifyUsers := false} == 1)

-- Procedures don't certify purposes (P04 P06): (b)(1)(B)
#guard (failureCount {procuredForResale := true, proceduresCertifyPurposes := false} == 1)

-- Procedures don't certify no other purpose (P04 P07): (b)(1)(C)
#guard (failureCount {procuredForResale := true, proceduresCertifyNoOtherPurpose := false} == 1)

-- No verification before resale (P08): (b)(2)
#guard (failureCount {procuredForResale := true, verifiedBeforeResale := false} == 1)

-- Disclosure and verification missing (P01 P08): 1 for (a) + 1 for (b)(2)
#guard (failureCount {procuredForResale := true, disclosedEndUserIdentity := false, disclosedEachPermissiblePurpose := false, verifiedBeforeResale := false} == 2)

-- A, B, C all missing (P05 P06 P07): three separate procedure elements
#guard (failureCount {procuredForResale := true, proceduresIdentifyUsers := false, proceduresCertifyPurposes := false, proceduresCertifyNoOtherPurpose := false} == 3)

-- Everything missing (P01 P02 P03 P04 P05 P06 P07 P08): 1+1+1+1+1+1 = 6
#guard (failureCount {procuredForResale := true, disclosedEndUserIdentity := false, disclosedEachPermissiblePurpose := false, hasAndFollowsReasonableProcedures := false, proceduresIdentifyUsers := false, proceduresCertifyPurposes := false, proceduresCertifyNoOtherPurpose := false, verifiedBeforeResale := false} == 6)

-- One disclosure and procedures missing (P01 P03): (a) + (b)(1)
#guard (failureCount {procuredForResale := true, disclosedEndUserIdentity := false, hasAndFollowsReasonableProcedures := false} == 2)

end CaliforniaLaw.CIV.S1785_22
