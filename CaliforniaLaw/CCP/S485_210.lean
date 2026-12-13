/-!
# Code of Civil Procedure § 485.210

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) Upon the filing of the complaint or at any time thereafter, the plaintiff may apply pursuant to this article for a right to attach order and a writ of attachment by filing an application for the order and writ with the court in which the action is brought.

**P02** (b) The application shall satisfy the requirements of Section 484.020 and, in addition, shall include a statement showing that the requirement of Section 485.010 is satisfied.

**P03** (c) The application shall be supported by an affidavit showing all of the following:

**P04** (1) The plaintiff on the facts presented would be entitled to a judgment on the claim upon which the attachment is based.

**P05** (2) The plaintiff would suffer great or irreparable injury (within the meaning of Section 485.010) if issuance of the order were delayed until the matter could be heard on notice.

**P06** (3) The property sought to be attached is not exempt from attachment.

**P07** (d) An affidavit in support of the showing required by paragraph (3) of subdivision (c) may be based on the affiant’s information and belief.
-/

/-!
## Choices made where the text is open

- P07: information and belief is allowed for the non-exemption showing only. The header flag nonExemptionOnInfoAndBelief says "based only on" information and belief; modelled as having no effect on sufficiency. Confirm no further limit is intended.
- "Great or irreparable injury" and Section 484.020 / 485.010 compliance are taken as given yes/no facts.
-/

/-!
## Points a checker marked as unclear or missing

- there are no facts for showings (c)(1) or (c)(2) being based only on information and belief. Under the words, P07 permits that only for (c)(3), so such an application might be insufficient, but this cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S485_210

/-- Facts about an application for a right to attach order and writ of attachment. -/
structure Case where
  /-- P01: the application was filed with the court in which the action is brought. -/
  filedInCourtOfAction : Bool := false
  /-- P01: the complaint has been filed (application is at or after filing of the complaint). -/
  complaintFiled : Bool := false
  /-- P02: the application satisfies the requirements of Section 484.020 (one yes/no, defined elsewhere). -/
  satisfies484_020 : Bool := false
  /-- P02: the application includes a statement showing that Section 485.010 is satisfied. -/
  includesStatementOf485_010 : Bool := false
  /-- P03: the application is supported by an affidavit. -/
  affidavitSupports : Bool := false
  /-- P04 (c)(1): the affidavit shows the plaintiff on the facts presented would be entitled to judgment on the claim. -/
  affidavitShowsEntitledToJudgment : Bool := false
  /-- P05 (c)(2): the affidavit shows the plaintiff would suffer great or irreparable injury within the meaning of 485.010 if issuance were delayed until a noticed hearing. -/
  affidavitShowsIrreparableInjury : Bool := false
  /-- P06 (c)(3): the affidavit shows the property sought to be attached is not exempt from attachment. -/
  affidavitShowsNotExempt : Bool := false
  /-- P07 (d): the showing of non-exemption is based only on the affiant's information and belief. -/
  nonExemptionOnInfoAndBelief : Bool := false
  deriving DecidableEq, Repr

/-- True when the application meets the requirements of this section (P01-P07). Does NOT cover whether the court actually grants the order. -/
-- "(a) Upon the filing of the complaint or at any time thereafter, the plaintiff may apply ...
-- by filing an application ... with the court in which the action is brought. (b) The
-- application shall satisfy the requirements of Section 484.020 and, in addition, shall include
-- a statement showing that the requirement of Section 485.010 is satisfied. (c) The application
-- shall be supported by an affidavit showing all of the following: (1) ... entitled to a
-- judgment ... (2) ... great or irreparable injury ... (3) The property sought to be attached
-- is not exempt from attachment. (d) An affidavit in support of the showing required by
-- paragraph (3) of subdivision (c) may be based on the affiant's information and belief."
-- All three affidavit showings are required ("all"). (d) only permits information and belief,
-- so nonExemptionOnInfoAndBelief does not affect the result.
def applicationSufficient (c : Case) : Bool :=
  c.filedInCourtOfAction && c.complaintFiled && c.satisfies484_020
    && c.includesStatementOf485_010 && c.affidavitSupports
    && c.affidavitShowsEntitledToJudgment && c.affidavitShowsIrreparableInjury
    && c.affidavitShowsNotExempt

#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = true
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true, nonExemptionOnInfoAndBelief := true } = true
#guard applicationSufficient { complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsNotExempt := true } = false
#guard applicationSufficient { filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true } = false
#guard applicationSufficient {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met (P01 P02 P03 P04 P05 P06): every element present
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == true)

-- all met, non-exemption on information and belief (P06 P07): (d) allows information and belief for (c)(3)
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true, nonExemptionOnInfoAndBelief := true} == true)

-- wrong court (P01): must be filed with court where action brought
#guard (applicationSufficient {filedInCourtOfAction := false, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == false)

-- complaint not filed (P01): upon filing of complaint or after
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := false, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == false)

-- fails 484.020 (P02): shall satisfy 484.020
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := false, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == false)

-- no 485.010 statement (P02): shall include statement
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := false, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == false)

-- no affidavit (P03): shall be supported by affidavit
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := false, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == false)

-- no showing of entitlement to judgment (P04): (c)(1)
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := false, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := true} == false)

-- no showing of irreparable injury (P05): (c)(2)
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := false, affidavitShowsNotExempt := true} == false)

-- no showing of non-exemption (P06): (c)(3)
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := false} == false)

-- info and belief but no non-exemption showing (P06 P07): (d) only permits the basis, the showing is still needed
#guard (applicationSufficient {filedInCourtOfAction := true, complaintFiled := true, satisfies484_020 := true, includesStatementOf485_010 := true, affidavitSupports := true, affidavitShowsEntitledToJudgment := true, affidavitShowsIrreparableInjury := true, affidavitShowsNotExempt := false, nonExemptionOnInfoAndBelief := true} == false)

-- nothing (P01): no element present
#guard (applicationSufficient {} == false)

end CaliforniaLaw.CCP.S485_210
