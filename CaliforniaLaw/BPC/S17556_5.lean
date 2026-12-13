/-!
# Business and Professions Code § 17556.5

Status: **passed**

## The law

Stats. 1995, Ch. 772, Sec. 2 (SB 142, 1995-96 session). In force from 1996-01-01.

**P01** Except as otherwise provided, a person who violates a provision of this article is guilty of a misdemeanor, which offense is punishable by a fine not exceeding one thousand dollars ($1,000), or by imprisonment in a county jail for not more than one year, or by both that fine and imprisonment.

**P02** In addition, upon a conviction of a violation of this article, the court may issue an injunction and prohibit the convicted person from acting as an educational travel organization in this state, in which case the court shall inform the Attorney General of that
action.
-/

/-!
## Choices made where the text is open

- P01: "Except as otherwise provided" is read as removing the whole misdemeanor penalty (fine and jail) when another provision gives a different penalty.
- P02: Does "otherwise provided" also remove the injunction power? Modelled as no, since it appears only in the first sentence.
- P01: "One year" in jail is taken as 365 days, even in a leap year.
- P02: The court's duty to inform the Attorney General is not modelled.
- Whether an injunction is available after conviction when another provision "otherwise provides" the penalty: P02 says "in addition" to P01 but only requires a conviction.
- A conviction recorded with violated = false (inconsistent facts) is left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'not more than one year' is fixed at 365 days; a one-year term that spans February 29 is 366 days, and the facts hold no dates to show this.
-/

namespace CaliforniaLaw.BPC.S17556_5

/-- Facts about a person who violated the educational travel organization article (BPC 17556.5). -/
structure Case where
  /-- True if the person violated a provision of the article (P01). -/
  violated : Bool := false
  /-- True if another provision otherwise provides a different penalty for this violation ("Except as otherwise provided", P01). -/
  otherwiseProvided : Bool := false
  /-- True if the person was convicted of the violation (P02). -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- Maximum fine in cents for the violation under P01 (100000 = $1,000); 0 if no violation or if otherwise provided. Does NOT cover the jail term or injunction. -/
-- "Except as otherwise provided, a person who violates a provision of this article is guilty
--  of a misdemeanor, which offense is punishable by a fine not exceeding one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if c.violated && !c.otherwiseProvided then 100000 else 0

/-- Maximum county jail term in days for the violation under P01 (one year = 365 days); 0 if no violation or if otherwise provided. -/
-- "or by imprisonment in a county jail for not more than one year" (365 days; leap year not handled)
def maxJailDays (c : Case) : Nat :=
  if c.violated && !c.otherwiseProvided then 365 else 0

/-- True if the court may issue an injunction prohibiting the convicted person from acting as an educational travel organization in California (P02): requires a conviction of a violation of the article. -/
-- "upon a conviction of a violation of this article, the court may issue an injunction"
-- "Except as otherwise provided" belongs to the first sentence only, so it does not matter here.
-- (The duty to inform the Attorney General is not modelled.)
def injunctionAvailable (c : Case) : Bool := c.convicted && c.violated

#guard maxFineCents { violated := true } == 100000
#guard maxJailDays { violated := true } == 365
#guard maxFineCents {} == 0
#guard maxJailDays {} == 0
#guard maxFineCents { violated := true, otherwiseProvided := true } == 0
#guard maxJailDays { violated := true, otherwiseProvided := true } == 0
#guard injunctionAvailable { violated := true, convicted := true }
#guard !injunctionAvailable { violated := true }
#guard !injunctionAvailable { convicted := true }
#guard injunctionAvailable { violated := true, convicted := true, otherwiseProvided := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation fine (P01): fine not exceeding $1,000
#guard (maxFineCents { violated := true } == 100000)

-- violation jail (P01): not more than one year
#guard (maxJailDays { violated := true } == 365)

-- no violation fine (P01): no violation
#guard (maxFineCents { violated := false } == 0)

-- no violation jail (P01): no violation
#guard (maxJailDays { violated := false } == 0)

-- otherwise provided fine (P01): except as otherwise provided
#guard (maxFineCents { violated := true, otherwiseProvided := true } == 0)

-- otherwise provided jail (P01): except as otherwise provided
#guard (maxJailDays { violated := true, otherwiseProvided := true } == 0)

-- convicted fine (P01): same maximum
#guard (maxFineCents { violated := true, convicted := true } == 100000)

-- convicted jail (P01): same maximum
#guard (maxJailDays { violated := true, convicted := true } == 365)

-- convicted injunction (P02): upon conviction court may enjoin
#guard (injunctionAvailable { violated := true, convicted := true } == true)

-- violated not convicted (P02): requires conviction
#guard (injunctionAvailable { violated := true, convicted := false } == false)

-- nothing (P02): no conviction
#guard (injunctionAvailable {} == false)

-- otherwise provided not convicted (P02): no conviction
#guard (injunctionAvailable { violated := true, otherwiseProvided := true } == false)

end CaliforniaLaw.BPC.S17556_5
