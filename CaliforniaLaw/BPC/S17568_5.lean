/-!
# Business and Professions Code § 17568.5

Status: **passed**

## The law

Stats. 2004, Ch. 492, Sec. 1 (SB 1363, 2003-04 session). In force from 2005-01-01.

**P01** Upon the proclamation of a state of emergency resulting from an earthquake, flood, fire, riot, storm, or other natural disaster declared by the President of the United States or the Governor, or upon the declaration of a local emergency resulting from an earthquake, flood, fire, riot, storm, or other natural disaster by the executive officer of any county, city, or city and county, and for a period of 30 days following that proclamation or declaration, an owner or operator of a hotel or motel may not increase the hotel or motel’s regular rates, as advertised
immediately prior to the proclamation or declaration of emergency, by more than 10 percent.

**P02** This prohibition does not apply if the owner or operator can prove that the increase in price is directly attributable to additional costs imposed on it for goods or labor used in its business, to seasonal adjustments in rates that are regularly scheduled, or to previously contracted rates.
-/

/-!
## Choices made where the text is open

- "For a period of 30 days following" the proclamation is read as including the proclamation day (day 0) and days 1 to 30; day 31 is outside.
- "By more than 10 percent" is read as: new rate x 100 > advertised rate x 110. A rate exactly 10 percent above is allowed.
- P02 is read as: any one proven exception (costs, seasonal adjustment, or previous contract) lifts the whole prohibition, even if the increase is bigger than the proven cost.
- "Directly attributable to additional costs" and "regularly scheduled" are taken as the proven yes/no facts in the header.
- If the advertised rate is 0, any positive new rate counts as more than 10 percent above it.
- A rate charged exactly 30 days after the proclamation (daysSinceProclamation = 30): whether "a period of 30 days following" includes that day depends on how the days are counted.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - 'for a period of 30 days following' is modeled as days 0 through 30 inclusive. Whether day 30 itself is covered is a fair reading either way.
- P02 - an increase only partly attributable to an excepted cause is not expressible. The code treats each exception as all-or-nothing.
- P01 - riot is listed with natural disasters. The single naturalDisaster flag covers it, but the name might mislead input preparation.
-/

namespace CaliforniaLaw.BPC.S17568_5

/-- Who proclaimed or declared the emergency (P01). -/
inductive Declarer where
  /-- Proclaimed by the President of the United States or the Governor (state of emergency). -/
  | presidentOrGovernor
  /-- Declared by the executive officer of a county, city, or city and county (local emergency). -/
  | localExecutive
  /-- Not proclaimed or declared by any of the above. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a hotel or motel rate increase around an emergency (BPC 17568.5). Money in cents; time in days. -/
structure Case where
  /-- P01: who proclaimed or declared the emergency. -/
  declarer : Declarer := Declarer.none
  /-- P01: the emergency resulted from an earthquake, flood, fire, riot, storm, or other natural disaster. -/
  naturalDisaster : Bool := true
  /-- P01: whole days from the proclamation or declaration to the day the increased rate is charged (0 = same day). The ban lasts for 30 days following it. -/
  daysSinceProclamation : Nat := 0
  /-- P01: the party raising the rate is an owner or operator of a hotel or motel. -/
  isHotelOrMotelOwnerOperator : Bool := true
  /-- P01: the regular rate as advertised immediately prior to the proclamation or declaration, in cents. -/
  advertisedRegularRateCents : Nat := 0
  /-- P01: the rate now charged, in cents. -/
  newRateCents : Nat := 0
  /-- P02: the owner/operator proves the increase is directly attributable to additional costs imposed on it for goods or labor used in its business. -/
  provenAdditionalCosts : Bool := false
  /-- P02: the owner/operator proves the increase is a seasonal adjustment in rates that is regularly scheduled. -/
  provenSeasonalAdjustment : Bool := false
  /-- P02: the owner/operator proves the rate is a previously contracted rate. -/
  provenPreviouslyContracted : Bool := false
  deriving DecidableEq, Repr

/-- P01/P02: 1 if the rate charged is a prohibited increase (the emergency qualifies, the charge falls within the 30 days following it, and the new rate is more than 10 percent above the advertised rate, and no P02 exception is proven); 0 otherwise. Does NOT cover penalties or remedies (not in this section). -/
/- "Upon the proclamation of a state of emergency resulting from an earthquake, flood, fire, riot, storm, or other natural disaster declared by the President of the United States or the Governor, or upon the declaration of a local emergency ... by the executive officer of any county, city, or city and county, and for a period of 30 days following that proclamation or declaration, an owner or operator of a hotel or motel may not increase the hotel or motel's regular rates, as advertised immediately prior to the proclamation or declaration of emergency, by more than 10 percent.
   This prohibition does not apply if the owner or operator can prove that the increase in price is directly attributable to additional costs imposed on it for goods or labor used in its business, to seasonal adjustments in rates that are regularly scheduled, or to previously contracted rates."
   The three exceptions are alternatives ("or"): any one is enough. -/
def increaseProhibited (c : Case) : Nat :=
  let emergency := match c.declarer with
    | Declarer.none => false
    | _ => true
  let exempt := c.provenAdditionalCosts || c.provenSeasonalAdjustment || c.provenPreviouslyContracted
  if emergency && c.naturalDisaster && c.isHotelOrMotelOwnerOperator
      && decide (c.daysSinceProclamation ≤ 30)
      && decide (c.advertisedRegularRateCents * 110 < c.newRateCents * 100)
      && !exempt then 1 else 0

-- Tests
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 11000 } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 11001 } == 1
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 10999 } == 0
#guard increaseProhibited { declarer := Declarer.localExecutive, advertisedRegularRateCents := 10000, newRateCents := 20000 } == 1
#guard increaseProhibited { declarer := Declarer.localExecutive, daysSinceProclamation := 30, advertisedRegularRateCents := 10000, newRateCents := 20000 } == 1
#guard increaseProhibited { declarer := Declarer.localExecutive, daysSinceProclamation := 31, advertisedRegularRateCents := 10000, newRateCents := 20000 } == 0
#guard increaseProhibited { declarer := Declarer.none, advertisedRegularRateCents := 10000, newRateCents := 20000 } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, naturalDisaster := false, advertisedRegularRateCents := 10000, newRateCents := 20000 } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, isHotelOrMotelOwnerOperator := false, advertisedRegularRateCents := 10000, newRateCents := 20000 } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 20000, provenAdditionalCosts := true } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 20000, provenSeasonalAdjustment := true } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 20000, provenPreviouslyContracted := true } == 0
#guard increaseProhibited { declarer := Declarer.presidentOrGovernor, advertisedRegularRateCents := 10000, newRateCents := 9000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- governor, day 5, 10.01% increase (P01): more than 10 percent
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 11001} == 1)

-- governor, day 5, exactly 10% (P01): not more than 10 percent
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 11000} == 0)

-- governor, day 5, 9.99% increase (P01): under 10 percent
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 10999} == 0)

-- odd base rate just over 10% (P01): 9999 * 1.1 = 10998.9; 10999 is more
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 9999, newRateCents := 10999} == 1)

-- odd base rate just under 10% (P01): 10998 is below 10998.9
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 9999, newRateCents := 10998} == 0)

-- local executive declaration (P01): local emergency also counts
#guard (increaseProhibited {declarer := Declarer.localExecutive, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000} == 1)

-- no declaration (P01): no proclamation or declaration
#guard (increaseProhibited {declarer := Declarer.none, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000} == 0)

-- not a natural disaster (P01): emergency must result from listed events
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, naturalDisaster := false, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000} == 0)

-- same day as proclamation (P01): upon the proclamation
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 0, advertisedRegularRateCents := 10000, newRateCents := 15000} == 1)

-- day 29 (P01): within 30 days following
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 29, advertisedRegularRateCents := 10000, newRateCents := 15000} == 1)

-- day 31 (P01): past the 30-day period
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 31, advertisedRegularRateCents := 10000, newRateCents := 15000} == 0)

-- not hotel owner or operator (P01): applies to hotel/motel owners or operators
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, isHotelOrMotelOwnerOperator := false, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000} == 0)

-- proven additional costs (P02): exception
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000, provenAdditionalCosts := true} == 0)

-- proven seasonal adjustment (P02): exception
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000, provenSeasonalAdjustment := true} == 0)

-- proven previously contracted rate (P02): exception
#guard (increaseProhibited {declarer := Declarer.localExecutive, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 15000, provenPreviouslyContracted := true} == 0)

-- rate decreased (P01): no increase
#guard (increaseProhibited {declarer := Declarer.presidentOrGovernor, daysSinceProclamation := 5, advertisedRegularRateCents := 10000, newRateCents := 9000} == 0)

end CaliforniaLaw.BPC.S17568_5
