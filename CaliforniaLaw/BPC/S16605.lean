/-!
# Business and Professions Code § 16605

Status: **passed**

## The law

Stats. 1965, Ch. 1723. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** Every person engaged in the business of distribution of books, magazines or publications of any kind to retail dealers shall remove from the possession of a retail dealer, within 10 days after notification by the dealer, any material which he delivered to the dealer which the dealer did not specifically request, if such dealer notifies such person that he does not want the material within 48 hours of receipt of the material.

**P02** Any person who refuses to transact business with a dealer because of any action taken by the dealer under this section is guilty of a misdemeanor.

**P03** As used in this section “person” includes a corporation, partnership or other association.
-/

/-!
## Choices made where the text is open

- Does "within 48 hours of receipt" modify the dealer's notice (read so) or the removal? Plainest reading used: the notice, inclusive at exactly 48 hours.
- Is day 10 after notification still on time? Read as yes (within 10 days, inclusive).
- Does a dealer's "action taken under this section" cover only a valid, timely notice, or any attempt? The header gives a single fact, so the rule follows that fact.
- Does the duty to remove also depend on who bears the removal cost, or on the dealer's refusal to return the material? Text is silent; not modelled.
- Whether "within 10 days after notification" includes removal on day 10 itself is resolved only by the header's convention (removal after day 10 is late); the section's day-counting is not otherwise stated.
- Whether the dealer's action must itself have been a valid action under the section (e.g., timely notice) for P02 to apply is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 48 hours' read as inclusive at exactly 2880 minutes, and 'within 10 days' as allowing removal on day 10. Both are fair readings.
- guiltyOfMisdemeanor is a single input boolean that already combines the refusal, the causation ('because of') and the requirement that the action was taken 'under this section'. The model cannot check whether the dealer's action was actually under the section, for example a notice given after 48 hours.
-/

namespace CaliforniaLaw.BPC.S16605

/-- Facts about unrequested publications delivered to a retail dealer (P01-P03). -/
structure Case where
  /-- The person who delivered the material is engaged in the business of distributing books, magazines or publications of any kind to retail dealers; a corporation, partnership or other association counts as a person (P01, P03). -/
  isDistributor : Bool := false
  /-- The material in question was delivered to the dealer by this same distributor (P01). -/
  distributorDeliveredMaterial : Bool := true
  /-- The dealer specifically requested the material (P01). -/
  dealerRequestedMaterial : Bool := false
  /-- The dealer notified this distributor (the one who delivered) that the dealer does not want the material (P01). -/
  dealerNotified : Bool := false
  /-- Minutes from the dealer's receipt of the material to the dealer's notice. 48 hours = 2880 minutes; the notice is timely only if at most 2880 (P01). -/
  minutesReceiptToNotice : Nat := 0
  /-- Days elapsed since the dealer's notification, as of the time of the question (P01). -/
  daysSinceNotice : Nat := 0
  /-- Number of days after the notification on which the distributor actually removed the material from the dealer's possession; none if not removed (P01). -/
  removedOnDay : Option Nat := none
  /-- Some person (any person, including a corporation, partnership or other association; not necessarily a distributor) refuses to transact business with the dealer because of an action the dealer took under this section (P02, P03). -/
  refusedBecauseOfDealerAction : Bool := false
  deriving DecidableEq, Repr

/-- True if the distributor is obliged to remove the unrequested material from the dealer's possession within 10 days after notification (P01): a distributor who delivered it, unrequested, with notice given within 48 hours of receipt. Does NOT cover penalties. -/
-- "Every person engaged in the business of distribution of books, magazines or publications
-- of any kind to retail dealers shall remove ... any material which he delivered to the
-- dealer which the dealer did not specifically request, if such dealer notifies such person
-- that he does not want the material within 48 hours of receipt of the material."
-- The 48 hours is read as attaching to the notice (not the removal); inclusive at 2880.
def mustRemove (c : Case) : Bool :=
  c.isDistributor && c.distributorDeliveredMaterial && !c.dealerRequestedMaterial
    && c.dealerNotified && decide (c.minutesReceiptToNotice ≤ 2880)

/-- True if the refusing person is guilty of a misdemeanor under P02 (refusing to deal with the dealer because of the dealer's action under this section). Applies to any person, distributor or not. Does NOT cover failure to remove material. -/
-- "Any person who refuses to transact business with a dealer because of any action taken by
-- the dealer under this section is guilty of a misdemeanor."
def guiltyOfMisdemeanor (c : Case) : Bool :=
  c.refusedBecauseOfDealerAction

/-- True if the distributor is obliged to remove and has missed the 10-day deadline: removal happened on a day after day 10, or has not happened and more than 10 days have passed since notification (P01). False if removed within 10 days or not yet overdue. -/
-- "within 10 days after notification": day 10 itself is on time; day 11 is late.
def removalOverdue (c : Case) : Bool :=
  mustRemove c &&
    (match c.removedOnDay with
     | some d => decide (d > 10)
     | none => decide (c.daysSinceNotice > 10))

#guard mustRemove { isDistributor := true, dealerNotified := true } == true
#guard mustRemove { isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 2880 } == true
#guard mustRemove { isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 2881 } == false
#guard mustRemove { isDistributor := true, dealerNotified := true, dealerRequestedMaterial := true } == false
#guard mustRemove { isDistributor := false, dealerNotified := true } == false
#guard guiltyOfMisdemeanor { refusedBecauseOfDealerAction := true } == true
#guard guiltyOfMisdemeanor {} == false
#guard removalOverdue { isDistributor := true, dealerNotified := true, daysSinceNotice := 10 } == false
#guard removalOverdue { isDistributor := true, dealerNotified := true, daysSinceNotice := 11 } == true
#guard removalOverdue { isDistributor := true, dealerNotified := true, removedOnDay := some 10, daysSinceNotice := 20 } == false
#guard removalOverdue { isDistributor := true, dealerNotified := true, removedOnDay := some 11, daysSinceNotice := 20 } == true
#guard removalOverdue { isDistributor := false, dealerNotified := true, daysSinceNotice := 30 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice at exactly 48 hours (P01): notice within 48 hours of receipt; unrequested, delivered by this distributor
#guard (mustRemove {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 2880} == true)

-- notice at 47h59m (P01): within 48 hours
#guard (mustRemove {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 2879} == true)

-- notice at 48h01m (P01): notice later than 48 hours after receipt
#guard (mustRemove {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 2881} == false)

-- dealer requested material (P01): only material the dealer did not specifically request
#guard (mustRemove {isDistributor := true, dealerNotified := true, dealerRequestedMaterial := true, minutesReceiptToNotice := 60} == false)

-- no notice (P01): duty arises only if the dealer notifies
#guard (mustRemove {isDistributor := true, dealerNotified := false, minutesReceiptToNotice := 60} == false)

-- not a distributor (P01): duty applies to persons in the distribution business
#guard (mustRemove {isDistributor := false, dealerNotified := true, minutesReceiptToNotice := 60} == false)

-- material delivered by someone else (P01): only material which he delivered
#guard (mustRemove {isDistributor := true, distributorDeliveredMaterial := false, dealerNotified := true, minutesReceiptToNotice := 60} == false)

-- refusal to deal because of dealer's action (P02): refusing to transact business because of action under this section is a misdemeanor
#guard (guiltyOfMisdemeanor {refusedBecauseOfDealerAction := true} == true)

-- refusal by non-distributor (P02 P03): any person
#guard (guiltyOfMisdemeanor {isDistributor := false, refusedBecauseOfDealerAction := true} == true)

-- no refusal (P02): no refusal to transact business
#guard (guiltyOfMisdemeanor {isDistributor := true, dealerNotified := true} == false)

-- removed on day 10 (P01): removed within 10 days
#guard (removalOverdue {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 100, removedOnDay := some 10, daysSinceNotice := 20} == false)

-- removed on day 11 (P01): removal after the 10-day deadline
#guard (removalOverdue {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 100, removedOnDay := some 11, daysSinceNotice := 20} == true)

-- removed on day 9 (P01): within 10 days
#guard (removalOverdue {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 100, removedOnDay := some 9, daysSinceNotice := 20} == false)

-- not removed, 10 days passed (P01): 10 days not yet exceeded
#guard (removalOverdue {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 100, daysSinceNotice := 10} == false)

-- not removed, 11 days passed (P01): more than 10 days without removal
#guard (removalOverdue {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 100, daysSinceNotice := 11} == true)

-- late notice, never removed (P01): no duty to remove, so nothing overdue
#guard (removalOverdue {isDistributor := true, dealerNotified := true, minutesReceiptToNotice := 2881, daysSinceNotice := 30} == false)

-- requested material, never removed (P01): no duty for requested material
#guard (removalOverdue {isDistributor := true, dealerNotified := true, dealerRequestedMaterial := true, minutesReceiptToNotice := 10, daysSinceNotice := 30} == false)

end CaliforniaLaw.BPC.S16605
