/-!
# Commercial Code § 3603

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If tender of payment of an obligation to pay an instrument is made to a person entitled to enforce the instrument, the effect of tender is governed by principles of law applicable to tender of payment under a simple contract.

**P02** (b) If tender of payment of an obligation to pay an instrument is made to a person entitled to enforce the instrument and the tender is refused, there is discharge, to the extent of the amount of the tender, of the obligation of an indorser or
accommodation party having a right of recourse with respect to the obligation to which the tender relates.

**P03** (c) If tender of payment of an amount due on an instrument is made to a person entitled to enforce the instrument, the obligation of the obligor to pay interest after the due date on the amount tendered is discharged.

**P04** If presentment is required with respect to an instrument and the obligor is able and ready to pay on the due date at every place of payment stated in the instrument, the obligor is deemed to have made tender of payment on the due date to the person entitled to enforce the instrument.
-/

/-!
## Choices made where the text is open

- Does a deemed tender under P04 also trigger P02 (indorser discharge) and P03 (interest)? I said yes, since it is "deemed to have made tender". The amount for a deemed tender is whatever tenderAmountCents holds.
- P01 (effect of tender governed by simple-contract tender principles) is left to general law and not modelled.
- P02 says "the extent of the amount of the tender"; I did not cap it at the amount due because the header has no field for the amount due.
- Whether a deemed tender under P04 (with no actual tender) discharges post-due-date interest under P03, given the function may be meant to look only at actual tender.
- Whether a deemed tender under P04 can count as a "refused" tender that discharges indorsers under P02.
- Whether deemedTenderOnDueDate should be true when an actual tender was made but P04's conditions are not met.
-/

/-!
## Points a checker marked as unclear or missing

- indorserDischargeCents is not capped at the obligation's amount, and the code allows a deemed tender (P04) to be 'refused'. The text does not address either point.
- interestDischarged is a Bool. The section discharges interest only on 'the amount tendered' and only after the due date, so a partial tender's limited effect cannot be expressed.
- 'an indorser or accommodation party' and 'having a right of recourse' are merged into one Bool, so a party that is an indorser but has no right of recourse cannot be expressed.
- P01 (effect governed by simple-contract tender law) is not modelled, because it depends on outside law.
-/

namespace CaliforniaLaw.COM.S3603

/-- A tender of payment on an instrument. -/
structure Case where
  /-- Tender of payment was made to a person entitled to enforce the instrument (P01-P03). -/
  tenderMade : Bool := false
  /-- Amount tendered, in cents (P02). -/
  tenderAmountCents : Nat := 0
  /-- The tender was refused (P02). -/
  tenderRefused : Bool := false
  /-- An indorser or accommodation party with a right of recourse on the obligation exists (P02). -/
  hasIndorserOrAccommodationParty : Bool := false
  /-- Presentment is required for the instrument (P04). -/
  presentmentRequired : Bool := false
  /-- The obligor was able and ready to pay on the due date at every place of payment stated in the instrument (P04). -/
  ableAndReadyAtEveryPlaceOnDueDate : Bool := false
  deriving DecidableEq, Repr

-- Helper: a tender exists either in fact (tenderMade) or by P04's deeming rule.
-- "If presentment is required ... and the obligor is able and ready to pay on the due
-- date at every place of payment stated in the instrument, the obligor is deemed to
-- have made tender of payment on the due date to the person entitled to enforce".
def tenderExists (c : Case) : Bool :=
  c.tenderMade || (c.presentmentRequired && c.ableAndReadyAtEveryPlaceOnDueDate)

/-- Amount in cents of the obligation of indorsers/accommodation parties discharged by a refused tender (P02). 0 if none. Does NOT cover the effect of tender on the obligor under simple-contract law (P01). -/
-- "If tender of payment of an obligation to pay an instrument is made to a person
-- entitled to enforce the instrument and the tender is refused, there is discharge, to
-- the extent of the amount of the tender, of the obligation of an indorser or
-- accommodation party having a right of recourse".
def indorserDischargeCents (c : Case) : Nat :=
  if tenderExists c && c.tenderRefused && c.hasIndorserOrAccommodationParty then
    c.tenderAmountCents
  else
    0

/-- True if the obligor's duty to pay interest after the due date on the tendered amount is discharged (P03). Does NOT cover interest on any untendered amount. -/
-- "If tender of payment of an amount due on an instrument is made to a person entitled
-- to enforce the instrument, the obligation of the obligor to pay interest after the due
-- date on the amount tendered is discharged." A deemed tender (P04) counts as tender.
def interestDischarged (c : Case) : Bool :=
  tenderExists c

/-- True if the obligor is deemed to have made tender of payment on the due date (P04). -/
def deemedTenderOnDueDate (c : Case) : Bool :=
  c.presentmentRequired && c.ableAndReadyAtEveryPlaceOnDueDate

#guard indorserDischargeCents { tenderMade := true, tenderRefused := true, hasIndorserOrAccommodationParty := true, tenderAmountCents := 500 } == 500
#guard indorserDischargeCents { tenderMade := true, tenderRefused := false, hasIndorserOrAccommodationParty := true, tenderAmountCents := 500 } == 0
#guard indorserDischargeCents { tenderMade := true, tenderRefused := true, hasIndorserOrAccommodationParty := false, tenderAmountCents := 500 } == 0
#guard indorserDischargeCents { tenderMade := false, tenderRefused := true, hasIndorserOrAccommodationParty := true, tenderAmountCents := 500 } == 0
#guard indorserDischargeCents { tenderMade := true, tenderRefused := true, hasIndorserOrAccommodationParty := true, tenderAmountCents := 0 } == 0
#guard interestDischarged { tenderMade := true } == true
#guard interestDischarged {} == false
#guard interestDischarged { presentmentRequired := true, ableAndReadyAtEveryPlaceOnDueDate := true } == true
#guard interestDischarged { presentmentRequired := true } == false
#guard deemedTenderOnDueDate { presentmentRequired := true, ableAndReadyAtEveryPlaceOnDueDate := true } == true
#guard deemedTenderOnDueDate { presentmentRequired := true } == false
#guard deemedTenderOnDueDate { ableAndReadyAtEveryPlaceOnDueDate := true } == false
#guard deemedTenderOnDueDate {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- refused tender with indorser (P02): discharge to extent of amount of tender
#guard (indorserDischargeCents {tenderMade := true, tenderAmountCents := 5000, tenderRefused := true, hasIndorserOrAccommodationParty := true} == 5000)

-- refused tender, different amount (P02): extent of the tender
#guard (indorserDischargeCents {tenderMade := true, tenderAmountCents := 123456, tenderRefused := true, hasIndorserOrAccommodationParty := true} == 123456)

-- tender not refused (P02): P02 requires refusal
#guard (indorserDischargeCents {tenderMade := true, tenderAmountCents := 5000, tenderRefused := false, hasIndorserOrAccommodationParty := true} == 0)

-- refused but no indorser (P02): no indorser or accommodation party to discharge
#guard (indorserDischargeCents {tenderMade := true, tenderAmountCents := 5000, tenderRefused := true, hasIndorserOrAccommodationParty := false} == 0)

-- no tender (P02): no tender made
#guard (indorserDischargeCents {tenderMade := false, tenderAmountCents := 0, hasIndorserOrAccommodationParty := true} == 0)

-- refused zero tender (P02): extent of tender is zero
#guard (indorserDischargeCents {tenderMade := true, tenderAmountCents := 0, tenderRefused := true, hasIndorserOrAccommodationParty := true} == 0)

-- interest discharged on tender (P03): tender to person entitled to enforce discharges post-due interest
#guard (interestDischarged {tenderMade := true, tenderAmountCents := 5000} == true)

-- interest discharged even though refused (P03): P03 has no refusal condition
#guard (interestDischarged {tenderMade := true, tenderAmountCents := 5000, tenderRefused := true} == true)

-- no tender, no interest discharge (P03): no tender, no presentment
#guard (interestDischarged {} == false)

-- deemed tender (P04): presentment required and able and ready at every place
#guard (deemedTenderOnDueDate {presentmentRequired := true, ableAndReadyAtEveryPlaceOnDueDate := true} == true)

-- presentment required but not ready (P04): must be able and ready at every place
#guard (deemedTenderOnDueDate {presentmentRequired := true, ableAndReadyAtEveryPlaceOnDueDate := false} == false)

-- ready but presentment not required (P04): P04 applies only if presentment required
#guard (deemedTenderOnDueDate {presentmentRequired := false, ableAndReadyAtEveryPlaceOnDueDate := true} == false)

-- neither (P04): no conditions met
#guard (deemedTenderOnDueDate {} == false)

end CaliforniaLaw.COM.S3603
