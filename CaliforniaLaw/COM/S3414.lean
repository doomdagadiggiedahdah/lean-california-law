/-!
# Commercial Code § 3414

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) This section does not apply to cashier’s checks or other drafts drawn on the drawer.

**P02** (b) If an unaccepted draft is dishonored, the drawer is obliged to pay the draft (1) according to its terms at the time it was issued or, if not issued, at the time it first came into possession of a holder, or (2) if the drawer signed an incomplete instrument, according to its terms when completed, to the extent stated in Sections 3115 and 3407.

**P03** The obligation is owed to a person entitled to
enforce the draft or to an indorser who paid the draft under Section 3415.

**P04** (c) If a draft is accepted by a bank, the drawer is discharged, regardless of when or by whom acceptance was obtained.

**P05** (d) If a draft is accepted and the acceptor is not a bank, the obligation of the drawer to pay the draft if the draft is dishonored by the acceptor is the same as the obligation of an indorser under subdivisions (a) and (c) of Section 3415.

**P06** (e) If a draft states that it is drawn “without recourse” or otherwise disclaims liability of the drawer to pay the draft, the drawer is not liable under subdivision (b) to pay the draft if the draft is not a check.

**P07** A disclaimer of the liability stated in subdivision (b) is not effective if the draft is a check.

**P08** (f) If (1) a
check is not presented for payment or given to a depositary bank for collection within 30 days after its date, (2) the drawee suspends payments after expiration of the 30-day period without paying the check, and (3) because of the suspension of payments, the drawer is deprived of funds maintained with the drawee to cover payment of the check, the drawer to the extent deprived of funds may discharge its obligation to pay the check by assigning to the person entitled to enforce the check the rights of the drawer against the drawee with respect to the funds.
-/

/-!
## Choices made where the text is open

- (d): when a draft is accepted by a non-bank, I return likeIndorser if it is dishonored and noObligation if it is not, and I do not let a "without recourse" disclaimer change it. (e) only removes liability "under subdivision (b)", so (d) may still apply; please confirm.
- (b)(2): if the drawer signed an incomplete instrument but the completion is not binding under Sections 3115 and 3407, I use the amount at issue (limb (1)). The text does not say what happens then.
- The header field "dishonored" for an accepted draft is read as dishonored by the acceptor.
- Whether the draft being unissued changes the amount is carried by amountAtIssueCents (amount when it first came into a holder's possession); the "issued" field is not used.
- Whether the claimant can enforce is read as one yes/no (claimantEntitledOrPayingIndorser); when false I return noObligation, even for a draft drawn on the drawer, only after the (a) check. Please confirm that order.
- (f): "within 30 days after its date" is a given fact (presentedWithin30Days); the rule does not count days.
- Incomplete instrument whose completed terms are not binding under 3115/3407: whether the drawer owes the original amount or nothing.
- Whether a "without recourse" disclaimer on a non-check affects the (d) obligation when accepted by a non-bank.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (who the obligation is owed to) sits in subdivision (b); the code also applies it to the (d) non-bank-acceptor case, returning noObligation instead of likeIndorser when the claimant is neither a person entitled to enforce nor a paying indorser. Section 3415 decides who an indorser's obligation is owed to; that is not in the section's text.
- P02(2) 'to the extent stated in Sections 3115 and 3407' is collapsed to one yes/no; when the completed terms are not binding, the code falls back to the amount at issue. That is a fair reading.
- mayDischargeByAssignment is a Bool. P08 allows discharge only 'to the extent deprived of funds' and only by actually assigning the rights. The partial extent and the assignment step are not modeled.
-/

namespace CaliforniaLaw.COM.S3414

/-- The drawer's obligation (P02-P07). -/
inductive DrawerObligation where
  /-- This section does not apply (cashier's check or other draft drawn on the drawer) (P01). -/
  | notCovered
  /-- The drawer owes nothing under this section: draft not dishonored, accepted by a bank (discharged), or a non-check with a disclaimer. -/
  | noObligation
  /-- The drawer must pay this many cents under subdivision (b). -/
  | payCents (cents : Nat)
  /-- Accepted by a non-bank and dishonored by the acceptor: same obligation as an indorser under Section 3415(a) and (c), decided there (P05). -/
  | likeIndorser
  deriving DecidableEq, Repr

/-- A draft and its drawer (COM 3414). Money in cents, time in days. -/
structure Case where
  /-- The draft is a cashier's check or other draft drawn on the drawer (P01). -/
  drawnOnDrawer : Bool := false
  /-- The draft is dishonored (P02, P05). -/
  dishonored : Bool := false
  /-- The draft was accepted (P04, P05). -/
  accepted : Bool := false
  /-- The acceptor is a bank (P04, P05). -/
  acceptorIsBank : Bool := false
  /-- The draft was issued (P02). -/
  issued : Bool := true
  /-- Amount in cents at the time it was issued or, if not issued, when it first came into a holder's possession (P02(1)). -/
  amountAtIssueCents : Nat := 0
  /-- The drawer signed an incomplete instrument (P02(2)). -/
  drawerSignedIncomplete : Bool := false
  /-- Amount in cents when completed (P02(2)). -/
  completedAmountCents : Nat := 0
  /-- The completed terms bind the drawer to the extent stated in Sections 3115 and 3407; decided there, one yes/no (P02(2)). -/
  completionBindingUnder3115And3407 : Bool := false
  /-- The draft is a check (P06, P07). -/
  isCheck : Bool := false
  /-- The draft states "without recourse" or otherwise disclaims the drawer's liability (P06). -/
  disclaimsDrawerLiability : Bool := false
  /-- Check only: the check was presented for payment or given to a depositary bank for collection within 30 days after its date (P08(1)). -/
  presentedWithin30Days : Bool := true
  /-- Check only: the drawee suspended payments after the 30-day period without paying the check (P08(2)). -/
  draweeSuspendedAfter30Days : Bool := false
  /-- Check only: because of the suspension the drawer is deprived of funds held with the drawee to cover the check (P08(3)). -/
  drawerDeprivedOfFunds : Bool := false
  /-- Who is claiming: a person entitled to enforce the draft, or an indorser who paid under Section 3415 (P03). -/
  claimantEntitledOrPayingIndorser : Bool := true
  deriving DecidableEq, Repr

-- (b): "If an unaccepted draft is dishonored, the drawer is obliged to pay the draft (1) according
-- to its terms at the time it was issued or, if not issued, at the time it first came into
-- possession of a holder, or (2) if the drawer signed an incomplete instrument, according to its
-- terms when completed, to the extent stated in Sections 3115 and 3407."
-- Reading chosen: if the drawer signed incomplete and the completion binds under 3115/3407, the
-- completed amount; otherwise the amount at issue (see the open points above).
def amountOwed (c : Case) : Nat :=
  if c.drawerSignedIncomplete && c.completionBindingUnder3115And3407
  then c.completedAmountCents else c.amountAtIssueCents

/-- The drawer's obligation to pay the draft under (a)-(e). Not owed unless claimantEntitledOrPayingIndorser; does NOT cover discharge by assignment under (f). -/
-- (a): "This section does not apply to cashier's checks or other drafts drawn on the drawer."
-- (b) last sentence: "The obligation is owed to a person entitled to enforce the draft or to an
-- indorser who paid the draft under Section 3415."
-- (c): "If a draft is accepted by a bank, the drawer is discharged, regardless of when or by whom
-- acceptance was obtained."
-- (d): "If a draft is accepted and the acceptor is not a bank, the obligation of the drawer to pay
-- the draft if the draft is dishonored by the acceptor is the same as the obligation of an
-- indorser under subdivisions (a) and (c) of Section 3415."
-- (e): "If a draft states that it is drawn 'without recourse' or otherwise disclaims liability of
-- the drawer to pay the draft, the drawer is not liable under subdivision (b) to pay the draft if
-- the draft is not a check. A disclaimer of the liability stated in subdivision (b) is not
-- effective if the draft is a check."
def drawerObligation (c : Case) : DrawerObligation :=
  if c.drawnOnDrawer then DrawerObligation.notCovered
  else if !c.claimantEntitledOrPayingIndorser then DrawerObligation.noObligation
  else if c.accepted then
    (if c.acceptorIsBank then DrawerObligation.noObligation
     else if c.dishonored then DrawerObligation.likeIndorser
     else DrawerObligation.noObligation)
  else if !c.dishonored then DrawerObligation.noObligation
  else if c.disclaimsDrawerLiability && !c.isCheck then DrawerObligation.noObligation
  else DrawerObligation.payCents (amountOwed c)

/-- Whether the drawer of a check may discharge its obligation, to the extent deprived of funds, by assigning its rights against the drawee to the person entitled to enforce it (true = may) under (f). -/
-- (f): "If (1) a check is not presented for payment or given to a depositary bank for collection
-- within 30 days after its date, (2) the drawee suspends payments after expiration of the 30-day
-- period without paying the check, and (3) because of the suspension of payments, the drawer is
-- deprived of funds maintained with the drawee to cover payment of the check, the drawer to the
-- extent deprived of funds may discharge its obligation to pay the check by assigning ..."
-- All three conditions are needed. Not for drafts the section does not cover (a).
def mayDischargeByAssignment (c : Case) : Bool :=
  !c.drawnOnDrawer && c.isCheck && !c.presentedWithin30Days
    && c.draweeSuspendedAfter30Days && c.drawerDeprivedOfFunds

#guard drawerObligation {} == DrawerObligation.noObligation
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000 } == DrawerObligation.payCents 1000
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, drawnOnDrawer := true } == DrawerObligation.notCovered
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, claimantEntitledOrPayingIndorser := false } == DrawerObligation.noObligation
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, drawerSignedIncomplete := true, completedAmountCents := 1500, completionBindingUnder3115And3407 := true } == DrawerObligation.payCents 1500
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, drawerSignedIncomplete := true, completedAmountCents := 1500 } == DrawerObligation.payCents 1000
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, completedAmountCents := 1500, completionBindingUnder3115And3407 := true } == DrawerObligation.payCents 1000
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, disclaimsDrawerLiability := true } == DrawerObligation.noObligation
#guard drawerObligation { dishonored := true, amountAtIssueCents := 1000, disclaimsDrawerLiability := true, isCheck := true } == DrawerObligation.payCents 1000
#guard drawerObligation { dishonored := true, accepted := true, acceptorIsBank := true } == DrawerObligation.noObligation
#guard drawerObligation { dishonored := true, accepted := true } == DrawerObligation.likeIndorser
#guard drawerObligation { accepted := true } == DrawerObligation.noObligation
#guard mayDischargeByAssignment { isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == true
#guard mayDischargeByAssignment { isCheck := true, presentedWithin30Days := true, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == false
#guard mayDischargeByAssignment { isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := false, drawerDeprivedOfFunds := true } == false
#guard mayDischargeByAssignment { isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := true } == false
#guard mayDischargeByAssignment { presentedWithin30Days := false, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cashier's check (P01): section does not apply
#guard (drawerObligation { drawnOnDrawer := true, dishonored := true, amountAtIssueCents := 5000 } == DrawerObligation.notCovered)

-- unaccepted dishonored (P02 P03): pay per terms at issue
#guard (drawerObligation { dishonored := true, amountAtIssueCents := 5000 } == DrawerObligation.payCents 5000)

-- not dishonored (P02): obligation arises on dishonor
#guard (drawerObligation { dishonored := false, amountAtIssueCents := 5000 } == DrawerObligation.noObligation)

-- accepted by bank (P04): drawer discharged
#guard (drawerObligation { accepted := true, acceptorIsBank := true, dishonored := true, amountAtIssueCents := 5000 } == DrawerObligation.noObligation)

-- accepted by non-bank dishonored (P05): same as indorser
#guard (drawerObligation { accepted := true, acceptorIsBank := false, dishonored := true, amountAtIssueCents := 5000 } == DrawerObligation.likeIndorser)

-- non-check without recourse (P06): disclaimer effective for non-check
#guard (drawerObligation { dishonored := true, isCheck := false, disclaimsDrawerLiability := true, amountAtIssueCents := 5000 } == DrawerObligation.noObligation)

-- check with disclaimer (P06 P07): disclaimer ineffective for check
#guard (drawerObligation { dishonored := true, isCheck := true, disclaimsDrawerLiability := true, amountAtIssueCents := 5000 } == DrawerObligation.payCents 5000)

-- incomplete instrument completed (P02): terms when completed
#guard (drawerObligation { dishonored := true, drawerSignedIncomplete := true, completionBindingUnder3115And3407 := true, amountAtIssueCents := 5000, completedAmountCents := 7000 } == DrawerObligation.payCents 7000)

-- claimant not entitled (P03): obligation owed only to entitled person or paying indorser
#guard (drawerObligation { dishonored := true, amountAtIssueCents := 5000, claimantEntitledOrPayingIndorser := false } == DrawerObligation.noObligation)

-- never-issued draft (P02): terms when first came to holder
#guard (drawerObligation { dishonored := true, issued := false, amountAtIssueCents := 4000 } == DrawerObligation.payCents 4000)

-- assignment all conditions (P08): all three conditions
#guard (mayDischargeByAssignment { isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == true)

-- assignment presented in time (P08): condition (1) fails
#guard (mayDischargeByAssignment { isCheck := true, presentedWithin30Days := true, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == false)

-- assignment no suspension (P08): condition (2) fails
#guard (mayDischargeByAssignment { isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := false, drawerDeprivedOfFunds := true } == false)

-- assignment not deprived (P08): condition (3) fails
#guard (mayDischargeByAssignment { isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := false } == false)

-- assignment not a check (P08): (f) is for checks
#guard (mayDischargeByAssignment { isCheck := false, presentedWithin30Days := false, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == false)

-- assignment cashier's check (P01 P08): The draft is drawn on the drawer, so no part of the section applies, including subdivision (f). The drawer therefore cannot use (f)'s discharge by assignment, even though the three (f) conditions are met.
#guard (mayDischargeByAssignment { drawnOnDrawer := true, isCheck := true, presentedWithin30Days := false, draweeSuspendedAfter30Days := true, drawerDeprivedOfFunds := true } == false)

end CaliforniaLaw.COM.S3414
