/-!
# Business and Professions Code § 17550.46

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 24 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** (a) The Attorney General or his or her delegate shall approve any claim form which shall be provided to a person aggrieved by the Travel Consumer Restitution Corporation to be submitted by a person aggrieved in order to obtain payment from the restitution fund.

**P02** The claim form shall require the person aggrieved to provide the corporation with information which is sufficient to decide whether payment is to be made to that person.

**P03** The information must include all of the following:

**P04** (1) The name, address, and telephone number of the person aggrieved.

**P05** (2) The date, form, and amount of each payment and evidence thereof.

**P06** (3) The amount of the claim and specific basis therefor.

**P07** (4) Any written agreements, correspondence, or other documentation relevant to the transaction and to the transportation or travel services which were purchased and not provided.

**P08** (5) Identification of the transportation or travel services which were purchased and not provided.

**P09** (6) Description of any payment or reimbursement or alternative transportation or travel services received by the person aggrieved for the transportation or purchased travel services which were not provided.

**P10** (b) If any required information is unavailable to the person aggrieved, the person shall so state in the claim form, explaining why the information is unavailable.

**P11** The corporation may require any other additional information as may be necessary to decide the claim.

**P12** Failure to provide any required information or documentation or an adequate explanation as to why the information is unavailable shall constitute grounds for denial of a claim.

**P13** (c) The person aggrieved who submits a claim form shall sign the form stating, under penalty of perjury pursuant to the laws of the State of California, that the information contained in the form and any statements by the person making the claim submitted therewith are true and correct.
-/

/-!
## Choices made where the text is open

- Whether an explanation of unavailability is "adequate" is left to the corporation or a court; the header gives it as a given status (unavailableExplained vs missing).
- "Shall constitute grounds for denial" is read as permission to deny, not a duty; groundsForDenial only says denial is allowed.
- Whether an unsigned or wrongly signed form is itself grounds for denial is not stated; groundsForDenial ignores the signature and formComplete includes it.
- Whether the corporation's "additional information" (P11) must be requested before its absence is grounds for denial is taken as given by the additionalInfo field.
-/

/-!
## Points a checker marked as unclear or missing

- The Attorney General's approval of the claim form (P01) is not modeled. Nothing says whether a missing signature is itself grounds for denial; P12 lists only missing information or documentation.
-/

namespace CaliforniaLaw.BPC.S17550_46

/-- Status of one item of required claim-form information. -/
inductive InfoStatus where
  /-- The information was provided. -/
  | provided
  /-- P10: unavailable, and the claim form states so with an adequate explanation of why. -/
  | unavailableExplained
  /-- Neither provided nor adequately explained. -/
  | missing
  deriving DecidableEq, Repr

/-- A claim form to the Travel Consumer Restitution Corporation restitution fund. -/
structure Case where
  /-- P04: name, address and telephone number of the person aggrieved. -/
  contactInfo : InfoStatus := InfoStatus.provided
  /-- P05: date, form and amount of each payment, and evidence. -/
  paymentInfo : InfoStatus := InfoStatus.provided
  /-- P06: the amount of the claim and its specific basis. -/
  claimAmountAndBasis : InfoStatus := InfoStatus.provided
  /-- P07: written agreements, correspondence and other documentation on the transaction and the services purchased and not provided. -/
  documentation : InfoStatus := InfoStatus.provided
  /-- P08: identification of the services purchased and not provided. -/
  servicesIdentified : InfoStatus := InfoStatus.provided
  /-- P09: description of any payment, reimbursement or alternative services received. -/
  reimbursementDescription : InfoStatus := InfoStatus.provided
  /-- P11: additional information the corporation required as necessary to decide the claim. `provided` if none was required. -/
  additionalInfo : InfoStatus := InfoStatus.provided
  /-- P13: the person aggrieved signed the form stating under penalty of perjury that the information and statements are true and correct. -/
  signedUnderPenaltyOfPerjury : Bool := true
  deriving DecidableEq, Repr

/-- Helper: an item is missing without adequate explanation. -/
def isMissing (s : InfoStatus) : Bool :=
  s == InfoStatus.missing

/-- True if the claim may be denied because any required information or documentation (P04-P09, and any additional information under P11) is missing without an adequate explanation (P12). Does NOT consider the signature requirement or the merits. -/
-- "Failure to provide any required information or documentation or an adequate explanation as to why the information is unavailable shall constitute grounds for denial of a claim."
-- "(b) If any required information is unavailable ..., the person shall so state in the claim form, explaining why..."
def groundsForDenial (c : Case) : Bool :=
  isMissing c.contactInfo || isMissing c.paymentInfo || isMissing c.claimAmountAndBasis ||
  isMissing c.documentation || isMissing c.servicesIdentified ||
  isMissing c.reimbursementDescription || isMissing c.additionalInfo

/-- True if the claim form fully complies: no required item missing and the signed perjury statement present (P03-P13). -/
-- "(c) The person aggrieved who submits a claim form shall sign the form stating, under penalty of perjury ..., that the information ... [is] true and correct."
def formComplete (c : Case) : Bool :=
  !groundsForDenial c && c.signedUnderPenaltyOfPerjury

#guard groundsForDenial {} == false
#guard groundsForDenial { contactInfo := InfoStatus.missing } == true
#guard groundsForDenial { paymentInfo := InfoStatus.missing } == true
#guard groundsForDenial { claimAmountAndBasis := InfoStatus.missing } == true
#guard groundsForDenial { documentation := InfoStatus.missing } == true
#guard groundsForDenial { servicesIdentified := InfoStatus.missing } == true
#guard groundsForDenial { reimbursementDescription := InfoStatus.missing } == true
#guard groundsForDenial { additionalInfo := InfoStatus.missing } == true
#guard groundsForDenial { contactInfo := InfoStatus.unavailableExplained } == false
#guard formComplete {} == true
#guard formComplete { signedUnderPenaltyOfPerjury := false } == false
#guard formComplete { documentation := InfoStatus.unavailableExplained } == true
#guard formComplete { documentation := InfoStatus.missing } == false
#guard formComplete { additionalInfo := InfoStatus.missing } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all provided: no denial ground (P03 P12): all info provided
#guard (groundsForDenial {} == false)

-- contact missing (P04 P12): required info missing without explanation
#guard (groundsForDenial {contactInfo := InfoStatus.missing} == true)

-- payment info missing (P05 P12): required info missing
#guard (groundsForDenial {paymentInfo := InfoStatus.missing} == true)

-- claim amount missing (P06 P12): required info missing
#guard (groundsForDenial {claimAmountAndBasis := InfoStatus.missing} == true)

-- documentation missing (P07 P12): required documentation missing
#guard (groundsForDenial {documentation := InfoStatus.missing} == true)

-- services not identified (P08 P12): required info missing
#guard (groundsForDenial {servicesIdentified := InfoStatus.missing} == true)

-- reimbursement description missing (P09 P12): required info missing
#guard (groundsForDenial {reimbursementDescription := InfoStatus.missing} == true)

-- additional info missing (P11 P12): required additional info missing
#guard (groundsForDenial {additionalInfo := InfoStatus.missing} == true)

-- documentation unavailable explained (P10 P12): adequate explanation given
#guard (groundsForDenial {documentation := InfoStatus.unavailableExplained} == false)

-- all unavailable explained (P10 P12): each item adequately explained
#guard (groundsForDenial {contactInfo := InfoStatus.unavailableExplained, paymentInfo := InfoStatus.unavailableExplained, claimAmountAndBasis := InfoStatus.unavailableExplained, documentation := InfoStatus.unavailableExplained, servicesIdentified := InfoStatus.unavailableExplained, reimbursementDescription := InfoStatus.unavailableExplained, additionalInfo := InfoStatus.unavailableExplained} == false)

-- explained plus one missing (P10 P12): one item missing
#guard (groundsForDenial {paymentInfo := InfoStatus.unavailableExplained, servicesIdentified := InfoStatus.missing} == true)

-- unsigned form not a P12 ground (P12 P13): header: denial ground ignores signature
#guard (groundsForDenial {signedUnderPenaltyOfPerjury := false} == false)

-- complete form (P03 P13): all provided and signed
#guard (formComplete {} == true)

-- unsigned form incomplete (P13): must sign under penalty of perjury
#guard (formComplete {signedUnderPenaltyOfPerjury := false} == false)

-- missing item incomplete (P03 P06): required item missing
#guard (formComplete {claimAmountAndBasis := InfoStatus.missing} == false)

-- explained item complete (P10 P13): unavailability stated and explained
#guard (formComplete {contactInfo := InfoStatus.unavailableExplained} == true)

-- missing and unsigned (P12 P13): both defects
#guard (formComplete {additionalInfo := InfoStatus.missing, signedUnderPenaltyOfPerjury := false} == false)

end CaliforniaLaw.BPC.S17550_46
