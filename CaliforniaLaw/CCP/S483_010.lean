/-!
# Code of Civil Procedure § 483.010

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 1 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** (a) Except as otherwise provided by statute, an attachment may be issued only in an action on a claim or claims for money, each of which is based upon a contract, express or implied, where the total amount of the claim or claims is a fixed or readily ascertainable amount not less than five hundred dollars ($500) exclusive of costs, interest, and attorney’s fees.

**P02** (b) An attachment may not be issued on a claim which is secured by any interest in real property arising from
agreement, statute, or other rule of law (including any mortgage or deed of trust of realty and any statutory, common law, or equitable lien on real property, but excluding any security interest in fixtures subject to Division 9 (commencing with Section 9101) of the Commercial Code).

**P03** However, an attachment may be issued where the claim was originally so secured but, without any act of the plaintiff or the person to whom the security was given, the security has become valueless or has decreased in value to less than the amount then owing on the claim, in which event the amount to be secured by the attachment shall not exceed the lesser of the amount of the decrease or the difference between the value of the security and the amount then owing on the claim.

**P04** (c) If the action is against a defendant who is a natural person, an attachment may be issued only on a claim which arises out of the conduct by the defendant of a trade, business, or
profession.

**P05** An attachment may not be issued on a claim against a defendant who is a natural person if the claim is based on the sale or lease of property, a license to use property, the furnishing of services, or the loan of money where the property sold or leased, or licensed for use, the services furnished, or the money loaned was used by the defendant primarily for personal, family, or household purposes.

**P06** (d) An attachment may be issued pursuant to this section whether or not other forms of relief are demanded.
-/

/-!
## Choices made where the text is open

- P01: "Except as otherwise provided by statute" is read as attaching only to subdivision (a); the bars in (b) and (c) still apply when another statute allows attachment.
- P01: "each of which is based upon a contract" and a total of at least $500: I test the total only, as the header says, and treat exactly 50000 cents as enough.
- P03: the exception to the real-property bar is read as requiring the header fact securityDecreasedWithoutPlaintiffAct, which already combines "valueless or decreased below the amount owing" and "without any act of the plaintiff".
- P03: the cap uses the stored decrease and the owing-minus-value gap, floored at 0, as the header describes.
- P04 and P05: both limits apply together for a natural-person defendant; for a non-natural defendant neither applies.
- P05: "primarily for personal, family, or household purposes" is read from the header fact; it is not modelled for non-natural defendants.
- Whether "except as otherwise provided by statute" in (a) also lifts the bars in (b) and (c) when another statute allows attachment, or what result applies when another statute allows attachment of a claim under $500.
-/

/-!
## Points a checker marked as unclear or missing

- 'Except as otherwise provided by statute' is applied only to (a) and not to the (b)/(c) bars. A fair reading of the sentence structure.
- the fixture-security exclusion in P02 is folded into the definition of securedByRealProperty rather than modelled separately.
-/

namespace CaliforniaLaw.CCP.S483_010

/-- Facts about one proposed attachment. -/
structure Case where
  /-- A statute other than this section provides otherwise and allows attachment (P01 "except as otherwise provided by statute"). -/
  otherStatuteAllows : Bool := false
  /-- The action is on a claim or claims for money (P01). -/
  actionOnMoneyClaims : Bool := true
  /-- Each claim is based on a contract, express or implied (P01). -/
  allBasedOnContract : Bool := true
  /-- The total amount of the claims is fixed or readily ascertainable (P01). -/
  amountFixedOrAscertainable : Bool := true
  /-- Total amount of the claims in cents, excluding costs, interest and attorney's fees (P01; minimum 50000). -/
  totalClaimCents : Nat := 0
  /-- The claim is secured by an interest in real property arising from agreement, statute or other law, including a mortgage, deed of trust or lien; a security interest in fixtures under Commercial Code Division 9 does not count (P02). -/
  securedByRealProperty : Bool := false
  /-- The security has become valueless or decreased below the amount owing, without any act of the plaintiff or the person to whom the security was given (P03). -/
  securityDecreasedWithoutPlaintiffAct : Bool := false
  /-- Current value of the security in cents (P03). -/
  securityValueCents : Nat := 0
  /-- Amount of the decrease in the security's value, in cents (P03). -/
  securityDecreaseCents : Nat := 0
  /-- Amount now owing on the claim, in cents (P03). -/
  amountOwingCents : Nat := 0
  /-- The defendant is a natural person (P04). -/
  defendantNaturalPerson : Bool := false
  /-- The claim arises out of the defendant's conduct of a trade, business or profession (P04). -/
  arisesFromTradeBusinessProfession : Bool := true
  /-- The claim is based on the sale or lease of property, a license to use property, the furnishing of services, or a loan of money (P05). -/
  claimIsSaleLeaseLicenseServiceOrLoan : Bool := false
  /-- The property, services or money was used by the defendant primarily for personal, family or household purposes (P05). -/
  usedPrimarilyPersonalFamilyHousehold : Bool := false
  /-- Other forms of relief are also demanded in the action (P06; has no effect). -/
  otherReliefDemanded : Bool := false
  deriving DecidableEq, Repr

/-- P01 requirements, or another statute allows it. -/
/- P01: "Except as otherwise provided by statute, an attachment may be issued only in an action on a claim or claims for money, each of which is based upon a contract, express or implied, where the total amount ... is a fixed or readily ascertainable amount not less than five hundred dollars ($500) exclusive of costs, interest, and attorney's fees."
   The "except" attaches to subdivision (a) only; (b) and (c) are separate prohibitions. -/
def meetsSubdivisionA (c : Case) : Bool :=
  c.otherStatuteAllows
    || (c.actionOnMoneyClaims && c.allBasedOnContract && c.amountFixedOrAscertainable
        && decide (c.totalClaimCents ≥ 50000))

/-- P02-P03: not barred by real property security. -/
/- P02: "An attachment may not be issued on a claim which is secured by any interest in real property ..."
   P03: "However, an attachment may be issued where the claim was originally so secured but, without any act of the plaintiff ..., the security has become valueless or has decreased in value to less than the amount then owing on the claim" -/
def passesSubdivisionB (c : Case) : Bool :=
  !c.securedByRealProperty || c.securityDecreasedWithoutPlaintiffAct

/-- P04-P05: natural person defendant limits. -/
/- P04: "If the action is against a defendant who is a natural person, an attachment may be issued only on a claim which arises out of the conduct by the defendant of a trade, business, or profession."
   P05: "An attachment may not be issued on a claim against a defendant who is a natural person if the claim is based on the sale or lease of property, a license ..., the furnishing of services, or the loan of money where [it] was used by the defendant primarily for personal, family, or household purposes." -/
def passesSubdivisionC (c : Case) : Bool :=
  !c.defendantNaturalPerson
    || (c.arisesFromTradeBusinessProfession
        && !(c.claimIsSaleLeaseLicenseServiceOrLoan && c.usedPrimarilyPersonalFamilyHousehold))

/-- Whether an attachment may be issued under this section, ignoring the P03 cap on amount. Does not cover the other requirements for attachment found elsewhere. -/
/- P06: "An attachment may be issued pursuant to this section whether or not other forms of relief are demanded." So otherReliefDemanded is ignored. -/
def attachmentMayIssue (c : Case) : Bool :=
  meetsSubdivisionA c && passesSubdivisionB c && passesSubdivisionC c

/-- In cents, the most that the attachment may secure when the claim was originally secured by real property but the security decreased (P03): the lesser of the decrease and (amount owing minus security value, floored at 0). 0 if that rule does not apply. Does not cover the unsecured case. -/
/- P03: "the amount to be secured by the attachment shall not exceed the lesser of the amount of the decrease or the difference between the value of the security and the amount then owing on the claim." -/
def securedAttachmentCapCents (c : Case) : Nat :=
  if c.securedByRealProperty && c.securityDecreasedWithoutPlaintiffAct then
    Nat.min c.securityDecreaseCents (c.amountOwingCents - c.securityValueCents)
  else 0

#guard attachmentMayIssue { totalClaimCents := 50000 } == true
#guard attachmentMayIssue { totalClaimCents := 49999 } == false
#guard attachmentMayIssue { totalClaimCents := 49999, otherStatuteAllows := true } == true
#guard attachmentMayIssue { totalClaimCents := 50000, actionOnMoneyClaims := false } == false
#guard attachmentMayIssue { totalClaimCents := 50000, allBasedOnContract := false } == false
#guard attachmentMayIssue { totalClaimCents := 50000, amountFixedOrAscertainable := false } == false
#guard attachmentMayIssue { totalClaimCents := 50000, otherReliefDemanded := true } == true
#guard attachmentMayIssue { totalClaimCents := 50000, securedByRealProperty := true } == false
#guard attachmentMayIssue { totalClaimCents := 50000, securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true } == true
#guard attachmentMayIssue { totalClaimCents := 50000, otherStatuteAllows := true, securedByRealProperty := true } == false
#guard attachmentMayIssue { totalClaimCents := 50000, defendantNaturalPerson := true } == true
#guard attachmentMayIssue { totalClaimCents := 50000, defendantNaturalPerson := true, arisesFromTradeBusinessProfession := false } == false
#guard attachmentMayIssue { totalClaimCents := 50000, defendantNaturalPerson := true, claimIsSaleLeaseLicenseServiceOrLoan := true, usedPrimarilyPersonalFamilyHousehold := true } == false
#guard attachmentMayIssue { totalClaimCents := 50000, defendantNaturalPerson := true, claimIsSaleLeaseLicenseServiceOrLoan := true } == true
#guard attachmentMayIssue { totalClaimCents := 50000, claimIsSaleLeaseLicenseServiceOrLoan := true, usedPrimarilyPersonalFamilyHousehold := true } == true
#guard securedAttachmentCapCents { securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityDecreaseCents := 30000, securityValueCents := 10000, amountOwingCents := 50000 } == 30000
#guard securedAttachmentCapCents { securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityDecreaseCents := 60000, securityValueCents := 10000, amountOwingCents := 50000 } == 40000
#guard securedAttachmentCapCents { securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityDecreaseCents := 60000, securityValueCents := 70000, amountOwingCents := 50000 } == 0
#guard securedAttachmentCapCents { securedByRealProperty := true, securityDecreaseCents := 30000, securityValueCents := 10000, amountOwingCents := 50000 } == 0
#guard securedAttachmentCapCents { securityDecreaseCents := 30000, securityValueCents := 10000, amountOwingCents := 50000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $500 (P01): not less than $500
#guard (attachmentMayIssue {totalClaimCents := 50000} == true)

-- one cent under (P01): below $500
#guard (attachmentMayIssue {totalClaimCents := 49999} == false)

-- one cent over (P01): above minimum
#guard (attachmentMayIssue {totalClaimCents := 50001} == true)

-- not contract (P01): each claim must be contract based
#guard (attachmentMayIssue {totalClaimCents := 100000, allBasedOnContract := false} == false)

-- not money (P01): claims for money only
#guard (attachmentMayIssue {totalClaimCents := 100000, actionOnMoneyClaims := false} == false)

-- not fixed (P01): must be fixed or readily ascertainable
#guard (attachmentMayIssue {totalClaimCents := 100000, amountFixedOrAscertainable := false} == false)

-- secured by real property (P02): barred
#guard (attachmentMayIssue {totalClaimCents := 100000, securedByRealProperty := true} == false)

-- security decreased without plaintiff act (P03): P03 exception
#guard (attachmentMayIssue {totalClaimCents := 100000, securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityValueCents := 70000, securityDecreaseCents := 50000, amountOwingCents := 100000} == true)

-- natural person business claim (P04): arises from trade
#guard (attachmentMayIssue {totalClaimCents := 100000, defendantNaturalPerson := true} == true)

-- natural person non-business (P04): must arise from trade/business/profession
#guard (attachmentMayIssue {totalClaimCents := 100000, defendantNaturalPerson := true, arisesFromTradeBusinessProfession := false} == false)

-- natural person personal-use loan (P05): consumer-use bar
#guard (attachmentMayIssue {totalClaimCents := 100000, defendantNaturalPerson := true, claimIsSaleLeaseLicenseServiceOrLoan := true, usedPrimarilyPersonalFamilyHousehold := true} == false)

-- natural person business-use loan (P05): not personal use
#guard (attachmentMayIssue {totalClaimCents := 100000, defendantNaturalPerson := true, claimIsSaleLeaseLicenseServiceOrLoan := true, usedPrimarilyPersonalFamilyHousehold := false} == true)

-- entity personal-use sale (P05): P05 only for natural persons
#guard (attachmentMayIssue {totalClaimCents := 100000, defendantNaturalPerson := false, claimIsSaleLeaseLicenseServiceOrLoan := true, usedPrimarilyPersonalFamilyHousehold := true} == true)

-- other relief demanded (P06): no effect
#guard (attachmentMayIssue {totalClaimCents := 100000, otherReliefDemanded := true} == true)

-- cap limited by gap (P03): min(50000, 100000-70000=30000)
#guard (securedAttachmentCapCents {securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityValueCents := 70000, securityDecreaseCents := 50000, amountOwingCents := 100000} == 30000)

-- cap limited by decrease (P03): min(30000, 80000)
#guard (securedAttachmentCapCents {securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityValueCents := 20000, securityDecreaseCents := 30000, amountOwingCents := 100000} == 30000)

-- valueless security (P03): min(150000, 100000)
#guard (securedAttachmentCapCents {securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityValueCents := 0, securityDecreaseCents := 150000, amountOwingCents := 100000} == 100000)

-- cap not secured (P03): rule does not apply
#guard (securedAttachmentCapCents {securityValueCents := 70000, securityDecreaseCents := 50000, amountOwingCents := 100000} == 0)

-- cap secured not decreased (P03): rule does not apply
#guard (securedAttachmentCapCents {securedByRealProperty := true, securityValueCents := 70000, securityDecreaseCents := 50000, amountOwingCents := 100000} == 0)

-- cap equal values (P03): min(40000, 40000)
#guard (securedAttachmentCapCents {securedByRealProperty := true, securityDecreasedWithoutPlaintiffAct := true, securityValueCents := 60000, securityDecreaseCents := 40000, amountOwingCents := 100000} == 40000)

end CaliforniaLaw.CCP.S483_010
