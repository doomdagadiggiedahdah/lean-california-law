/-!
# Civil Code § 1738.6

Status: **passed**

## The law

Stats. 1975, Ch. 953. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** A consignment of a work of fine art shall result in all of the following:

**P02** (a) The art dealer, after delivery of the work of fine art, shall constitute an agent of the artist for the purpose of sale or exhibition of the consigned work of fine art within the State of California.

**P03** (b) The work of fine art shall constitute property held in trust by the consignee for the benefit of the consignor, and shall not be subject to claim by a creditor of the consignee.

**P04** (c) The consignee shall
be responsible for the loss of, or damage to, the work of fine art.

**P05** (d) The proceeds from the sale of the work of fine art shall constitute funds held in trust by the consignee for the benefit of the consignor.

**P06** Such proceeds shall first be applied to pay any balance due to the consignor, unless the consignor expressly agrees otherwise in writing.
-/

/-!
## Choices made where the text is open

- "First applied to pay any balance due": I take the amount as the lesser of the proceeds and the balance due. Is that right?
- For a consignment that is not fine art, I let the creditor-claim flag decide, since this section says nothing about it.
- The "consigns of a work of fine art" definition is elsewhere. I rely on the header flag.
- The loss or damage rule has no exceptions in this text. Should fault, or agreements about risk, matter?
- If there is no fine art consignment, whether the work "may be subject" to a creditor's claim: this section gives no protection then, but it does not say that the work is subject to the claim.
- If there is no fine art consignment, what amount of proceeds must first be applied.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not model agency after delivery for sale or exhibition within California (P02), or the trust status of the proceeds (P05).
- The code has no flag for an agreement that is express but not written, or that is made by someone other than the consignor. The 'otherwise in writing' flag folds in those requirements.
-/

namespace CaliforniaLaw.CIV.S1738_6

/-- Facts about a consignment of fine art (CIV 1738.6). -/
structure Case where
  /-- There is a consignment of a work of fine art (defined elsewhere; yes/no). P01 -/
  isFineArtConsignment : Bool := true
  /-- Value in cents of loss of, or damage to, the work while with the consignee. P04 -/
  lossOrDamageCents : Nat := 0
  /-- A creditor of the consignee claims the work. P03 -/
  creditorOfConsigneeClaimsWork : Bool := false
  /-- Proceeds in cents from the sale of the work. P05 -/
  saleProceedsCents : Nat := 0
  /-- Balance in cents due to the consignor. P06 -/
  balanceDueConsignorCents : Nat := 0
  /-- The consignor expressly agreed otherwise in writing about applying proceeds first to the balance due. P06 -/
  consignorAgreedOtherwiseInWriting : Bool := false
  deriving DecidableEq, Repr

/-- Amount in cents of the loss or damage that the consignee is responsible for (P04). 0 if not a fine art consignment. -/
/-
"(c) The consignee shall be responsible for the loss of, or damage to, the work of fine art."
-/
def consigneeResponsibleCents (c : Case) : Nat :=
  if c.isFineArtConsignment then c.lossOrDamageCents else 0

/-- Amount in cents of the sale proceeds that must first be applied to the balance due to the consignor (P06). 0 if the consignor agreed otherwise in writing. Does NOT cover remaining proceeds. -/
/-
"Such proceeds shall first be applied to pay any balance due to the consignor, unless the consignor expressly agrees otherwise in writing."
Reading: the amount is the lesser of the proceeds and the balance due.
-/
def proceedsFirstAppliedCents (c : Case) : Nat :=
  if c.isFineArtConsignment && !c.consignorAgreedOtherwiseInWriting then
    Nat.min c.saleProceedsCents c.balanceDueConsignorCents
  else 0

/-- True if the work may be subject to the claim of the consignee's creditor (P03). -/
/-
"(b) ... shall not be subject to claim by a creditor of the consignee."
Reading: for a non-fine-art consignment this section does not bar the claim, so the claim flag decides.
-/
def workSubjectToCreditorClaim (c : Case) : Bool :=
  if c.isFineArtConsignment then false else c.creditorOfConsigneeClaimsWork

#guard consigneeResponsibleCents { lossOrDamageCents := 500 } = 500
#guard consigneeResponsibleCents {} = 0
#guard consigneeResponsibleCents { isFineArtConsignment := false, lossOrDamageCents := 500 } = 0
#guard proceedsFirstAppliedCents { saleProceedsCents := 1000, balanceDueConsignorCents := 1000 } = 1000
#guard proceedsFirstAppliedCents { saleProceedsCents := 1000, balanceDueConsignorCents := 1001 } = 1000
#guard proceedsFirstAppliedCents { saleProceedsCents := 1000, balanceDueConsignorCents := 999 } = 999
#guard proceedsFirstAppliedCents { saleProceedsCents := 1000, balanceDueConsignorCents := 500, consignorAgreedOtherwiseInWriting := true } = 0
#guard proceedsFirstAppliedCents { isFineArtConsignment := false, saleProceedsCents := 1000, balanceDueConsignorCents := 500 } = 0
#guard workSubjectToCreditorClaim { creditorOfConsigneeClaimsWork := true } = false
#guard workSubjectToCreditorClaim { isFineArtConsignment := false, creditorOfConsigneeClaimsWork := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- loss responsible (P04): consignee responsible for loss
#guard (consigneeResponsibleCents {lossOrDamageCents := 250000} == 250000)

-- no loss (P04): nothing lost
#guard (consigneeResponsibleCents {lossOrDamageCents := 0} == 0)

-- not consignment loss (P01 P04): header: 0 if not consignment
#guard (consigneeResponsibleCents {isFineArtConsignment := false, lossOrDamageCents := 250000} == 0)

-- proceeds exceed balance (P06): pay the balance due
#guard (proceedsFirstAppliedCents {saleProceedsCents := 100000, balanceDueConsignorCents := 60000} == 60000)

-- proceeds below balance (P06): all proceeds applied
#guard (proceedsFirstAppliedCents {saleProceedsCents := 40000, balanceDueConsignorCents := 60000} == 40000)

-- proceeds equal balance (P06): equal
#guard (proceedsFirstAppliedCents {saleProceedsCents := 60000, balanceDueConsignorCents := 60000} == 60000)

-- balance one over proceeds (P06): only proceeds available
#guard (proceedsFirstAppliedCents {saleProceedsCents := 60000, balanceDueConsignorCents := 60001} == 60000)

-- no balance (P06): nothing due
#guard (proceedsFirstAppliedCents {saleProceedsCents := 60000, balanceDueConsignorCents := 0} == 0)

-- agreed otherwise (P06): unless agreed otherwise in writing
#guard (proceedsFirstAppliedCents {saleProceedsCents := 100000, balanceDueConsignorCents := 60000, consignorAgreedOtherwiseInWriting := true} == 0)

-- creditor claim (P03): not subject to claim
#guard (workSubjectToCreditorClaim {creditorOfConsigneeClaimsWork := true} == false)

-- no creditor claim (P03): not subject to claim
#guard (workSubjectToCreditorClaim {} == false)

-- creditor claim with loss (P03 P04): trust property
#guard (workSubjectToCreditorClaim {creditorOfConsigneeClaimsWork := true, lossOrDamageCents := 500} == false)

-- no proceeds (P06): nothing to apply
#guard (proceedsFirstAppliedCents {saleProceedsCents := 0, balanceDueConsignorCents := 60000} == 0)

end CaliforniaLaw.CIV.S1738_6
