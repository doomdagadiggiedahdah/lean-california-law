/-!
# Civil Code § 1708.9

Status: **passed**

## The law

Stats. 2014, Ch. 852, Sec. 2 (AB 1256, 2013-14 session). In force from 2015-07-01.

**P01** (a) It is unlawful for any person, except a parent or guardian acting toward his or her minor child, to commit any of the following acts:

**P02** (1) By force, threat of force, or physical obstruction that is a crime of violence, to intentionally injure, intimidate, interfere with, or attempt to injure, intimidate, or interfere with, any person attempting to enter or exit a facility.

**P03** (2) By nonviolent physical obstruction, to intentionally injure, intimidate, interfere with, or attempt to injure, intimidate, or interfere with, any person attempting to enter or exit a facility.

**P04** (b) For purposes of this section:

**P05** (1) “Facility” means any public or private school grounds, as described in subdivision (a) of Section 626.8 of the Penal Code, or any health facility, as described in Section 1250 of the Health and Safety Code.

**P06** (2) To “interfere” means to restrict a person’s freedom of movement.

**P07** (3) To “intimidate” means to place a person in reasonable apprehension of bodily harm to himself, herself, or another person.

**P08** (4) “Nonviolent” means conduct that would not constitute a crime of violence.

**P09** (5) “Physical obstruction” means rendering ingress to or egress from a facility impassable to another person, or rendering passage to or from a facility unreasonably difficult or hazardous to another person.

**P10** (c) A person aggrieved by a violation of subdivision (a) may bring a civil action to enjoin the violation, for compensatory and punitive damages, for injunctive relief, and for the cost of suit and reasonable attorney’s and expert witness’ fees.

**P11** With respect to compensatory damages, the plaintiff may elect, at any time prior to the rendering of a final judgment, to recover, in lieu of actual damages, an award of statutory damages in the amount of five thousand dollars ($5,000) per violation of paragraph (1) of subdivision (a), and one thousand dollars ($1,000) per violation of paragraph

**P12** (2) of subdivision (a).
(d) The Attorney General, a district attorney, or a city attorney may bring a civil action to enjoin a violation of subdivision (a), for compensatory damages to persons or entities aggrieved by the violation, and for the imposition of a civil penalty against each respondent.

**P13** The civil penalty for a violation of paragraph (1) of subdivision (a) shall not exceed fifteen thousand dollars ($15,000), or twenty-five thousand dollars ($25,000) for a second or subsequent violation.

**P14** The civil penalty for a violation of paragraph (2) of subdivision (a) shall not exceed five thousand dollars ($5,000), or twenty-five thousand dollars ($25,000) for a second or subsequent violation.

**P15** (e) This section shall not be construed to impair the right to engage in any constitutionally protected activity, including, but not limited to, speech, protest, or assembly.

**P16** (f) The adoption of the act that added this section is an exercise of the police power of the state for purposes of protecting the health, safety, and welfare of the people of California, and this section shall be liberally construed to effectuate that purpose.

**P17** (g) This section shall not be construed to restrict, inhibit, prevent, or bring a chilling effect upon any actions by a person that are reasonable under the circumstances to protect, secure, provide safety to, or prevent illness in any child or adult in a facility.
-/

/-!
## Choices made where the text is open

- Subdivisions (e) and (g) say the section is not "construed to impair" protected activity or reasonable protective actions. I treated both as full exclusions from violation. A court might treat them only as interpretive aids. Please confirm.
- "Second or subsequent violation": I counted any prior violation of subdivision (a), under either paragraph. It could mean only a prior violation of the same paragraph.
- "Crime of violence" is not defined here. I relied on the header facts crimeOfViolence and nonviolentObstruction, and treat crimeOfViolence as paragraph (1) when both are true.
- Statutory damages are "per violation". I multiply by violationCount and assume the plaintiff made the election. The civil penalty is a per-violation cap and is not multiplied.
- Whether statutory damages are available when the case has both (a)(1) and (a)(2) violations is not modelled, because the header counts violations of one kind only.
- Conduct flagged as both a crime of violence and nonviolent obstruction: contradictory facts, so the damages/penalty amount is not determined.
- Whether multiple violations counted in `violationCount` affect the per-violation civil penalty maximum (later ones being "subsequent").
-/

/-!
## Points a checker marked as unclear or missing

- P15/P17 are rules of construction ('shall not be construed to impair/restrict'); the code treats them as complete exclusions from liability. Fair reading given the facts available.
- P13/P14 'second or subsequent violation' — code counts any prior violation of (a) of either paragraph; reading it as same-paragraph only would also be defensible.
- if both crimeOfViolence and nonviolentObstruction are set (contradictory per P08), the code treats the conduct as (a)(1).
-/

namespace CaliforniaLaw.CIV.S1708_9

/-- Facts about one person's conduct at a facility (CIV 1708.9). -/
structure Case where
  /-- Actor is a parent or guardian acting toward their own minor child (P01). -/
  parentActingTowardMinorChild : Bool := false
  /-- Place is a public or private school grounds (PC 626.8(a)) or health facility (H&S 1250) (P05). -/
  atFacility : Bool := false
  /-- Actor intentionally injured, intimidated or interfered with, or attempted to, a person attempting to enter or exit (P02, P03). -/
  intentionalInterference : Bool := false
  /-- Conduct was by force, threat of force, or physical obstruction that is a crime of violence (P02, P08). -/
  crimeOfViolence : Bool := false
  /-- Conduct was by nonviolent physical obstruction (rendering ingress/egress impassable or unreasonably difficult or hazardous) (P03, P08, P09). -/
  nonviolentObstruction : Bool := false
  /-- Conduct was a constitutionally protected activity such as speech, protest or assembly (P15). -/
  protectedActivity : Bool := false
  /-- Conduct was reasonable under the circumstances to protect, secure, provide safety to, or prevent illness in a person in the facility (P17). -/
  reasonableProtectiveAction : Bool := false
  /-- Number of prior violations of subdivision (a) by this respondent, for the civil penalty (P13, P14). -/
  priorViolations : Nat := 0
  /-- Number of violations being counted, of the kind in this case (P11). -/
  violationCount : Nat := 1
  deriving DecidableEq, Repr

/-- True if the conduct violates subdivision (a) (P01-P03, P15, P17). Does NOT cover remedies. -/
/- "It is unlawful for any person, except a parent or guardian acting toward his or her minor child,
   to ... intentionally injure, intimidate, interfere with ... any person attempting to enter or exit a facility"
   by a crime-of-violence force/threat/obstruction (1) or by nonviolent physical obstruction (2).
   "This section shall not be construed to impair the right to engage in any constitutionally protected activity"
   and "shall not be construed to restrict ... any actions ... reasonable under the circumstances to protect ...".
   Reading: (e) and (g) are treated as full exclusions. -/
def isViolation (c : Case) : Bool :=
  !c.parentActingTowardMinorChild && c.atFacility && c.intentionalInterference
    && (c.crimeOfViolence || c.nonviolentObstruction)
    && !c.protectedActivity && !c.reasonableProtectiveAction

/-- Statutory damages in cents a private plaintiff may elect in lieu of actual damages: 500000 per violation of (a)(1), 100000 per violation of (a)(2) (P11). 0 if no violation. Does NOT cover punitive damages, fees, or injunction. -/
/- "five thousand dollars ($5,000) per violation of paragraph (1) of subdivision (a), and one thousand
   dollars ($1,000) per violation of paragraph (2)". A crime-of-violence case is paragraph (1); otherwise (2),
   since "nonviolent" means conduct that is not a crime of violence. -/
def statutoryDamagesCents (c : Case) : Nat :=
  if isViolation c then
    (if c.crimeOfViolence then 500000 * c.violationCount else 100000 * c.violationCount)
  else 0

/-- Maximum civil penalty in cents against the respondent in a public-official action, for one violation: (a)(1) 1500000, or 2500000 if second or subsequent; (a)(2) 500000, or 2500000 if second or subsequent (P13, P14). 0 if no violation. -/
/- "The civil penalty for a violation of paragraph (1) of subdivision (a) shall not exceed fifteen thousand
   dollars ($15,000), or twenty-five thousand dollars ($25,000) for a second or subsequent violation."
   "... paragraph (2) ... shall not exceed five thousand dollars ($5,000), or twenty-five thousand dollars
   ($25,000) for a second or subsequent violation."
   Reading: any prior violation of (a) makes this one second or subsequent. -/
def maxCivilPenaltyCents (c : Case) : Nat :=
  if isViolation c then
    (if c.crimeOfViolence then
      (if c.priorViolations > 0 then 2500000 else 1500000)
     else
      (if c.priorViolations > 0 then 2500000 else 500000))
  else 0

#guard isViolation { atFacility := true, intentionalInterference := true, crimeOfViolence := true } == true
#guard isViolation { atFacility := true, intentionalInterference := true, nonviolentObstruction := true } == true
#guard isViolation { atFacility := true, intentionalInterference := true } == false
#guard isViolation { atFacility := true, intentionalInterference := true, nonviolentObstruction := true, parentActingTowardMinorChild := true } == false
#guard isViolation { atFacility := true, intentionalInterference := true, nonviolentObstruction := true, protectedActivity := true } == false
#guard isViolation { atFacility := true, intentionalInterference := true, nonviolentObstruction := true, reasonableProtectiveAction := true } == false
#guard isViolation { intentionalInterference := true, nonviolentObstruction := true } == false
#guard statutoryDamagesCents { atFacility := true, intentionalInterference := true, crimeOfViolence := true } == 500000
#guard statutoryDamagesCents { atFacility := true, intentionalInterference := true, nonviolentObstruction := true, violationCount := 3 } == 300000
#guard statutoryDamagesCents { violationCount := 2 } == 0
#guard maxCivilPenaltyCents { atFacility := true, intentionalInterference := true, crimeOfViolence := true } == 1500000
#guard maxCivilPenaltyCents { atFacility := true, intentionalInterference := true, crimeOfViolence := true, priorViolations := 1 } == 2500000
#guard maxCivilPenaltyCents { atFacility := true, intentionalInterference := true, nonviolentObstruction := true } == 500000
#guard maxCivilPenaltyCents { atFacility := true, intentionalInterference := true, nonviolentObstruction := true, priorViolations := 1 } == 2500000
#guard maxCivilPenaltyCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violent interference at facility (P01 P02): (a)(1)
#guard (isViolation {atFacility := true, intentionalInterference := true, crimeOfViolence := true} == true)

-- nonviolent obstruction at facility (P01 P03): (a)(2)
#guard (isViolation {atFacility := true, intentionalInterference := true, nonviolentObstruction := true} == true)

-- parent toward own minor child (P01): parent exception
#guard (isViolation {parentActingTowardMinorChild := true, atFacility := true, intentionalInterference := true, crimeOfViolence := true} == false)

-- not at facility (P02 P05): must be entering or exiting a facility
#guard (isViolation {atFacility := false, intentionalInterference := true, crimeOfViolence := true} == false)

-- no intentional interference (P02 P03): intentional act required
#guard (isViolation {atFacility := true, intentionalInterference := false, crimeOfViolence := true} == false)

-- no force or obstruction (P02 P03): neither means listed
#guard (isViolation {atFacility := true, intentionalInterference := true} == false)

-- protected activity (P15): constitutionally protected activity not impaired
#guard (isViolation {atFacility := true, intentionalInterference := true, nonviolentObstruction := true, protectedActivity := true} == false)

-- reasonable protective action (P17): reasonable protective actions not restricted
#guard (isViolation {atFacility := true, intentionalInterference := true, nonviolentObstruction := true, reasonableProtectiveAction := true} == false)

-- statutory damages (a)(1) one (P11): $5,000 per (a)(1) violation
#guard (statutoryDamagesCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, violationCount := 1} == 500000)

-- statutory damages (a)(1) three (P11): 3 x $5,000 = $15,000
#guard (statutoryDamagesCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, violationCount := 3} == 1500000)

-- statutory damages (a)(2) one (P11 P12): $1,000 per (a)(2) violation
#guard (statutoryDamagesCents {atFacility := true, intentionalInterference := true, nonviolentObstruction := true, violationCount := 1} == 100000)

-- statutory damages (a)(2) four (P11 P12): 4 x $1,000 = $4,000
#guard (statutoryDamagesCents {atFacility := true, intentionalInterference := true, nonviolentObstruction := true, violationCount := 4} == 400000)

-- statutory damages zero count (P11): per violation, none counted
#guard (statutoryDamagesCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, violationCount := 0} == 0)

-- statutory damages no violation (P01 P11): parent exception, no violation
#guard (statutoryDamagesCents {parentActingTowardMinorChild := true, atFacility := true, intentionalInterference := true, crimeOfViolence := true} == 0)

-- penalty (a)(1) first (P13): not exceed $15,000
#guard (maxCivilPenaltyCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, priorViolations := 0} == 1500000)

-- penalty (a)(1) second (P13): $25,000 for second violation
#guard (maxCivilPenaltyCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, priorViolations := 1} == 2500000)

-- penalty (a)(1) fourth (P13): subsequent violation
#guard (maxCivilPenaltyCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, priorViolations := 3} == 2500000)

-- penalty (a)(2) first (P14): not exceed $5,000
#guard (maxCivilPenaltyCents {atFacility := true, intentionalInterference := true, nonviolentObstruction := true, priorViolations := 0} == 500000)

-- penalty (a)(2) second (P14): $25,000 for second violation
#guard (maxCivilPenaltyCents {atFacility := true, intentionalInterference := true, nonviolentObstruction := true, priorViolations := 1} == 2500000)

-- penalty no violation (P13 P15): protected activity, no violation
#guard (maxCivilPenaltyCents {atFacility := true, intentionalInterference := true, crimeOfViolence := true, protectedActivity := true} == 0)

-- penalty not at facility (P02 P14): no violation
#guard (maxCivilPenaltyCents {intentionalInterference := true, nonviolentObstruction := true, priorViolations := 2} == 0)

end CaliforniaLaw.CIV.S1708_9
