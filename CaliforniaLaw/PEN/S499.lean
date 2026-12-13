/-!
# Penal Code § 499

Status: **passed**

## The law

Stats. 1993, Ch. 1125, Sec. 8 (AB 1630, 1993-94 session). In force from 1997-01-01.

**P01** (a) Any person who, having been convicted of a previous violation of Section 10851 of the Vehicle Code, or of subdivision (d) of Section 487, involving a vehicle or vessel, and having served a term therefor in any penal institution or having been imprisoned therein as a condition of probation for the offense, is subsequently convicted of a violation of Section 499b, involving a vehicle or vessel, is punishable for the subsequent offense by imprisonment in the county jail not exceeding one year or the state prison for 16
months, two, or three years.

**P02** (b) Any person convicted of a violation of Section 499b, who has been previously convicted under charges separately brought and tried two or more times of a violation of Section 499b, all such violations involving a vehicle or vessel, and who has been imprisoned therefore as a condition of probation or otherwise at least once, is punishable by imprisonment in the county jail for not more than one year or in the state prison for 16 months, two, or three years.

**P03** (c) This section shall become operative on January 1, 1997.
-/

/-!
## Choices made where the text is open

- In (a), does "involving a vehicle or vessel" qualify only Penal Code 487(d), or also Vehicle Code 10851? I applied it to 487(d) only.
- In (b), must the imprisonment be for one of the qualifying 499b priors? I required that.
- In (b), "separately brought and tried" is a per-prior flag in the header; I required it on each counted prior. Is a prior tried together with another counted once or not at all?
- In (b), the text says "imprisoned therefore"; I read it as "therefor".
- Does the section apply by year of the current offense or of conviction? The header gives one year; I used it.
- Header gap: no field for whether the prior conviction came before the current offense or the order of priors.
- Whether a Vehicle Code 10851 prior must also be flagged as involving a vehicle or vessel ("involving a vehicle or vessel" may modify only 487(d) or both).
- Under (b), when only some of the 499b priors are flagged separately brought and tried (the flag describes a relation between priors).
- Under (b), when there are two or more 499b vehicle priors plus another 499b prior not involving a vehicle ("all such violations involving a vehicle or vessel").
- Under (b), whether the imprisonment must be for one of the qualifying 499b priors or may be for any offense ("imprisoned therefore ... or otherwise").
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'involving a vehicle or vessel' may qualify both VC 10851 and PC 487(d), or only 487(d). The code applies it only to 487(d), so a 10851 prior flagged as not involving a vehicle still qualifies. This is a fair grammatical reading.
- In P02, the code requires the at-least-once imprisonment to be for one of the qualifying 499b priors. This is a fair reading of 'imprisoned therefore'.
- Operativeness is checked by year only (P03). Any date in 1997 or later is on or after 1997-01-01, so nothing is lost.
-/

namespace CaliforniaLaw.PEN.S499

/-- The offense of a conviction (P01, P02). -/
inductive Offense where
  /-- Vehicle Code 10851 (P01). -/
  | vc10851
  /-- Penal Code 487(d) (P01). -/
  | pc487d
  /-- Penal Code 499b (P01, P02). -/
  | pc499b
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- One previous conviction. -/
structure Prior where
  /-- The offense convicted of. -/
  offense : Offense := Offense.other
  /-- The offense involved a vehicle or vessel (P01, P02). -/
  involvedVehicleOrVessel : Bool := false
  /-- The person served a term in a penal institution or was imprisoned there as a condition of probation for it (P01, P02). -/
  imprisoned : Bool := false
  /-- Charges were separately brought and tried from the other priors (P02). -/
  separatelyBroughtAndTried : Bool := false
  deriving DecidableEq, Repr

/-- The current case. -/
structure Case where
  /-- Convicted now of Penal Code 499b involving a vehicle or vessel (P01, P02). -/
  convictedOf499bVehicleOrVessel : Bool := false
  /-- Year of the current offense/conviction; the section operates only from 1997-01-01 (P03). -/
  year : Nat := 1997
  /-- All previous convictions of the person. -/
  priors : List Prior := []
  deriving DecidableEq, Repr

/-- The punishment range available. -/
inductive Punishment where
  /-- This section's enhanced punishment does not apply. -/
  | notApplicable
  /-- Punishable by county jail up to one year, or state prison for 16 months, two, or three years (P01, P02). -/
  | jailUpTo1YearOrPrison16mo2or3yr
  deriving DecidableEq, Repr

-- (a) "Any person who, having been convicted of a previous violation of Section 10851 of the
-- Vehicle Code, or of subdivision (d) of Section 487, involving a vehicle or vessel, and having
-- served a term therefor in any penal institution or having been imprisoned therein as a
-- condition of probation for the offense, is subsequently convicted of a violation of Section
-- 499b, involving a vehicle or vessel"
-- Reading: "involving a vehicle or vessel" qualifies 487(d) only; 10851 needs no extra flag.
def qualifiesA (c : Case) : Bool :=
  c.convictedOf499bVehicleOrVessel &&
    c.priors.any (fun p =>
      (p.offense == Offense.vc10851 || (p.offense == Offense.pc487d && p.involvedVehicleOrVessel))
        && p.imprisoned)

-- (b) "Any person convicted of a violation of Section 499b, who has been previously convicted
-- under charges separately brought and tried two or more times of a violation of Section 499b,
-- all such violations involving a vehicle or vessel, and who has been imprisoned therefore as a
-- condition of probation or otherwise at least once"
-- Reading: at least two qualifying priors (499b, vehicle or vessel, separately brought and
-- tried), and at least one of those qualifying priors involved imprisonment.
def qualifyingPriorsB (c : Case) : List Prior :=
  c.priors.filter (fun p =>
    p.offense == Offense.pc499b && p.involvedVehicleOrVessel && p.separatelyBroughtAndTried)

def qualifiesB (c : Case) : Bool :=
  c.convictedOf499bVehicleOrVessel &&
    decide (2 ≤ (qualifyingPriorsB c).length) &&
    (qualifyingPriorsB c).any (fun p => p.imprisoned)

/-- Whether this section's punishment applies to the current conviction under (a) or (b). It does NOT choose between jail and prison, or cover other penalties. -/
-- "(c) This section shall become operative on January 1, 1997." Year 1997 or later is operative.
def punishment (c : Case) : Punishment :=
  if c.year ≥ 1997 && (qualifiesA c || qualifiesB c) then
    Punishment.jailUpTo1YearOrPrison16mo2or3yr
  else Punishment.notApplicable

private def pr (o : Offense) (v i s : Bool) : Prior :=
  { offense := o, involvedVehicleOrVessel := v, imprisoned := i, separatelyBroughtAndTried := s }

#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.vc10851 false true false] } == Punishment.jailUpTo1YearOrPrison16mo2or3yr
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.pc487d true true false] } == Punishment.jailUpTo1YearOrPrison16mo2or3yr
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.pc487d false true false] } == Punishment.notApplicable
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.vc10851 true false false] } == Punishment.notApplicable
#guard punishment { convictedOf499bVehicleOrVessel := false, priors := [pr Offense.vc10851 true true false] } == Punishment.notApplicable
#guard punishment { convictedOf499bVehicleOrVessel := true, year := 1996, priors := [pr Offense.vc10851 true true false] } == Punishment.notApplicable
#guard punishment { convictedOf499bVehicleOrVessel := true, year := 1997, priors := [pr Offense.vc10851 true true false] } == Punishment.jailUpTo1YearOrPrison16mo2or3yr
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.pc499b true true true, pr Offense.pc499b true false true] } == Punishment.jailUpTo1YearOrPrison16mo2or3yr
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.pc499b true true true] } == Punishment.notApplicable
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.pc499b true false true, pr Offense.pc499b true false true] } == Punishment.notApplicable
#guard punishment { convictedOf499bVehicleOrVessel := true, priors := [pr Offense.pc499b true true false, pr Offense.pc499b true false true] } == Punishment.notApplicable
#guard punishment {} == Punishment.notApplicable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) prior 10851 imprisoned (P01 P03): prior 10851, served a term, now 499b vehicle
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1997, priors := [{offense := Offense.vc10851, involvedVehicleOrVessel := true, imprisoned := true}]} == Punishment.jailUpTo1YearOrPrison16mo2or3yr)

-- (a) prior 487(d) vehicle imprisoned (P01): prior 487(d) involving a vehicle, imprisoned
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1998, priors := [{offense := Offense.pc487d, involvedVehicleOrVessel := true, imprisoned := true}]} == Punishment.jailUpTo1YearOrPrison16mo2or3yr)

-- (a) prior 487(d) not vehicle (P01): 487(d) prior must involve a vehicle or vessel
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1998, priors := [{offense := Offense.pc487d, involvedVehicleOrVessel := false, imprisoned := true}]} == Punishment.notApplicable)

-- (a) prior 10851 not imprisoned (P01): must have served a term or been imprisoned as condition of probation
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1998, priors := [{offense := Offense.vc10851, involvedVehicleOrVessel := true, imprisoned := false}]} == Punishment.notApplicable)

-- (a) current not 499b vehicle (P01): subsequent conviction must be 499b involving vehicle or vessel
#guard (punishment {convictedOf499bVehicleOrVessel := false, year := 1998, priors := [{offense := Offense.vc10851, involvedVehicleOrVessel := true, imprisoned := true}]} == Punishment.notApplicable)

-- (a) prior other offense (P01): prior must be 10851 or 487(d)
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1998, priors := [{offense := Offense.other, involvedVehicleOrVessel := true, imprisoned := true}]} == Punishment.notApplicable)

-- single 499b prior (P01 P02): (a) needs 10851/487(d); (b) needs two or more 499b priors
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1998, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}]} == Punishment.notApplicable)

-- no priors (P01 P02): no prior convictions
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1998, priors := []} == Punishment.notApplicable)

-- (a) year 1996 (P01 P03): operative January 1, 1997
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1996, priors := [{offense := Offense.vc10851, involvedVehicleOrVessel := true, imprisoned := true}]} == Punishment.notApplicable)

-- (b) two 499b priors, one imprisoned (P02): two separate 499b vehicle priors, imprisoned at least once
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1997, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := false, separatelyBroughtAndTried := true}]} == Punishment.jailUpTo1YearOrPrison16mo2or3yr)

-- (b) two 499b priors, both imprisoned (P02): at least once includes twice
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 2000, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}]} == Punishment.jailUpTo1YearOrPrison16mo2or3yr)

-- (b) two 499b priors, never imprisoned (P02): must have been imprisoned at least once
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 2000, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := false, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := false, separatelyBroughtAndTried := true}]} == Punishment.notApplicable)

-- (b) three 499b priors, one imprisoned (P02): two or more times; imprisoned at least once
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 2000, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := false, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := false, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}]} == Punishment.jailUpTo1YearOrPrison16mo2or3yr)

-- (b) two priors, one not vehicle (P02): all such violations must involve a vehicle or vessel; only one does
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 2000, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := false, imprisoned := true, separatelyBroughtAndTried := true}]} == Punishment.notApplicable)

-- (b) two priors, not separately tried (P02): charges must be separately brought and tried
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 2000, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := false}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := false}]} == Punishment.notApplicable)

-- (b) current not 499b vehicle (P02): current conviction must be 499b involving vehicle or vessel
#guard (punishment {convictedOf499bVehicleOrVessel := false, year := 2000, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}]} == Punishment.notApplicable)

-- (b) year 1996 (P02 P03): operative January 1, 1997
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 1996, priors := [{offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}, {offense := Offense.pc499b, involvedVehicleOrVessel := true, imprisoned := true, separatelyBroughtAndTried := true}]} == Punishment.notApplicable)

-- (a) with an unrelated other prior too (P01): one qualifying 487(d) prior suffices
#guard (punishment {convictedOf499bVehicleOrVessel := true, year := 2005, priors := [{offense := Offense.other}, {offense := Offense.pc487d, involvedVehicleOrVessel := true, imprisoned := true}]} == Punishment.jailUpTo1YearOrPrison16mo2or3yr)

end CaliforniaLaw.PEN.S499
