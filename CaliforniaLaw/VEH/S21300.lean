/-!
# Vehicle Code § 21300

Status: **passed**

## The law

Stats. 2021, Ch. 175, Sec. 1 (AB 974, 2021-22 session). In force from 2022-01-01.

**P01** (a) A person under 18 years of age shall not ride an equestrian animal upon a paved highway unless that person is wearing a properly fitted and fastened helmet that meets the standards of either the American Society for Testing and Materials or the United States Consumer Product Safety Commission, or standards subsequently established by those entities.

**P02** (b) A person riding an equestrian animal upon a paved highway during hours of darkness, as defined in Section 280, shall do one of the following:

**P03** (1) Wear reflective gear or have reflective gear on the equestrian animal that shall be visible from a
distance of 500 feet on the rear and the sides when directly in front of the lawful upper beams of headlamps on a motor vehicle.

**P04** (2) Have a lamp emitting a white light attached to either the person or the equestrian animal that is visible from a distance of 300 feet in front of and from the sides of the equestrian animal.

**P05** (c) Notwithstanding subdivisions (a) and (b), a person is not required to wear a helmet or reflective gear while riding an equestrian animal when participating in a parade or festival, or while crossing a paved highway from an unpaved highway.

**P06** (d) In a civil action, a violation of subdivision (a) or (b)
does not establish negligence as a matter of law or negligence per se for comparative fault purposes, but negligence may be proven as a fact without regard to the violation.

**P07** (e) A charge under this section shall be dismissed when the person charged alleges in court, under oath, that the charge against the person is the first charge against that person under this section, unless it is otherwise established in court that the charge is not the first charge against the person.

**P08** (f) (1) Except as provided in subdivision (e), a violation of this section is an infraction punishable by a fine of not more than twenty-five dollars ($25).

**P09** (2) The parent or legal guardian having control or custody of an
unemancipated minor whose conduct violates this section shall be jointly and severally liable with the minor for the amount of the fine imposed pursuant to this subdivision.
-/

/-!
## Choices made where the text is open

- Subdivision (c) says a person need not wear "a helmet or reflective gear" in a parade, festival or crossing. I read it as removing all of (b), so the white-lamp option needs no separate exemption. Is that right?
- Subdivision (b) applies to riding on a paved highway in darkness. I applied the paved-highway fact to both (a) and (b), as the header does.
- Whether a charge dismissal under (e) applies to a later charge or only to the first is left to the court. I only model the stated condition.
- Section 280 (hours of darkness) and the ASTM and CPSC helmet standards are taken as given in the header facts.
- A rider in a parade or festival, or crossing from an unpaved highway, in darkness with neither reflective gear nor a white lamp: P05 excuses only "a helmet or reflective gear", so whether the lamp alternative of (b) is still required is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P05 excuses 'helmet or reflective gear' only; the code treats the parade/festival/crossing exemption as removing the whole of (b), including the white-lamp alternative. Since (b) requires only one of the two and reflective gear is excused, this is a fair reading.
- P06 civil negligence effect is not modelled.
-/

namespace CaliforniaLaw.VEH.S21300

/-- Facts about one person riding an equestrian animal (VEH 21300). -/
structure Case where
  /-- P01: age of the rider in years. -/
  ageYears : Nat := 18
  /-- P01, P02: the person is riding an equestrian animal on a paved highway. -/
  ridingOnPavedHighway : Bool := true
  /-- P01: wearing a properly fitted and fastened helmet meeting ASTM or CPSC standards (or later standards of those bodies). -/
  wearingCompliantHelmet : Bool := false
  /-- P02: it is hours of darkness as defined in Section 280. -/
  hoursOfDarkness : Bool := false
  /-- P02(1): wearing or having on the animal reflective gear visible from 500 feet on the rear and sides in front of lawful upper beams. -/
  hasReflectiveGear : Bool := false
  /-- P02(2): has a white lamp on person or animal visible from 300 feet in front and from the sides. -/
  hasWhiteLamp : Bool := false
  /-- P05: participating in a parade or festival. -/
  inParadeOrFestival : Bool := false
  /-- P05: crossing a paved highway from an unpaved highway. -/
  crossingFromUnpavedHighway : Bool := false
  /-- P07: the person alleges in court, under oath, that this is the first charge against them under this section. -/
  allegesFirstChargeUnderOath : Bool := false
  /-- P07: it is established in court that the charge is not the first charge. -/
  establishedNotFirstCharge : Bool := false
  /-- P09: the rider is an unemancipated minor with a parent or legal guardian having control or custody. -/
  unemancipatedMinorWithGuardian : Bool := false
  deriving DecidableEq, Repr

/-- Helper. "(c) Notwithstanding subdivisions (a) and (b), a person is not required to wear a helmet or reflective gear while riding an equestrian animal when participating in a parade or festival, or while crossing a paved highway from an unpaved highway."
Plainest reading: the exception removes the whole of (a) and (b), including the lamp alternative (see the open points above). -/
def exempt (c : Case) : Bool := c.inParadeOrFestival || c.crossingFromUnpavedHighway

/-- Helper. "A person under 18 years of age shall not ride an equestrian animal upon a paved highway unless that person is wearing a properly fitted and fastened helmet ..." -/
def helmetViolation (c : Case) : Bool :=
  decide (c.ageYears < 18) && c.ridingOnPavedHighway && !c.wearingCompliantHelmet

/-- Helper. "A person riding an equestrian animal upon a paved highway during hours of darkness ... shall do one of the following: (1) Wear reflective gear ... (2) Have a lamp emitting a white light ..." -/
def darknessViolation (c : Case) : Bool :=
  c.ridingOnPavedHighway && c.hoursOfDarkness && !(c.hasReflectiveGear || c.hasWhiteLamp)

/-- True if the rider violates subdivision (a) (helmet, under 18) or (b) (reflective gear or white lamp in darkness), after the P05 exceptions for parades, festivals and crossing from an unpaved highway. Does NOT cover whether the charge is dismissed or any civil negligence (P06). -/
def violatesSection (c : Case) : Bool :=
  !exempt c && (helmetViolation c || darknessViolation c)

/-- Helper. "A charge under this section shall be dismissed when the person charged alleges in court, under oath, that the charge ... is the first charge ..., unless it is otherwise established in court that the charge is not the first charge." -/
def chargeDismissed (c : Case) : Bool :=
  c.allegesFirstChargeUnderOath && !c.establishedNotFirstCharge

/-- Maximum fine in cents (P07, P08): 2500 if there is a violation and the charge is not dismissed; 0 if no violation or if the charge must be dismissed because the person alleged under oath it is the first charge and it is not established otherwise. Does NOT cover the parent's liability.
"Except as provided in subdivision (e), a violation of this section is an infraction punishable by a fine of not more than twenty-five dollars ($25)." -/
def maxFineCents (c : Case) : Nat :=
  if violatesSection c && !chargeDismissed c then 2500 else 0

/-- True if a parent or legal guardian is jointly and severally liable with the minor for the fine (P09): there is a violation, the charge is not dismissed under P07, and the rider is an unemancipated minor with a parent or guardian having control or custody.
"The parent or legal guardian having control or custody of an unemancipated minor whose conduct violates this section shall be jointly and severally liable with the minor for the amount of the fine imposed" -/
def parentJointlyLiable (c : Case) : Bool :=
  violatesSection c && !chargeDismissed c && c.unemancipatedMinorWithGuardian

#guard violatesSection { ageYears := 17 } = true
#guard violatesSection { ageYears := 18 } = false
#guard violatesSection { ageYears := 17, wearingCompliantHelmet := true } = false
#guard violatesSection { ageYears := 17, inParadeOrFestival := true } = false
#guard violatesSection { ageYears := 17, crossingFromUnpavedHighway := true } = false
#guard violatesSection { hoursOfDarkness := true } = true
#guard violatesSection { hoursOfDarkness := true, hasWhiteLamp := true } = false
#guard violatesSection { hoursOfDarkness := true, hasReflectiveGear := true } = false
#guard violatesSection { ageYears := 17, ridingOnPavedHighway := false } = false
#guard maxFineCents { ageYears := 17 } = 2500
#guard maxFineCents { ageYears := 18 } = 0
#guard maxFineCents { ageYears := 17, allegesFirstChargeUnderOath := true } = 0
#guard maxFineCents { ageYears := 17, allegesFirstChargeUnderOath := true, establishedNotFirstCharge := true } = 2500
#guard parentJointlyLiable { ageYears := 17, unemancipatedMinorWithGuardian := true } = true
#guard parentJointlyLiable { ageYears := 17 } = false
#guard parentJointlyLiable { ageYears := 17, unemancipatedMinorWithGuardian := true, allegesFirstChargeUnderOath := true } = false
#guard parentJointlyLiable { ageYears := 18, unemancipatedMinorWithGuardian := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 17 no helmet (P01): under 18 without helmet
#guard (violatesSection {ageYears := 17} == true)

-- 18 no helmet (P01): not under 18
#guard (violatesSection {ageYears := 18} == false)

-- 19 no helmet (P01): not under 18
#guard (violatesSection {ageYears := 19} == false)

-- 17 with helmet (P01): helmet worn
#guard (violatesSection {ageYears := 17, wearingCompliantHelmet := true} == false)

-- 17 off paved highway (P01): only paved highway
#guard (violatesSection {ageYears := 17, ridingOnPavedHighway := false} == false)

-- adult in darkness no gear (P02): neither option done
#guard (violatesSection {ageYears := 30, hoursOfDarkness := true} == true)

-- adult in darkness reflective (P03): option (1)
#guard (violatesSection {ageYears := 30, hoursOfDarkness := true, hasReflectiveGear := true} == false)

-- adult in darkness lamp (P04): option (2)
#guard (violatesSection {ageYears := 30, hoursOfDarkness := true, hasWhiteLamp := true} == false)

-- minor in parade no helmet daytime (P05): parade exception
#guard (violatesSection {ageYears := 10, inParadeOrFestival := true} == false)

-- minor crossing from unpaved (P05): crossing exception
#guard (violatesSection {ageYears := 12, crossingFromUnpavedHighway := true} == false)

-- minor with helmet in darkness, no gear (P01 P02): violates (b)
#guard (violatesSection {ageYears := 16, wearingCompliantHelmet := true, hoursOfDarkness := true} == true)

-- fine for violation (P08): $25
#guard (maxFineCents {ageYears := 17} == 2500)

-- no violation no fine (P08): no violation
#guard (maxFineCents {ageYears := 18} == 0)

-- first charge alleged (P07): charge dismissed
#guard (maxFineCents {ageYears := 17, allegesFirstChargeUnderOath := true} == 0)

-- first charge alleged but disproved (P07 P08): established not first
#guard (maxFineCents {ageYears := 17, allegesFirstChargeUnderOath := true, establishedNotFirstCharge := true} == 2500)

-- not alleged, established not first (P08): no dismissal
#guard (maxFineCents {ageYears := 40, hoursOfDarkness := true, establishedNotFirstCharge := true} == 2500)

-- parent liable (P09): minor's conduct violates
#guard (parentJointlyLiable {ageYears := 15, unemancipatedMinorWithGuardian := true} == true)

-- parent not liable, dismissed (P07 P09): no fine imposed
#guard (parentJointlyLiable {ageYears := 15, unemancipatedMinorWithGuardian := true, allegesFirstChargeUnderOath := true} == false)

-- parent not liable, no minor flag (P09): not unemancipated minor with guardian
#guard (parentJointlyLiable {ageYears := 15, unemancipatedMinorWithGuardian := false} == false)

-- parent not liable, helmet worn (P09): no violation
#guard (parentJointlyLiable {ageYears := 15, wearingCompliantHelmet := true, unemancipatedMinorWithGuardian := true} == false)

-- parent liable, dismissal claim disproved (P07 P09): not dismissed
#guard (parentJointlyLiable {ageYears := 15, unemancipatedMinorWithGuardian := true, allegesFirstChargeUnderOath := true, establishedNotFirstCharge := true} == true)

end CaliforniaLaw.VEH.S21300
