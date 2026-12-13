/-!
# Commercial Code § 4407

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 46 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** If a payor bank has paid an item over the order of the drawer or maker to stop payment, or after an account has been closed, or otherwise under circumstances giving a basis for objection by the drawer or maker, to prevent unjust enrichment and only to the extent necessary to prevent loss to the bank by reason of its payment of the item, the payor bank is subrogated to the rights of all of the following:

**P02** (a) Of any holder in due course on the item against the drawer or maker.

**P03** (b) Of the payee or any other holder of the item against the drawer or maker either on the item or under the transaction out of which the item arose.

**P04** (c) Of the drawer or maker against the payee or any other holder of the item with respect to the transaction out of which the item arose.
-/

/-!
## Choices made where the text is open

- "to prevent unjust enrichment and only to the extent necessary to prevent loss": I read both as conditions, with the cap equal to the bank's loss. Whether unjust enrichment exists is a fact the header supplies.
- Whether the bank's loss is shown by the facts, and how it is measured, is left to a court.
- The subrogation rights in (a) to (c) (which party, which claim) are not modelled, since the header function gives only the cap.
-/

/-!
## Points a checker marked as unclear or missing

- 'to prevent unjust enrichment' is treated as a separate condition (neededToPreventUnjustEnrichment). That is a fair reading of a purpose clause.
-/

namespace CaliforniaLaw.COM.S4407

/-- Circumstances of the payor bank's payment (P01). -/
inductive Circumstance where
  /-- Paid over the drawer's or maker's order to stop payment. -/
  | overStopPayment
  /-- Paid after the account was closed. -/
  | accountClosed
  /-- Other circumstances giving the drawer or maker a basis for objection. -/
  | otherBasisForObjection
  /-- Payment was proper; no basis for objection. -/
  | properPayment
  deriving DecidableEq, Repr

/-- One item paid by a payor bank. -/
structure Case where
  /-- The payor bank actually paid the item (P01). -/
  bankPaidItem : Bool := true
  /-- Circumstances of the payment (P01). -/
  circumstance : Circumstance := Circumstance.properPayment
  /-- Loss in cents the bank would suffer by reason of paying the item, if not subrogated (P01). -/
  bankLossCents : Nat := 0
  /-- Subrogation is needed to prevent unjust enrichment (e.g. of the drawer or maker) (P01). -/
  neededToPreventUnjustEnrichment : Bool := true
  deriving DecidableEq, Repr

-- Helper: payment gave a basis for objection.
def hasBasisForObjection (k : Circumstance) : Bool :=
  match k with
  | Circumstance.overStopPayment => true
  | Circumstance.accountClosed => true
  | Circumstance.otherBasisForObjection => true
  | Circumstance.properPayment => false

/-- Maximum amount, in cents, to which the bank's subrogation extends ("only to the extent necessary to prevent loss"); 0 if no subrogation arises (P01). Does NOT cover which rights (P02-P04) the bank may enforce or against whom. -/
-- "If a payor bank has paid an item over the order of the drawer or maker to stop payment, or after an account has been closed, or otherwise under circumstances giving a basis for objection by the drawer or maker, to prevent unjust enrichment and only to the extent necessary to prevent loss to the bank by reason of its payment of the item, the payor bank is subrogated"
-- The cap is the bank's loss.
def subrogationCapCents (c : Case) : Nat :=
  if c.bankPaidItem && hasBasisForObjection c.circumstance && c.neededToPreventUnjustEnrichment
  then c.bankLossCents else 0

#guard subrogationCapCents { circumstance := Circumstance.overStopPayment, bankLossCents := 10000 } = 10000
#guard subrogationCapCents { circumstance := Circumstance.accountClosed, bankLossCents := 1 } = 1
#guard subrogationCapCents { circumstance := Circumstance.otherBasisForObjection, bankLossCents := 500 } = 500
#guard subrogationCapCents { circumstance := Circumstance.properPayment, bankLossCents := 10000 } = 0
#guard subrogationCapCents { circumstance := Circumstance.overStopPayment, bankLossCents := 0 } = 0
#guard subrogationCapCents { circumstance := Circumstance.overStopPayment, bankLossCents := 10000, bankPaidItem := false } = 0
#guard subrogationCapCents { circumstance := Circumstance.overStopPayment, bankLossCents := 10000, neededToPreventUnjustEnrichment := false } = 0
#guard subrogationCapCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid over stop order (P01): subrogated to extent of loss
#guard (subrogationCapCents {circumstance := Circumstance.overStopPayment, bankLossCents := 10000} == 10000)

-- paid after account closed (P01): account closed is listed
#guard (subrogationCapCents {circumstance := Circumstance.accountClosed, bankLossCents := 5000} == 5000)

-- other basis for objection, 1 cent (P01): other basis for objection is listed
#guard (subrogationCapCents {circumstance := Circumstance.otherBasisForObjection, bankLossCents := 1} == 1)

-- large loss (P01): only to extent necessary to prevent loss
#guard (subrogationCapCents {circumstance := Circumstance.accountClosed, bankLossCents := 123456} == 123456)

-- very large loss stop payment (P01): cap equals loss
#guard (subrogationCapCents {circumstance := Circumstance.overStopPayment, bankLossCents := 999999999} == 999999999)

-- proper payment (P01): no basis for objection
#guard (subrogationCapCents {circumstance := Circumstance.properPayment, bankLossCents := 10000} == 0)

-- proper payment no loss (P01): no subrogation
#guard (subrogationCapCents {circumstance := Circumstance.properPayment} == 0)

-- bank did not pay (P01): requires payment of the item
#guard (subrogationCapCents {bankPaidItem := false, circumstance := Circumstance.overStopPayment, bankLossCents := 10000} == 0)

-- account closed, not paid (P01): requires payment
#guard (subrogationCapCents {bankPaidItem := false, circumstance := Circumstance.accountClosed, bankLossCents := 700} == 0)

-- no unjust enrichment (P01): subrogation is to prevent unjust enrichment
#guard (subrogationCapCents {circumstance := Circumstance.overStopPayment, bankLossCents := 10000, neededToPreventUnjustEnrichment := false} == 0)

-- other basis, no unjust enrichment (P01): subrogation is to prevent unjust enrichment
#guard (subrogationCapCents {circumstance := Circumstance.otherBasisForObjection, bankLossCents := 500, neededToPreventUnjustEnrichment := false} == 0)

-- stop payment, no loss (P01): nothing necessary to prevent loss
#guard (subrogationCapCents {circumstance := Circumstance.overStopPayment, bankLossCents := 0} == 0)

end CaliforniaLaw.COM.S4407
