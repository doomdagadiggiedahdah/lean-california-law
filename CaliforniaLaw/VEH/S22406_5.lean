/-!
# Vehicle Code § 22406.5

Status: **passed**

## The law

Stats. 1991, Ch. 1043, Sec. 1 (SB 123, 1991-92 session). In force from 1992-01-01.

**P01** Any person who drives a tank vehicle subject to Division 14.7 (commencing with Section 34000) while transporting more than 500 gallons of flammable liquid at a speed greater than the applicable speed limit or in willful or wanton disregard for the safety of persons or property is, in addition to any other applicable penalty, subject to a fine of not less than five hundred dollars ($500) for a first offense and, for a second or subsequent offense within two years of a prior offense, to a fine of not less than two thousand dollars ($2,000) and a suspension of up to six months of a hazardous materials or cargo tank endorsement, or both.
-/

/-!
## Choices made where the text is open

- The text could be read so that "more than 500 gallons" attaches only to the speed alternative and not to "willful or wanton disregard". I applied the 500-gallon and tank-vehicle conditions to both alternatives (plainest reading).
- "Prior offense" is taken from the header as a prior offense under this section within two years; the text says "a prior offense" without saying which.
- "a fine of not less than $2,000 and a suspension of up to six months ..., or both": the trailing "or both" suggests the court might impose only the suspension, so whether the $2,000 minimum fine is mandatory on a second offense is uncertain The second-offense minimum fine is therefore not tested.
-/

/-!
## Points a checker marked as unclear or missing

- For a repeat offense within two years, the text says 'a fine of not less than $2,000 and a suspension of up to six months ..., or both'. 'Or both' suggests the fine and the suspension are alternatives, which would mean a suspension-only sentence with no $2,000 minimum fine is possible. The code always reports a $2,000 minimum. That is a fair reading of the 'and' wording.
- The code applies the tank-vehicle and >500-gallon conditions to both alternatives (speeding, and willful or wanton disregard). That is the natural grammatical reading.
- priorOffenseWithinTwoYears is a single Bool. The two-year window cannot be computed from dates.
-/

namespace CaliforniaLaw.VEH.S22406_5

/-- Facts about a tank vehicle driver (VEH 22406.5). -/
structure Case where
  /-- The vehicle driven is a tank vehicle subject to Division 14.7 (commencing with Section 34000) (P01). -/
  isTankVehicleDiv14_7 : Bool := false
  /-- Gallons of flammable liquid being transported (P01). -/
  flammableLiquidGallons : Nat := 0
  /-- The driver drove at a speed greater than the applicable speed limit (P01). -/
  exceededSpeedLimit : Bool := false
  /-- The driver drove in willful or wanton disregard for the safety of persons or property (P01). -/
  willfulOrWantonDisregard : Bool := false
  /-- The driver has a prior offense under this section within two years before this offense (P01). -/
  priorOffenseWithinTwoYears : Bool := false
  deriving DecidableEq, Repr

/- Helper. "Any person who drives a tank vehicle subject to Division 14.7 ... while transporting more than 500 gallons of flammable liquid at a speed greater than the applicable speed limit or in willful or wanton disregard for the safety of persons or property"
   Reading: the tank vehicle and "more than 500 gallons" conditions apply to both the speed and the willful-disregard alternatives. -/
def sectionApplies (c : Case) : Bool :=
  c.isTankVehicleDiv14_7 && decide (c.flammableLiquidGallons > 500)
    && (c.exceededSpeedLimit || c.willfulOrWantonDisregard)

/-- Minimum fine, in cents, under this section: 50000 for a first offense, 200000 for a second or subsequent offense within two years; 0 if the section does not apply (P01).
Does NOT cover other applicable penalties. -/
/- "a fine of not less than five hundred dollars ($500) for a first offense and, for a second or subsequent offense within two years of a prior offense, to a fine of not less than two thousand dollars ($2,000)" -/
def minimum_fine_cents (c : Case) : Nat :=
  if sectionApplies c then (if c.priorOffenseWithinTwoYears then 200000 else 50000) else 0

/-- Maximum months of suspension of a hazardous materials or cargo tank endorsement: 6 for a second or subsequent offense within two years, else 0 (P01). It is an upper limit ("up to"), not required. -/
/- "and a suspension of up to six months of a hazardous materials or cargo tank endorsement, or both" (second or subsequent offense only) -/
def max_endorsement_suspension_months (c : Case) : Nat :=
  if sectionApplies c && c.priorOffenseWithinTwoYears then 6 else 0

def base : Case :=
  { isTankVehicleDiv14_7 := true, flammableLiquidGallons := 501, exceededSpeedLimit := true }

#guard minimum_fine_cents base = 50000
#guard minimum_fine_cents { base with flammableLiquidGallons := 500 } = 0
#guard minimum_fine_cents { base with flammableLiquidGallons := 499 } = 0
#guard minimum_fine_cents { base with isTankVehicleDiv14_7 := false } = 0
#guard minimum_fine_cents { base with exceededSpeedLimit := false } = 0
#guard minimum_fine_cents { base with exceededSpeedLimit := false, willfulOrWantonDisregard := true } = 50000
#guard minimum_fine_cents { base with priorOffenseWithinTwoYears := true } = 200000
#guard minimum_fine_cents { base with isTankVehicleDiv14_7 := false, priorOffenseWithinTwoYears := true } = 0
#guard max_endorsement_suspension_months base = 0
#guard max_endorsement_suspension_months { base with priorOffenseWithinTwoYears := true } = 6
#guard max_endorsement_suspension_months { base with priorOffenseWithinTwoYears := true, flammableLiquidGallons := 500 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first offense speeding 501 gal (P01): more than 500 gallons, $500
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 501, exceededSpeedLimit := true} == 50000)

-- exactly 500 gal (P01): not more than 500
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 500, exceededSpeedLimit := true} == 0)

-- 499 gal (P01): not more than 500
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 499, exceededSpeedLimit := true} == 0)

-- willful disregard only (P01): either speed or disregard
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 1000, willfulOrWantonDisregard := true} == 50000)

-- both speed and disregard (P01): first offense
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 1000, exceededSpeedLimit := true, willfulOrWantonDisregard := true} == 50000)

-- no speed no disregard (P01): no prohibited driving
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 1000} == 0)

-- not tank vehicle (P01): must be tank vehicle under Div 14.7
#guard (minimum_fine_cents {flammableLiquidGallons := 1000, exceededSpeedLimit := true} == 0)

-- prior but 500 gal (P01): section does not apply
#guard (minimum_fine_cents {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 500, exceededSpeedLimit := true, priorOffenseWithinTwoYears := true} == 0)

-- prior but not tank (P01): section does not apply
#guard (minimum_fine_cents {flammableLiquidGallons := 1000, willfulOrWantonDisregard := true, priorOffenseWithinTwoYears := true} == 0)

-- suspension second offense (P01): up to six months
#guard (max_endorsement_suspension_months {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 501, exceededSpeedLimit := true, priorOffenseWithinTwoYears := true} == 6)

-- suspension first offense (P01): only for second offense
#guard (max_endorsement_suspension_months {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 501, exceededSpeedLimit := true} == 0)

-- suspension prior, 500 gal (P01): section does not apply
#guard (max_endorsement_suspension_months {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 500, exceededSpeedLimit := true, priorOffenseWithinTwoYears := true} == 0)

-- suspension prior, no prohibited driving (P01): no offense
#guard (max_endorsement_suspension_months {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 2000, priorOffenseWithinTwoYears := true} == 0)

-- suspension prior, disregard (P01): second offense
#guard (max_endorsement_suspension_months {isTankVehicleDiv14_7 := true, flammableLiquidGallons := 2000, willfulOrWantonDisregard := true, priorOffenseWithinTwoYears := true} == 6)

end CaliforniaLaw.VEH.S22406_5
