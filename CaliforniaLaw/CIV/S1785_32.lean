/-!
# Civil Code § 1785.32

Status: **passed**

## The law

Stats. 1976, Ch. 666. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Except as provided in Section 1785.31, no consumer may bring any action or proceeding in the nature of defamation, invasion of privacy or negligence with respect to the reporting of information against any consumer reporting agency, any user of information, or any person who furnishes information to a consumer reporting agency, based on information disclosed pursuant to Section 1785.10, 1785.15 or 1785.20 of this title, except as to false information furnished with malice or willful intent to injure such consumer.
-/

/-!
## Choices made where the text is open

- The final "except as to false information furnished with malice or willful intent" could apply to all three defendant types or only to furnishers. I apply it to all defendants.
- "with respect to the reporting of information" could modify the action only or also the information disclosed; I treat it as a separate required fact.
- "in the nature of defamation, invasion of privacy or negligence": I treat any one of the three as enough, and any other claim type as not barred.
- The exact in-force date is not in the files (between 1976-01-01 and 1978-01-01) and the header Case has no date, so no date check is made. Please confirm.
- Whether Section 1785.31 applies is taken as a given fact, as the header says.
- Whether "malice or willful intent" must be proved or merely alleged is left to the caller through the header flag.
-/

/-!
## Points a checker marked as unclear or missing

- the plaintiff being a 'consumer' is assumed rather than tested. A non-consumer plaintiff is not barred by the words.
-/

namespace CaliforniaLaw.CIV.S1785_32

/-- Type of action brought. -/
inductive ClaimType where
  /-- Defamation. -/
  | defamation
  /-- Invasion of privacy. -/
  | invasionOfPrivacy
  /-- Negligence. -/
  | negligence
  /-- Any other kind of action. -/
  | other
  deriving DecidableEq, Repr

/-- Who is being sued. -/
inductive Defendant where
  /-- A consumer reporting agency. -/
  | reportingAgency
  /-- A user of information. -/
  | userOfInformation
  /-- A person who furnishes information to a consumer reporting agency. -/
  | furnisher
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- One action brought by a consumer. -/
structure Case where
  /-- Type of action. -/
  claimType : ClaimType := ClaimType.other
  /-- The action is with respect to the reporting of information. -/
  aboutReportingOfInformation : Bool := true
  /-- Who is being sued. -/
  defendant : Defendant := Defendant.other
  /-- The action is based on information disclosed pursuant to Section 1785.10, 1785.15 or 1785.20. -/
  basedOnDisclosedInformation : Bool := false
  /-- The exception in Section 1785.31 applies (left to that section). -/
  section1785_31Applies : Bool := false
  /-- The claim concerns false information furnished with malice or willful intent to injure the consumer. -/
  falseInfoWithMaliceOrWillfulIntent : Bool := false
  deriving DecidableEq, Repr

def barredClaimType (c : Case) : Bool :=
  match c.claimType with
  | ClaimType.defamation => true
  | ClaimType.invasionOfPrivacy => true
  | ClaimType.negligence => true
  | ClaimType.other => false

def barredDefendant (c : Case) : Bool :=
  match c.defendant with
  | Defendant.reportingAgency => true
  | Defendant.userOfInformation => true
  | Defendant.furnisher => true
  | Defendant.other => false

-- "Except as provided in Section 1785.31, no consumer may bring any action or proceeding in the
-- nature of defamation, invasion of privacy or negligence with respect to the reporting of
-- information against any consumer reporting agency, any user of information, or any person who
-- furnishes information to a consumer reporting agency, based on information disclosed pursuant
-- to Section 1785.10, 1785.15 or 1785.20 of this title, except as to false information furnished
-- with malice or willful intent to injure such consumer."
/-- True if this section bars the action. Does NOT cover other defenses or the merits. -/
def actionBarred (c : Case) : Bool :=
  barredClaimType c && c.aboutReportingOfInformation && barredDefendant c
    && c.basedOnDisclosedInformation && !c.section1785_31Applies
    && !c.falseInfoWithMaliceOrWillfulIntent

def barredCase : Case :=
  { claimType := ClaimType.defamation, defendant := Defendant.reportingAgency,
    basedOnDisclosedInformation := true }

#guard actionBarred barredCase = true
#guard actionBarred { barredCase with claimType := ClaimType.invasionOfPrivacy } = true
#guard actionBarred { barredCase with claimType := ClaimType.negligence } = true
#guard actionBarred { barredCase with claimType := ClaimType.other } = false
#guard actionBarred { barredCase with defendant := Defendant.userOfInformation } = true
#guard actionBarred { barredCase with defendant := Defendant.furnisher } = true
#guard actionBarred { barredCase with defendant := Defendant.other } = false
#guard actionBarred { barredCase with basedOnDisclosedInformation := false } = false
#guard actionBarred { barredCase with aboutReportingOfInformation := false } = false
#guard actionBarred { barredCase with section1785_31Applies := true } = false
#guard actionBarred { barredCase with falseInfoWithMaliceOrWillfulIntent := true } = false
#guard actionBarred {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defamation vs agency (P01): defamation against agency based on disclosed info
#guard (actionBarred {claimType := ClaimType.defamation, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := true} == true)

-- privacy vs user (P01): invasion of privacy against user
#guard (actionBarred {claimType := ClaimType.invasionOfPrivacy, defendant := Defendant.userOfInformation, basedOnDisclosedInformation := true} == true)

-- negligence vs furnisher (P01): negligence against furnisher
#guard (actionBarred {claimType := ClaimType.negligence, defendant := Defendant.furnisher, basedOnDisclosedInformation := true} == true)

-- other claim type (P01): only defamation, privacy, negligence
#guard (actionBarred {claimType := ClaimType.other, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := true} == false)

-- other defendant (P01): only agency, user, furnisher
#guard (actionBarred {claimType := ClaimType.defamation, defendant := Defendant.other, basedOnDisclosedInformation := true} == false)

-- not based on disclosed info (P01): must be based on disclosure under 1785.10/.15/.20
#guard (actionBarred {claimType := ClaimType.defamation, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := false} == false)

-- 1785.31 exception (P01): except as provided in 1785.31
#guard (actionBarred {claimType := ClaimType.negligence, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := true, section1785_31Applies := true} == false)

-- malice exception (P01): false info with malice excepted
#guard (actionBarred {claimType := ClaimType.defamation, defendant := Defendant.furnisher, basedOnDisclosedInformation := true, falseInfoWithMaliceOrWillfulIntent := true} == false)

-- malice exception vs user (P01): false info with malice excepted
#guard (actionBarred {claimType := ClaimType.invasionOfPrivacy, defendant := Defendant.userOfInformation, basedOnDisclosedInformation := true, falseInfoWithMaliceOrWillfulIntent := true} == false)

-- not about reporting (P01): must be with respect to reporting of information
#guard (actionBarred {claimType := ClaimType.defamation, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := true, aboutReportingOfInformation := false} == false)

-- defaults (P01): other claim, other defendant
#guard (actionBarred {} == false)

-- negligence vs agency (P01): barred
#guard (actionBarred {claimType := ClaimType.negligence, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := true} == true)

-- both exceptions (P01): excepted
#guard (actionBarred {claimType := ClaimType.defamation, defendant := Defendant.reportingAgency, basedOnDisclosedInformation := true, section1785_31Applies := true, falseInfoWithMaliceOrWillfulIntent := true} == false)

-- other claim, other defendant, based (P01): outside both lists
#guard (actionBarred {claimType := ClaimType.other, defendant := Defendant.other, basedOnDisclosedInformation := true} == false)

end CaliforniaLaw.CIV.S1785_32
