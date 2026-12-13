/-!
# Vehicle Code § 21651

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 608 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) Whenever a highway has been divided into two or more roadways by means of intermittent barriers or by means of a dividing section of not less than two feet in width, either unpaved or delineated by curbs, double-parallel lines, or other markings on the roadway, it is unlawful to do either of the following:

**P02** (1) To drive any vehicle over, upon, or across the dividing section.

**P03** (2) To make any left, semicircular, or U-turn with the vehicle on the divided highway, except through an opening in the barrier designated and intended by public authorities for the use of vehicles or through a plainly marked opening in the
dividing section.

**P04** (b) It is unlawful to drive any vehicle upon a highway, except to the right of an intermittent barrier or a dividing section which separates two or more opposing lanes of traffic.

**P05** Except as otherwise provided in subdivision (c), a violation of this subdivision is a misdemeanor.

**P06** (c) Any willful violation of subdivision (b) which results in injury to, or death of, a person shall be punished by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code, or imprisonment in a county jail for a period of not more than six months.
-/

/-!
## Choices made where the text is open

- Does (b) apply only on a highway divided as described in (a), or on any highway? Rules treat (b) as standing alone (no division needed).
- "A violation of this subdivision is a misdemeanor" sits after (b); read as covering (b) only, so a violation of (a) has no penalty stated (noPenaltyStated). Confirm.
- For (a)(1), "dividing section" is read to include the case of a highway divided only by intermittent barriers (division of either kind is enough). Confirm.
- For (c), the "willful" and "injury or death" conditions are both required; a willful violation causing injury is read as replacing the misdemeanor penalty rather than adding to it.
- Subdivision (b) does not repeat the two-foot minimum: whether driving left of a dividing section narrower than 24 inches violates (b) is unclear.
- Whether driving across an intermittent barrier (crossDividing with only a barrier, no dividing section) is "over the dividing section" under (a)(1) is unclear.
- Whether conduct notRightOfBarrier on a highway with neither barrier nor dividing section can be a violation is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says 'a violation of this subdivision is a misdemeanor'. It is placed under (b), and the code attaches it only to (b), leaving (a) with no penalty stated. That is a fair reading of where the sentence sits.
- P04 (b) is modelled as unconditionally unlawful once the conduct is 'notRightOfBarrier'. The case has no field confirming that a barrier or section separates OPPOSING lanes; the conduct label stands in for that fact.
- Width is a whole number of inches, so a fractional width just under 24 inches cannot be entered. This only matters at sub-inch precision.
- The two P03 exceptions (an opening designated by public authorities, or a plainly marked opening) share one flag. Either one should excuse the turn, so the answer is the same.
-/

namespace CaliforniaLaw.VEH.S21651

/-- What the driver did. -/
inductive Conduct where
  /-- Drove over, upon, or across the dividing section (P02). -/
  | crossDividing
  /-- Made a left, semicircular, or U-turn on the divided highway (P03). -/
  | leftOrUTurn
  /-- Drove on the highway not to the right of an intermittent barrier or dividing section separating opposing lanes (P04). -/
  | notRightOfBarrier
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Result of a violation. -/
inductive Penalty where
  /-- No violation. -/
  | none
  /-- Violation of subdivision (a) with no penalty stated in this section. -/
  | noPenaltyStated
  /-- Misdemeanor (P05). -/
  | misdemeanor
  /-- Willful violation of (b) causing injury/death: 1170(h) imprisonment or county jail up to six months (P06). -/
  | willfulInjury
  deriving DecidableEq, Repr

/-- A driver on a divided highway (VEH 21651). -/
structure Case where
  /-- P01: highway divided into two or more roadways by intermittent barriers. -/
  dividedByIntermittentBarrier : Bool := false
  /-- P01: highway divided by a dividing section (unpaved or delineated by curbs, double-parallel lines, or other markings). -/
  dividedByDividingSection : Bool := false
  /-- P01: width of the dividing section, in inches. -/
  dividingSectionWidthInches : Nat := 0
  /-- P01-P04: the driver's conduct. -/
  conduct : Conduct := .other
  /-- P03: a left, semicircular or U-turn was made through an opening designated and intended by public authorities for vehicles, or through a plainly marked opening in the dividing section. -/
  throughDesignatedOpening : Bool := false
  /-- P06: the violation was willful. -/
  willful : Bool := false
  /-- P06: the violation resulted in injury to or death of a person. -/
  resultedInInjuryOrDeath : Bool := false
  deriving DecidableEq, Repr

-- "(a) Whenever a highway has been divided into two or more roadways by means of intermittent
-- barriers or by means of a dividing section of not less than two feet in width, either unpaved
-- or delineated by curbs, double-parallel lines, or other markings on the roadway ..."
-- Two feet = 24 inches; "not less than" means 24 or more.
def isDivided (c : Case) : Bool :=
  c.dividedByIntermittentBarrier ||
    (c.dividedByDividingSection && decide (c.dividingSectionWidthInches ≥ 24))

/-- True if the conduct is unlawful under subdivision (a) or (b) (P01-P04). -/
-- "(1) To drive any vehicle over, upon, or across the dividing section."
-- "(2) To make any left, semicircular, or U-turn with the vehicle on the divided highway, except
-- through an opening in the barrier designated and intended by public authorities for the use of
-- vehicles or through a plainly marked opening in the dividing section."
-- "(b) It is unlawful to drive any vehicle upon a highway, except to the right of an intermittent
-- barrier or a dividing section which separates two or more opposing lanes of traffic."
-- Reading: (b) stands alone and does not need the (a) "whenever" condition; the
-- notRightOfBarrier conduct already says the driver was not to the right of a barrier.
def isUnlawful (c : Case) : Bool :=
  match c.conduct with
  | Conduct.crossDividing => isDivided c
  | Conduct.leftOrUTurn => isDivided c && !c.throughDesignatedOpening
  | Conduct.notRightOfBarrier => true
  | Conduct.other => false

/-- The penalty category stated in this section for the conduct (P05, P06). -/
-- "Except as otherwise provided in subdivision (c), a violation of this subdivision is a
-- misdemeanor." (read as attaching to (b), where it is placed)
-- "(c) Any willful violation of subdivision (b) which results in injury to, or death of, a person
-- shall be punished by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code,
-- or imprisonment in a county jail for a period of not more than six months."
-- A violation of (a) has no penalty stated here.
def penalty (c : Case) : Penalty :=
  match c.conduct with
  | Conduct.crossDividing => if isUnlawful c then Penalty.noPenaltyStated else Penalty.none
  | Conduct.leftOrUTurn => if isUnlawful c then Penalty.noPenaltyStated else Penalty.none
  | Conduct.notRightOfBarrier =>
      if c.willful && c.resultedInInjuryOrDeath then Penalty.willfulInjury else Penalty.misdemeanor
  | Conduct.other => Penalty.none

#guard isUnlawful { conduct := .crossDividing, dividedByDividingSection := true, dividingSectionWidthInches := 24 } = true
#guard isUnlawful { conduct := .crossDividing, dividedByDividingSection := true, dividingSectionWidthInches := 23 } = false
#guard isUnlawful { conduct := .crossDividing, dividedByIntermittentBarrier := true } = true
#guard isUnlawful { conduct := .leftOrUTurn, dividedByIntermittentBarrier := true, throughDesignatedOpening := true } = false
#guard isUnlawful { conduct := .leftOrUTurn, dividedByIntermittentBarrier := true } = true
#guard isUnlawful { conduct := .notRightOfBarrier } = true
#guard isUnlawful { conduct := .other, dividedByIntermittentBarrier := true } = false
#guard penalty { conduct := .notRightOfBarrier } = Penalty.misdemeanor
#guard penalty { conduct := .notRightOfBarrier, willful := true } = Penalty.misdemeanor
#guard penalty { conduct := .notRightOfBarrier, willful := true, resultedInInjuryOrDeath := true } = Penalty.willfulInjury
#guard penalty { conduct := .notRightOfBarrier, resultedInInjuryOrDeath := true } = Penalty.misdemeanor
#guard penalty { conduct := .crossDividing, dividedByIntermittentBarrier := true } = Penalty.noPenaltyStated
#guard penalty { conduct := .other } = Penalty.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cross dividing section exactly 2 ft (P01 P02): not less than two feet (24 in) qualifies
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 24, conduct := Conduct.crossDividing} == true)

-- cross dividing section 23 inches (P01 P02): section under two feet does not make a divided highway for (a)
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 23, conduct := Conduct.crossDividing} == false)

-- cross dividing section 25 inches (P01 P02): over two feet qualifies
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 25, conduct := Conduct.crossDividing} == true)

-- U-turn on 24-inch section, no opening (P01 P03): turn on divided highway not through an opening
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 24, conduct := Conduct.leftOrUTurn} == true)

-- U-turn on 24-inch section through marked opening (P01 P03): exception for plainly marked opening
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 24, conduct := Conduct.leftOrUTurn, throughDesignatedOpening := true} == false)

-- left turn across intermittent barrier, no opening (P01 P03): barrier-divided highway, turn not through opening
#guard (isUnlawful {dividedByIntermittentBarrier := true, conduct := Conduct.leftOrUTurn} == true)

-- left turn through designated barrier opening (P01 P03): opening designated by public authorities
#guard (isUnlawful {dividedByIntermittentBarrier := true, conduct := Conduct.leftOrUTurn, throughDesignatedOpening := true} == false)

-- U-turn where section only 23 inches (P01 P03): not a divided highway under (a)
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 23, conduct := Conduct.leftOrUTurn} == false)

-- U-turn on wide section 300 inches (P01 P03): well over two feet
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 300, conduct := Conduct.leftOrUTurn} == true)

-- U-turn on undivided highway (P01 P03): no barrier or dividing section
#guard (isUnlawful {conduct := Conduct.leftOrUTurn} == false)

-- driving left of intermittent barrier (P04): must drive to the right of barrier
#guard (isUnlawful {dividedByIntermittentBarrier := true, conduct := Conduct.notRightOfBarrier} == true)

-- driving left of 24-inch dividing section (P04): must drive to the right of dividing section
#guard (isUnlawful {dividedByDividingSection := true, dividingSectionWidthInches := 24, conduct := Conduct.notRightOfBarrier} == true)

-- other conduct on divided highway (P01 P04): no prohibited act
#guard (isUnlawful {dividedByIntermittentBarrier := true, dividedByDividingSection := true, dividingSectionWidthInches := 48, conduct := Conduct.other} == false)

-- (b) violation not willful (P04 P05): violation of (b) is a misdemeanor
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.notRightOfBarrier} == Penalty.misdemeanor)

-- (b) willful, no injury (P05 P06): (c) needs injury or death
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.notRightOfBarrier, willful := true} == Penalty.misdemeanor)

-- (b) willful with injury (P06): willful violation of (b) resulting in injury
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.notRightOfBarrier, willful := true, resultedInInjuryOrDeath := true} == Penalty.willfulInjury)

-- (b) not willful with injury (P05 P06): (c) needs willfulness
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.notRightOfBarrier, resultedInInjuryOrDeath := true} == Penalty.misdemeanor)

-- (b) willful injury, dividing section (P04 P06): willful (b) violation causing injury or death
#guard (penalty {dividedByDividingSection := true, dividingSectionWidthInches := 24, conduct := Conduct.notRightOfBarrier, willful := true, resultedInInjuryOrDeath := true} == Penalty.willfulInjury)

-- (a) crossing violation penalty (P02 P05): P05 penalty is for subdivision (b) only
#guard (penalty {dividedByDividingSection := true, dividingSectionWidthInches := 24, conduct := Conduct.crossDividing} == Penalty.noPenaltyStated)

-- (a) turn willful injury (P03 P06): (c) applies only to subdivision (b)
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.leftOrUTurn, willful := true, resultedInInjuryOrDeath := true} == Penalty.noPenaltyStated)

-- lawful turn through opening penalty (P03): no violation
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.leftOrUTurn, throughDesignatedOpening := true} == Penalty.none)

-- other conduct penalty (P01): no violation
#guard (penalty {dividedByIntermittentBarrier := true, conduct := Conduct.other, willful := true, resultedInInjuryOrDeath := true} == Penalty.none)

end CaliforniaLaw.VEH.S21651
