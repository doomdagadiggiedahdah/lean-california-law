/-!
# Civil Code § 3291

Status: **passed**

## The law

Stats. 1982, Ch. 150, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** In any action brought to recover damages for personal injury sustained by any person resulting from or occasioned by the tort of any other person, corporation, association, or partnership, whether by negligence or by willful intent of the other person, corporation, association, or partnership, and whether the injury was fatal or otherwise, it is lawful for the plaintiff in the complaint to claim interest on the damages alleged as provided in this section.

**P02** If the plaintiff makes an offer pursuant to Section 998 of the Code of Civil Procedure which the defendant does not accept prior to trial or within 30 days,
whichever occurs first, and the plaintiff obtains a more favorable judgment, the judgment shall bear interest at the legal rate of 10 percent per annum calculated from the date of the plaintiff’s first offer pursuant to Section 998 of the Code of Civil Procedure which is exceeded by the judgment, and interest shall accrue until the satisfaction of judgment.

**P03** This section shall not apply to a public entity, or to a public employee for an act or omission within the scope of employment, and neither the public entity nor the public employee shall be liable, directly or indirectly, to any person for any interest imposed by this section.
-/

/-!
## Choices made where the text is open

- "more favorable judgment" is read as the judgment being strictly greater than the offer (equal does not count).
- Interest days are counted as satisfactionDay minus start day (the start day itself is not counted); simple interest on a 365-day year, as the header formula says.
- The 30-day acceptance window is supplied by the header as acceptedInTime; the rule does not itself check dates.
- A defendant that is a public entity or a public employee in scope is excluded; the header has no fact for other kinds of public bodies or for acts outside scope, so those are treated as ordinary defendants.
- Interest on the "judgment" is taken on the judgment amount alone, not on costs or fees, as the header formula says.
- An earlier offer that was accepted together with a later unaccepted offer exceeded by the judgment: whether "first offer" means the first of all offers or the first qualifying one.
- Satisfaction day earlier than the start day.
- Whether costs or other amounts count toward whether the judgment is "more favorable" than the offer.
-/

/-!
## Points a checker marked as unclear or missing

- 'whichever occurs first' (trial vs 30 days) is collapsed into the input acceptedInTime; acceptance after the earlier point is treated as non-acceptance, which matches the text.
- 'more favorable judgment' is compared on the raw judgment amount in cents; the text gives no other measure.
-/

namespace CaliforniaLaw.CIV.S3291

/-- A plaintiff's offer under Code of Civil Procedure section 998 (P02). -/
structure Offer where
  /-- Day the offer was made, as a day number counted from any common day 0 (P02). -/
  dayMade : Nat := 0
  /-- Amount offered, in cents (P02). -/
  amountCents : Nat := 0
  /-- True if the defendant accepted it prior to trial or within 30 days, whichever occurred first (P02). -/
  acceptedInTime : Bool := false
  deriving DecidableEq, Repr

/-- The personal injury action. -/
structure Case where
  /-- True if the action seeks damages for personal injury (fatal or not) caused by another's tort, negligent or willful (P01). -/
  isPersonalInjuryTortAction : Bool := true
  /-- True if the defendant is a public entity (P03). -/
  defendantIsPublicEntity : Bool := false
  /-- True if the defendant is a public employee sued for an act or omission within the scope of employment (P03). -/
  defendantIsPublicEmployeeInScope : Bool := false
  /-- The plaintiff's section 998 offers, in any order (P02). -/
  offers : List Offer := []
  /-- Amount of the judgment, in cents (P02). -/
  judgmentCents : Nat := 0
  /-- Day number (same scale as offers) on which the judgment is satisfied (P02: interest accrues until then). -/
  satisfactionDay : Nat := 0
  deriving DecidableEq, Repr

/-- Day number on which interest at 10 percent per annum starts: the day of the plaintiff's first (earliest) unaccepted offer that the judgment exceeds (P02); none if no interest applies (not a personal injury tort action, public defendant, no such offer). -/
/- "In any action brought to recover damages for personal injury ... resulting from or occasioned by the
tort of any other person ... it is lawful for the plaintiff in the complaint to claim interest ... If
the plaintiff makes an offer pursuant to Section 998 ... which the defendant does not accept prior to
trial or within 30 days, whichever occurs first, and the plaintiff obtains a more favorable judgment,
the judgment shall bear interest at the legal rate of 10 percent per annum calculated from the date of
the plaintiff's first offer pursuant to Section 998 ... which is exceeded by the judgment ..."
"This section shall not apply to a public entity, or to a public employee for an act or omission
within the scope of employment ..."
Reading: "exceeded by the judgment" means judgment strictly greater than the offer amount. -/
def interestStartDay (c : Case) : Option Nat :=
  if !c.isPersonalInjuryTortAction || c.defendantIsPublicEntity || c.defendantIsPublicEmployeeInScope then none
  else
    match c.offers.filter (fun o => !o.acceptedInTime && decide (o.amountCents < c.judgmentCents)) with
    | [] => none
    | o :: rest => some (rest.foldl (fun m x => min m x.dayMade) o.dayMade)

/-- Interest in cents owed on the judgment from the start day through satisfactionDay: simple interest, judgmentCents * 10 * days / (100 * 365), rounded down; 0 if no interest applies. -/
/- "... the judgment shall bear interest at the legal rate of 10 percent per annum ... and interest
shall accrue until the satisfaction of judgment."
Reading: days = satisfactionDay - start day (0 if satisfied before the start); simple interest. -/
def interestCents (c : Case) : Nat :=
  match interestStartDay c with
  | none => 0
  | some s => c.judgmentCents * 10 * (c.satisfactionDay - s) / (100 * 365)

#guard interestStartDay {} == none
#guard interestStartDay { offers := [{ dayMade := 5, amountCents := 100 }], judgmentCents := 200 } == some 5
#guard interestStartDay { offers := [{ dayMade := 5, amountCents := 200 }], judgmentCents := 200 } == none
#guard interestStartDay { offers := [{ dayMade := 5, amountCents := 199 }], judgmentCents := 200 } == some 5
#guard interestStartDay { offers := [{ dayMade := 5, amountCents := 100, acceptedInTime := true }], judgmentCents := 200 } == none
#guard interestStartDay { offers := [{ dayMade := 10, amountCents := 50 }, { dayMade := 3, amountCents := 300 }], judgmentCents := 200 } == some 10
#guard interestStartDay { offers := [{ dayMade := 10, amountCents := 50 }, { dayMade := 3, amountCents := 60 }], judgmentCents := 200 } == some 3
#guard interestStartDay { defendantIsPublicEntity := true, offers := [{ dayMade := 5, amountCents := 100 }], judgmentCents := 200 } == none
#guard interestStartDay { defendantIsPublicEmployeeInScope := true, offers := [{ dayMade := 5, amountCents := 100 }], judgmentCents := 200 } == none
#guard interestStartDay { isPersonalInjuryTortAction := false, offers := [{ dayMade := 5, amountCents := 100 }], judgmentCents := 200 } == none
#guard interestCents { offers := [{ dayMade := 0, amountCents := 100 }], judgmentCents := 36500, satisfactionDay := 365 } == 3650
#guard interestCents { offers := [{ dayMade := 10, amountCents := 100 }], judgmentCents := 36500, satisfactionDay := 5 } == 0
#guard interestCents { offers := [{ dayMade := 0, amountCents := 10 }], judgmentCents := 100, satisfactionDay := 1 } == 0
#guard interestCents { judgmentCents := 36500, satisfactionDay := 365 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one unaccepted offer exceeded (P01 P02): interest from date of offer exceeded by judgment
#guard (interestStartDay {offers := [{dayMade := 10, amountCents := 100000}], judgmentCents := 200000} == some 10)

-- offer accepted (P02): offer must not be accepted
#guard (interestStartDay {offers := [{dayMade := 10, amountCents := 100000, acceptedInTime := true}], judgmentCents := 200000} == none)

-- judgment equals offer (P02): must be more favorable / exceed
#guard (interestStartDay {offers := [{dayMade := 10, amountCents := 200000}], judgmentCents := 200000} == none)

-- judgment one cent above offer (P02): judgment exceeds offer
#guard (interestStartDay {offers := [{dayMade := 10, amountCents := 200000}], judgmentCents := 200001} == some 10)

-- judgment below offer (P02): not more favorable
#guard (interestStartDay {offers := [{dayMade := 10, amountCents := 200000}], judgmentCents := 199999} == none)

-- public entity defendant (P03): section does not apply to public entity
#guard (interestStartDay {defendantIsPublicEntity := true, offers := [{dayMade := 10, amountCents := 100000}], judgmentCents := 200000} == none)

-- public employee in scope (P03): section does not apply
#guard (interestStartDay {defendantIsPublicEmployeeInScope := true, offers := [{dayMade := 10, amountCents := 100000}], judgmentCents := 200000} == none)

-- not personal injury tort (P01): section covers personal injury tort actions
#guard (interestStartDay {isPersonalInjuryTortAction := false, offers := [{dayMade := 10, amountCents := 100000}], judgmentCents := 200000} == none)

-- no offers (P02): no 998 offer
#guard (interestStartDay {judgmentCents := 200000} == none)

-- earlier offer not exceeded, later one exceeded (P02): first offer that is exceeded by the judgment
#guard (interestStartDay {offers := [{dayMade := 5, amountCents := 300000}, {dayMade := 20, amountCents := 100000}], judgmentCents := 200000} == some 20)

-- offers listed out of order (P02): earliest exceeded offer
#guard (interestStartDay {offers := [{dayMade := 30, amountCents := 100000}, {dayMade := 10, amountCents := 150000}], judgmentCents := 200000} == some 10)

-- one year on $3,650 (P02): 365000*10*365/36500 = 36500
#guard (interestCents {offers := [{dayMade := 0, amountCents := 100000}], judgmentCents := 365000, satisfactionDay := 365} == 36500)

-- one year on $1,000 from day 10 (P02): 100000*10*365/36500 = 10000
#guard (interestCents {offers := [{dayMade := 10, amountCents := 50000}], judgmentCents := 100000, satisfactionDay := 375} == 10000)

-- one day rounds down (P02): 1000000/36500 = 27.39, floor 27
#guard (interestCents {offers := [{dayMade := 10, amountCents := 50000}], judgmentCents := 100000, satisfactionDay := 11} == 27)

-- zero days (P02): no time elapsed
#guard (interestCents {offers := [{dayMade := 10, amountCents := 50000}], judgmentCents := 100000, satisfactionDay := 10} == 0)

-- interest from later exceeded offer (P02): 365 days from day 20: 200000*10*365/36500 = 20000
#guard (interestCents {offers := [{dayMade := 5, amountCents := 300000}, {dayMade := 20, amountCents := 100000}], judgmentCents := 200000, satisfactionDay := 385} == 20000)

-- two years (P02): 150000*10*730/36500 = 30000
#guard (interestCents {offers := [{dayMade := 0, amountCents := 1000}], judgmentCents := 150000, satisfactionDay := 730} == 30000)

-- public entity no interest (P03): not liable for interest under this section
#guard (interestCents {defendantIsPublicEntity := true, offers := [{dayMade := 0, amountCents := 1000}], judgmentCents := 150000, satisfactionDay := 730} == 0)

-- public employee no interest (P03): not liable for interest under this section
#guard (interestCents {defendantIsPublicEmployeeInScope := true, offers := [{dayMade := 0, amountCents := 1000}], judgmentCents := 150000, satisfactionDay := 730} == 0)

-- judgment equal to offer no interest (P02): not exceeded
#guard (interestCents {offers := [{dayMade := 0, amountCents := 150000}], judgmentCents := 150000, satisfactionDay := 730} == 0)

-- accepted offer no interest (P02): offer accepted
#guard (interestCents {offers := [{dayMade := 0, amountCents := 1000, acceptedInTime := true}], judgmentCents := 150000, satisfactionDay := 730} == 0)

end CaliforniaLaw.CIV.S3291
