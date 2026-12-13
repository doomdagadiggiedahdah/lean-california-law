/-!
# Code of Civil Procedure § 483.013

Status: **passed**

## The law

Stats. 2009, Ch. 162, Sec. 2 (SB 285, 2009-10 session). In force from 2010-01-01.

**P01** Notwithstanding Section 483.010, federal disability benefits awarded to veterans for service-connected disabilities pursuant to Chapter 11 of Title 38 of the United States Code shall be exempt from the claim of creditors, and shall not be liable to attachment, levy, or seizure by or under any legal or equitable process whatsoever, as provided by federal law.

**P02** This section does not apply to that portion of service-connected disability benefits that are subject to child and spousal
support enforcement under Section 659(h)(1)(A)(ii)(V) of Title 42 of the United States Code.
-/

/-!
## Choices made where the text is open

- P01: "as provided by federal law" is not modelled; I assume the exemption is the whole benefit less the P02 portion.
- P02: "does not apply to that portion" I read as the support-enforceable portion is not exempt; supportEnforceableCents larger than the benefit is capped at the benefit.
- Support-enforceable portion larger than the total benefit: the section does not say what to do.
-/

/-!
## Points a checker marked as unclear or missing

- the P01 elements (federal, disability, veteran, service-connected, Chapter 11) are collapsed into one Bool. Whether the creditor is a support creditor is not modelled; the text makes the support portion non-exempt regardless of who the creditor is, so this does not change an answer.
-/

namespace CaliforniaLaw.CCP.S483_013

/-- Facts about veterans' disability benefits subject to a creditor's claim. -/
structure Case where
  /-- P01: the benefits are federal disability benefits awarded to veterans for service-connected disabilities under Chapter 11 of Title 38 U.S.C. -/
  isChapter11VABenefit : Bool := false
  /-- P01: total amount of the benefits at issue, in cents. -/
  benefitCents : Nat := 0
  /-- P02: portion of the benefits subject to child and spousal support enforcement under 42 U.S.C. 659(h)(1)(A)(ii)(V), in cents. -/
  supportEnforceableCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents of the benefits exempt from creditors' claims, attachment, levy or seizure (P01, P02). 0 if not Chapter 11 benefits. -/
/- P01: "federal disability benefits awarded to veterans for service-connected disabilities pursuant to Chapter 11 of Title 38 of the United States Code shall be exempt from the claim of creditors, and shall not be liable to attachment, levy, or seizure ..."
   P02: "This section does not apply to that portion of service-connected disability benefits that are subject to child and spousal support enforcement ..."
   Exempt = benefit minus the support-enforceable portion (floored at 0). -/
def exemptCents (c : Case) : Nat :=
  if c.isChapter11VABenefit then c.benefitCents - Nat.min c.supportEnforceableCents c.benefitCents else 0

#guard exemptCents { isChapter11VABenefit := true, benefitCents := 100000 } == 100000
#guard exemptCents { benefitCents := 100000 } == 0
#guard exemptCents { isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 30000 } == 70000
#guard exemptCents { isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 100000 } == 0
#guard exemptCents { isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 99999 } == 1
#guard exemptCents { isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 100001 } == 0
#guard exemptCents { isChapter11VABenefit := true, benefitCents := 0 } == 0
#guard exemptCents { benefitCents := 5, supportEnforceableCents := 2 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all exempt (P01): no support portion
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 100000} == 100000)

-- support portion carved out (P01 P02): 100000 - 30000
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 30000} == 70000)

-- not chapter 11 (P01): section only covers chapter 11 benefits
#guard (exemptCents {isChapter11VABenefit := false, benefitCents := 100000} == 0)

-- all subject to support (P02): entire amount subject to support
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 100000} == 0)

-- zero benefit (P01): nothing to exempt
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 0} == 0)

-- not chapter 11 with support (P01 P02): not covered
#guard (exemptCents {isChapter11VABenefit := false, benefitCents := 100000, supportEnforceableCents := 30000} == 0)

-- one cent support (P02): 100000 - 1
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 1} == 99999)

-- one cent left (P02): 100000 - 99999
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 100000, supportEnforceableCents := 99999} == 1)

-- one cent benefit (P01): exempt
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 1} == 1)

-- odd amounts (P01 P02): 250050 - 50
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 250050, supportEnforceableCents := 50} == 250000)

-- defaults (P01): not chapter 11
#guard (exemptCents {} == 0)

-- another split (P01 P02): 12345 - 2345
#guard (exemptCents {isChapter11VABenefit := true, benefitCents := 12345, supportEnforceableCents := 2345} == 10000)

end CaliforniaLaw.CCP.S483_013
