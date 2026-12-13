/-!
# Vehicle Code § 23558

Status: **passed**

## The law

Stats. 2007, Ch. 747, Sec. 34 (AB 678, 2007-08 session). In force from 2008-01-01.

**P01** A person who proximately causes bodily injury or death to more than one victim in any one instance of driving in violation of Section 23153 of this code or in violation of Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code, shall, upon a felony conviction, and notwithstanding subdivision (g) of Section 1170.1 of the Penal Code, receive an enhancement of one year in the state prison for each additional injured victim.

**P02** The enhanced sentence provided for in this section shall not be imposed unless the fact of the bodily injury to each
additional victim is charged in the accusatory pleading and admitted or found to be true by the trier of fact.

**P03** The maximum number of one year enhancements that may be imposed pursuant to this section is three.

**P04** Notwithstanding any other provision of law, the court may strike the enhancements provided in this section if it determines that there are circumstances in mitigation of the additional punishment and states on the record its reasons for striking the additional punishment.
-/

/-!
## Choices made where the text is open

- The header counts only additional victims who were charged and proven; I take the enhancement as the smaller of that count and (victims - 1), capped at 3. Please confirm.
- P04 "may strike": I treat courtStrikes as the court having actually struck, so the result is 0. Whether the court strikes is a judicial decision.
- "notwithstanding subdivision (g) of Section 1170.1" is not modelled (other section).
- Victims who died (no bodily injury) as additional victims: P01 counts "bodily injury or death" but awards a year per "additional injured victim" and P02 speaks only of "bodily injury"; whether a death-only additional victim counts is not settled.
- Inconsistent facts where additionalVictimsProven exceeds victims - 1 are not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- P04 lets the court strike 'the enhancements'. The code models only striking all of them, not striking some. A fair reading.
- courtStrikes bundles the mitigation finding and the statement of reasons on the record into one fact.
-/

namespace CaliforniaLaw.VEH.S23558

/-- Which offense the conviction is for (P01). -/
inductive Offense where
  /-- Driving in violation of Vehicle Code 23153. -/
  | veh23153
  /-- Penal Code 191.5 (gross vehicular manslaughter while intoxicated). -/
  | pc191_5
  /-- Penal Code 192.5(a). -/
  | pc192_5a
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one conviction arising from one instance of driving. -/
structure Case where
  /-- The offense of conviction (P01). -/
  offense : Offense := Offense.other
  /-- True if the conviction is a felony conviction (P01). -/
  felonyConviction : Bool := false
  /-- Number of victims (count of people) that the person proximately caused bodily injury or death to in this one instance of driving (P01). The first victim is not an "additional" victim. -/
  victims : Nat := 0
  /-- Number of additional victims whose bodily injury is charged in the accusatory pleading AND admitted or found true by the trier of fact (P02). Counts only additional victims, beyond the first. -/
  additionalVictimsProven : Nat := 0
  /-- True if the court strikes the enhancements: it found circumstances in mitigation and stated its reasons on the record (P04). -/
  courtStrikes : Bool := false
  deriving DecidableEq, Repr

-- P01: "driving in violation of Section 23153 of this code or in violation of Section 191.5 of,
-- or subdivision (a) of Section 192.5 of, the Penal Code"
def qualifyingOffense (o : Offense) : Bool :=
  o == Offense.veh23153 || o == Offense.pc191_5 || o == Offense.pc192_5a

-- P01: "upon a felony conviction ... receive an enhancement of one year in the state prison
-- for each additional injured victim." (more than one victim, so additional = victims - 1)
-- P02: "shall not be imposed unless the fact of the bodily injury to each additional victim is
-- charged in the accusatory pleading and admitted or found to be true" (count only proven ones)
-- P03: "The maximum number of one year enhancements that may be imposed ... is three."
-- P04: "the court may strike the enhancements ... and states on the record its reasons"
-- Reading: courtStrikes is the fact that the court did strike, giving 0.
/-- Years of state prison enhancement imposed under this section: one year per additional injured victim who was charged and proven, at most three years in total (P01-P03), and 0 if the court strikes the enhancement (P04). Does NOT cover the base sentence or other enhancements. -/
def enhancementYears (c : Case) : Nat :=
  if qualifyingOffense c.offense && c.felonyConviction && !c.courtStrikes then
    Nat.min (Nat.min c.additionalVictimsProven (c.victims - 1)) 3
  else 0

#guard enhancementYears { offense := .veh23153, felonyConviction := true, victims := 4, additionalVictimsProven := 3 } == 3
#guard enhancementYears { offense := .veh23153, felonyConviction := true, victims := 5, additionalVictimsProven := 4 } == 3
#guard enhancementYears { offense := .pc191_5, felonyConviction := true, victims := 3, additionalVictimsProven := 2 } == 2
#guard enhancementYears { offense := .pc192_5a, felonyConviction := true, victims := 2, additionalVictimsProven := 1 } == 1
#guard enhancementYears { offense := .veh23153, felonyConviction := true, victims := 1, additionalVictimsProven := 0 } == 0
#guard enhancementYears { offense := .veh23153, felonyConviction := true, victims := 3, additionalVictimsProven := 0 } == 0
#guard enhancementYears { offense := .veh23153, felonyConviction := true, victims := 2, additionalVictimsProven := 5 } == 1
#guard enhancementYears { offense := .veh23153, felonyConviction := false, victims := 3, additionalVictimsProven := 2 } == 0
#guard enhancementYears { offense := .veh23153, felonyConviction := true, victims := 3, additionalVictimsProven := 2, courtStrikes := true } == 0
#guard enhancementYears { offense := .other, felonyConviction := true, victims := 3, additionalVictimsProven := 2 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two victims, one additional proven (P01 P02): one year for one additional injured victim
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 2, additionalVictimsProven := 1} == 1)

-- single victim (P01): requires more than one victim
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 1, additionalVictimsProven := 0} == 0)

-- three victims, two proven (P01 P02): one year each for two additional victims
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 3, additionalVictimsProven := 2} == 2)

-- four victims, three proven - at cap (P01 P03): three equals the maximum
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 4, additionalVictimsProven := 3} == 3)

-- five victims, four proven - over cap (P01 P03): maximum number of enhancements is three
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 5, additionalVictimsProven := 4} == 3)

-- four victims, only two proven (P02): only charged and proven additional victims count
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 4, additionalVictimsProven := 2} == 2)

-- three victims, none proven (P02): not imposed unless charged and admitted/found true
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 3, additionalVictimsProven := 0} == 0)

-- not a felony conviction (P01): applies upon a felony conviction
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := false, victims := 3, additionalVictimsProven := 2} == 0)

-- other offense (P01): only 23153, PC 191.5, PC 192.5(a)
#guard (enhancementYears {offense := Offense.other, felonyConviction := true, victims := 3, additionalVictimsProven := 2} == 0)

-- PC 191.5 (P01): 191.5 is a listed offense
#guard (enhancementYears {offense := Offense.pc191_5, felonyConviction := true, victims := 3, additionalVictimsProven := 2} == 2)

-- PC 192.5(a) (P01): 192.5(a) is a listed offense
#guard (enhancementYears {offense := Offense.pc192_5a, felonyConviction := true, victims := 2, additionalVictimsProven := 1} == 1)

-- court strikes (P04): court may strike enhancements for mitigation with reasons stated
#guard (enhancementYears {offense := Offense.veh23153, felonyConviction := true, victims := 3, additionalVictimsProven := 2, courtStrikes := true} == 0)

-- court strikes over cap (P03 P04): struck enhancements impose nothing
#guard (enhancementYears {offense := Offense.pc191_5, felonyConviction := true, victims := 6, additionalVictimsProven := 5, courtStrikes := true} == 0)

end CaliforniaLaw.VEH.S23558
