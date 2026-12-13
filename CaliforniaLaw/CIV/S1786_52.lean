/-!
# Civil Code § 1786.52

Status: **passed**

## The law

Stats. 2001, Ch. 354, Sec. 19 (AB 655, 2001-02 session). In force from 2002-01-01.

**P01** Nothing in this chapter shall in any way affect the right of any consumer to maintain an action against an investigative consumer reporting agency, a user of an investigative consumer report, or an informant for invasion of privacy or defamation.

**P02** An action to enforce any liability created under this title may be brought in any appropriate court of competent jurisdiction within two years from the date of discovery.

**P03** (a) Any investigative consumer
reporting agency or user of information against whom an action brought pursuant to Section 1681n or 1681o of Title 15 of the United States Code is pending shall not be subject to suit for the same act or omission under Section 1786.50.

**P04** (b) The entry of a final judgment against the investigative consumer reporting agency or user of information in an action brought pursuant to the provisions of Section 1681n or 1681o of Title 15 of the United States Code shall be a bar to the maintenance of any action based on the same act or omission which might be brought under this title.
-/

/-!
## Choices made where the text is open

- P02: "Two years" is taken as 730 days, ignoring leap years.
- P02: "Date of discovery" is read as discovery of the violation by the consumer.
- P03/P04: P03 bars only suits under Section 1786.50, while P04 bars any action under the title. Both are modelled as barring the action.
- P01 says "this chapter" while P02-P04 say "this title"; P01 is not modelled.
- Whether two years means 730 or 731 days when a leap day falls in the period; only 730/731 boundaries per the header are tested, and leap-year counting is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (a) bars only a suit 'under Section 1786.50' while a federal action is pending, but P02's limitation covers any action to enforce liability under the title. There is no fact for which provision the action is under, so a pending federal action bars every action in the model, including any title action not under 1786.50.
- 'two years from the date of discovery' is fixed at 730 days; a two-year span that includes February 29 is 731 days, and with no dates in the facts an action on day 731 is wrongly marked as barred.
-/

namespace CaliforniaLaw.CIV.S1786_52

/-- Facts about an action to enforce liability under the investigative consumer reporting title (CIV 1786.52). Dates are counted in days. -/
structure Case where
  /-- Days from the date the consumer discovered the violation to the date the action is brought (P02). -/
  daysSinceDiscovery : Nat := 0
  /-- True if an action under 15 U.S.C. 1681n or 1681o against the same defendant for the same act or omission is pending (P03). -/
  federalActionPending : Bool := false
  /-- True if a final judgment has been entered against the defendant in a 15 U.S.C. 1681n or 1681o action based on the same act or omission (P04). -/
  federalFinalJudgment : Bool := false
  deriving DecidableEq, Repr

/-- True if an action to enforce liability under the title may be brought (P02-P04): within two years (730 days) from discovery, no pending federal action for the same act, and no final federal judgment on it. Does NOT cover privacy or defamation actions (P01), which are unaffected. -/
-- "An action to enforce any liability created under this title may be brought ... within two
--  years from the date of discovery." (730 days; leap years not handled)
-- "(a) ... against whom an action brought pursuant to Section 1681n or 1681o ... is pending shall
--  not be subject to suit for the same act or omission under Section 1786.50."
-- "(b) The entry of a final judgment ... shall be a bar to the maintenance of any action based on
--  the same act or omission which might be brought under this title."
def mayBringAction (c : Case) : Bool :=
  decide (c.daysSinceDiscovery ≤ 730) && !c.federalActionPending && !c.federalFinalJudgment

#guard mayBringAction {}
#guard mayBringAction { daysSinceDiscovery := 729 }
#guard mayBringAction { daysSinceDiscovery := 730 }
#guard !mayBringAction { daysSinceDiscovery := 731 }
#guard !mayBringAction { federalActionPending := true }
#guard !mayBringAction { federalFinalJudgment := true }
#guard !mayBringAction { federalActionPending := true, federalFinalJudgment := true }
#guard !mayBringAction { daysSinceDiscovery := 1000, federalActionPending := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day of discovery (P02): within two years
#guard (mayBringAction { daysSinceDiscovery := 0 } == true)

-- 729 days (P02): within two years
#guard (mayBringAction { daysSinceDiscovery := 729 } == true)

-- 730 days (P02): exactly two years
#guard (mayBringAction { daysSinceDiscovery := 730 } == true)

-- 731 days (P02): past two years
#guard (mayBringAction { daysSinceDiscovery := 731 } == false)

-- federal pending (P03): not subject to suit while federal action pending
#guard (mayBringAction { daysSinceDiscovery := 100, federalActionPending := true } == false)

-- federal judgment (P04): final judgment bars action
#guard (mayBringAction { daysSinceDiscovery := 100, federalFinalJudgment := true } == false)

-- both federal (P03 P04): barred
#guard (mayBringAction { daysSinceDiscovery := 100, federalActionPending := true, federalFinalJudgment := true } == false)

-- 730 days pending (P02 P03): timely but pending bar
#guard (mayBringAction { daysSinceDiscovery := 730, federalActionPending := true } == false)

-- 730 days judgment (P02 P04): timely but judgment bar
#guard (mayBringAction { daysSinceDiscovery := 730, federalFinalJudgment := true } == false)

-- late and pending (P02 P03): both bars
#guard (mayBringAction { daysSinceDiscovery := 731, federalActionPending := true } == false)

-- one year (P02): within two years
#guard (mayBringAction { daysSinceDiscovery := 365 } == true)

-- three years (P02): past two years
#guard (mayBringAction { daysSinceDiscovery := 1095 } == false)

end CaliforniaLaw.CIV.S1786_52
