/-!
# Commercial Code § 3415

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Subject to subdivisions (b), (c), and (d) and to subdivision (d) of Section 3419, if an instrument is dishonored, an indorser is obliged to pay the amount due on the instrument (1) according to the terms of the instrument at the time it was indorsed, or (2) if the indorser indorsed an incomplete instrument, according to its terms when completed, to the extent stated in Sections 3115 and 3407.

**P02** The obligation of the indorser is owed to a person entitled to enforce the instrument or to a subsequent indorser who paid the instrument under this
section.

**P03** (b) If an indorsement states that it is made “without recourse” or otherwise disclaims liability of the indorser, the indorser is not liable under subdivision (a) to pay the instrument.

**P04** (c) If notice of dishonor of an instrument is required by Section 3503 and notice of dishonor complying with that section is not given to an indorser, the liability of the indorser under subdivision (a) is discharged.

**P05** (d) If a draft is accepted by a bank after an indorsement is made, the liability of the indorser under subdivision (a) is discharged.

**P06** (e) If an indorser of a check is liable under subdivision (a) and the check is not presented for payment, or given to a depositary bank for collection, within 30 days after the day the indorsement was made, the
liability of the indorser under subdivision (a) is discharged.
-/

/-!
## Choices made where the text is open

- For a check that was never presented (daysToPresentment is none), I treat the liability as discharged. This could instead mean "not yet presented, within 30 days"; the header has no field for today's date.
- "Within 30 days after the day the indorsement was made": I count 30 days as in time and 31 as late.
- Notice of dishonor (P04): I read "required" and "not given" as the two header facts; whether notice is required is decided by Section 3503, not here.
- If the claimant is a subsequent indorser, the header treats them as entitled; whether they paid "under this section" is folded into that one fact.
- P05/P06: a check that is "accepted" by a bank — whether a check counts as a "draft" for P05 is not stated in this section.
-/

/-!
## Points a checker marked as unclear or missing

- the 30-day count starts 'after the day the indorsement was made'. The code treats day 30 as timely and day 31 as late, which is a fair reading.
- daysToPresentment = none (never presented) is treated as late, so the indorser of a check is discharged. The model has no 'current date' fact, so a check indorsed fewer than 30 days ago and not yet presented cannot be expressed. Under P06 that indorser would not yet be discharged.
-/

namespace CaliforniaLaw.COM.S3415

/-- Facts about one dishonored instrument and one indorser. Money in cents; time in days. -/
structure Case where
  /-- The instrument was dishonored (P01). -/
  dishonored : Bool := false
  /-- The person is an indorser of the instrument (P01). -/
  isIndorser : Bool := true
  /-- The indorser indorsed an incomplete instrument (P01 (2)). -/
  indorsedIncomplete : Bool := false
  /-- Amount due according to the terms of the instrument at the time it was indorsed, in cents (P01 (1)). -/
  amountDueAtIndorsementCents : Nat := 0
  /-- If the instrument was incomplete when indorsed: amount due according to its terms when completed, limited to the extent stated in Sections 3115 and 3407, in cents (P01 (2)). -/
  amountDueAsCompletedCents : Nat := 0
  /-- The claimant is a person entitled to enforce the instrument, or a subsequent indorser who paid it under this section (P02). -/
  claimantEntitled : Bool := true
  /-- The indorsement says "without recourse" or otherwise disclaims the indorser's liability (P03). -/
  disclaimed : Bool := false
  /-- Notice of dishonor is required by Section 3503 (P04). -/
  noticeRequired : Bool := false
  /-- Notice of dishonor complying with Section 3503 was given to this indorser (P04). -/
  noticeGiven : Bool := false
  /-- The instrument is a draft accepted by a bank after the indorsement was made (P05). -/
  draftAcceptedByBankAfterIndorsement : Bool := false
  /-- The instrument is a check (P06). -/
  isCheck : Bool := false
  /-- Days from the day of indorsement until the check was presented for payment or given to a depositary bank for collection; none if that never happened (P06). -/
  daysToPresentment : Option Nat := none
  /-- The indorser's liability is discharged under Section 3419(d) (P01 reference; decided by that section). -/
  dischargedUnder3419d : Bool := false
  deriving DecidableEq, Repr

/-- Amount in cents the indorser is obliged to pay the claimant under subdivision (a): the amount due per terms at indorsement (or as completed, if indorsed incomplete); 0 if not dishonored, not an indorser, claimant not entitled, disclaimed (P03), required notice not given (P04), draft accepted by bank after indorsement (P05), check not presented within 30 days of indorsement (P06), or discharged under 3419(d). Does NOT cover interest or costs. -/
/- (a) "Subject to subdivisions (b), (c), and (d) and to subdivision (d) of Section 3419, if an
   instrument is dishonored, an indorser is obliged to pay the amount due on the instrument (1)
   according to the terms of the instrument at the time it was indorsed, or (2) if the indorser
   indorsed an incomplete instrument, according to its terms when completed ..." "The obligation
   ... is owed to a person entitled to enforce the instrument or to a subsequent indorser who
   paid the instrument".
   (b) "without recourse" -> not liable. (c) required notice not given -> discharged.
   (d) draft accepted by a bank after indorsement -> discharged.
   (e) "If an indorser of a check is liable ... and the check is not presented for payment, or
   given to a depositary bank for collection, within 30 days after the day the indorsement was
   made, the liability ... is discharged." Exactly 30 days is in time; 31 is late; never
   presented is treated as late (see the open points above). -/
def indorserLiabilityCents (c : Case) : Nat :=
  let checkLate : Bool :=
    c.isCheck && (match c.daysToPresentment with
                  | some d => decide (d > 30)
                  | none => true)
  let discharged : Bool :=
    !c.dishonored || !c.isIndorser || !c.claimantEntitled || c.disclaimed ||
      (c.noticeRequired && !c.noticeGiven) || c.draftAcceptedByBankAfterIndorsement ||
      checkLate || c.dischargedUnder3419d
  if discharged then 0
  else if c.indorsedIncomplete then c.amountDueAsCompletedCents
  else c.amountDueAtIndorsementCents

#guard indorserLiabilityCents ({ dishonored := true, amountDueAtIndorsementCents := 5000 } : Case) == 5000
#guard indorserLiabilityCents ({ amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, isIndorser := false, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, indorsedIncomplete := true, amountDueAtIndorsementCents := 5000, amountDueAsCompletedCents := 7000 } : Case) == 7000
#guard indorserLiabilityCents ({ dishonored := true, amountDueAtIndorsementCents := 5000, amountDueAsCompletedCents := 7000 } : Case) == 5000
#guard indorserLiabilityCents ({ dishonored := true, claimantEntitled := false, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, disclaimed := true, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, noticeRequired := true, noticeGiven := false, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, noticeRequired := true, noticeGiven := true, amountDueAtIndorsementCents := 5000 } : Case) == 5000
#guard indorserLiabilityCents ({ dishonored := true, noticeRequired := false, noticeGiven := false, amountDueAtIndorsementCents := 5000 } : Case) == 5000
#guard indorserLiabilityCents ({ dishonored := true, draftAcceptedByBankAfterIndorsement := true, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, isCheck := true, daysToPresentment := some 30, amountDueAtIndorsementCents := 5000 } : Case) == 5000
#guard indorserLiabilityCents ({ dishonored := true, isCheck := true, daysToPresentment := some 31, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, isCheck := true, daysToPresentment := some 29, amountDueAtIndorsementCents := 5000 } : Case) == 5000
#guard indorserLiabilityCents ({ dishonored := true, isCheck := true, daysToPresentment := none, amountDueAtIndorsementCents := 5000 } : Case) == 0
#guard indorserLiabilityCents ({ dishonored := true, isCheck := false, daysToPresentment := some 90, amountDueAtIndorsementCents := 5000 } : Case) == 5000
#guard indorserLiabilityCents ({ dishonored := true, dischargedUnder3419d := true, amountDueAtIndorsementCents := 5000 } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic dishonor, liable for amount at indorsement (P01 P02): dishonored; indorser pays per terms at indorsement
#guard (indorserLiabilityCents {dishonored := true, amountDueAtIndorsementCents := 50000} == 50000)

-- not dishonored (P01): obligation arises only if dishonored
#guard (indorserLiabilityCents {dishonored := false, amountDueAtIndorsementCents := 50000} == 0)

-- not an indorser (P01): applies to indorsers
#guard (indorserLiabilityCents {dishonored := true, isIndorser := false, amountDueAtIndorsementCents := 50000} == 0)

-- incomplete instrument uses completed terms (P01): terms when completed
#guard (indorserLiabilityCents {dishonored := true, indorsedIncomplete := true, amountDueAtIndorsementCents := 10000, amountDueAsCompletedCents := 70000} == 70000)

-- complete instrument ignores completed amount (P01): terms at time indorsed
#guard (indorserLiabilityCents {dishonored := true, amountDueAtIndorsementCents := 10000, amountDueAsCompletedCents := 70000} == 10000)

-- claimant not entitled (P02): obligation owed only to entitled person or paying subsequent indorser
#guard (indorserLiabilityCents {dishonored := true, claimantEntitled := false, amountDueAtIndorsementCents := 50000} == 0)

-- without recourse (P03): disclaimer of liability
#guard (indorserLiabilityCents {dishonored := true, disclaimed := true, amountDueAtIndorsementCents := 50000} == 0)

-- notice required, not given (P04): liability discharged
#guard (indorserLiabilityCents {dishonored := true, noticeRequired := true, noticeGiven := false, amountDueAtIndorsementCents := 50000} == 0)

-- notice required and given (P04): compliant notice given
#guard (indorserLiabilityCents {dishonored := true, noticeRequired := true, noticeGiven := true, amountDueAtIndorsementCents := 50000} == 50000)

-- notice not required, not given (P04): discharge only when notice required
#guard (indorserLiabilityCents {dishonored := true, noticeRequired := false, noticeGiven := false, amountDueAtIndorsementCents := 50000} == 50000)

-- draft accepted by bank after indorsement (P05): liability discharged
#guard (indorserLiabilityCents {dishonored := true, draftAcceptedByBankAfterIndorsement := true, amountDueAtIndorsementCents := 50000} == 0)

-- check presented day 29 (P06): within 30 days
#guard (indorserLiabilityCents {dishonored := true, isCheck := true, daysToPresentment := some 29, amountDueAtIndorsementCents := 50000} == 50000)

-- check presented day 30 (P06): exactly 30 days is within 30 days
#guard (indorserLiabilityCents {dishonored := true, isCheck := true, daysToPresentment := some 30, amountDueAtIndorsementCents := 50000} == 50000)

-- check presented day 31 (P06): after 30 days, discharged
#guard (indorserLiabilityCents {dishonored := true, isCheck := true, daysToPresentment := some 31, amountDueAtIndorsementCents := 50000} == 0)

-- check never presented (P06): not presented within 30 days
#guard (indorserLiabilityCents {dishonored := true, isCheck := true, daysToPresentment := none, amountDueAtIndorsementCents := 50000} == 0)

-- non-check never presented, 31 days (P06): 30-day rule applies only to checks
#guard (indorserLiabilityCents {dishonored := true, isCheck := false, daysToPresentment := some 31, amountDueAtIndorsementCents := 50000} == 50000)

-- discharged under 3419(d) (P01): subject to 3419(d)
#guard (indorserLiabilityCents {dishonored := true, dischargedUnder3419d := true, amountDueAtIndorsementCents := 50000} == 0)

-- incomplete check presented day 30, notice given (P01 P04 P06): no discharge applies; completed terms
#guard (indorserLiabilityCents {dishonored := true, indorsedIncomplete := true, amountDueAsCompletedCents := 25050, isCheck := true, daysToPresentment := some 30, noticeRequired := true, noticeGiven := true} == 25050)

-- check day 31 and disclaimed (P03 P06): two independent bars
#guard (indorserLiabilityCents {dishonored := true, isCheck := true, daysToPresentment := some 31, disclaimed := true, amountDueAtIndorsementCents := 50000} == 0)

end CaliforniaLaw.COM.S3415
