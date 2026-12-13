/-!
# Civil Code § 1714.9

Status: **passed**

## The law

Stats. 2001, Ch. 140, Sec. 2 (SB 448, 2001-02 session). In force from 2002-01-01.

**P01** (a) Notwithstanding statutory or decisional law to the contrary, any person is responsible not only for the results of that person’s willful acts causing injury to a peace officer, firefighter, or any emergency medical personnel employed by a public entity, but also for any injury occasioned to that person by the want of ordinary care or skill in the management of the person’s property or person, in any of the following situations:

**P02** (1) Where the conduct causing the injury
occurs after the person knows or should have known of the presence of the peace officer, firefighter, or emergency medical personnel.

**P03** (2) Where the conduct causing injury violates a statute, ordinance, or regulation, and the conduct causing injury was itself not the event that precipitated either the response or presence of the peace officer, firefighter, or emergency medical personnel.

**P04** (3) Where the conduct causing the injury was intended to injure the peace officer, firefighter, or emergency medical personnel.

**P05** (4) Where the conduct causing the injury is arson as defined in Section 451 of the Penal Code.

**P06** (b) This section does not preclude the reduction of an award of damages because of the comparative fault of the peace officer, firefighter, or
emergency medical personnel in causing the injury.

**P07** (c) The employer of a firefighter, peace officer or emergency medical personnel may be subrogated to the rights granted by this section to the extent of the worker’s compensation benefits, and other liabilities of the employer, including all salary, wage, pension, or other emolument paid to the employee or the employee’s dependents.

**P08** (d) The liability imposed by this section shall not apply to an employer of a peace officer, firefighter, or emergency medical personnel.

**P09** (e) This section is not intended to change or modify the common law independent cause exception to the firefighter’s rule as set forth in Donohue v.

**P10** San Francisco Housing Authority (1993) 16 Cal.App.4th 658.
-/

/-!
## Choices made where the text is open

- Liability for willful acts is not modelled (the header function covers only want of ordinary care). Situations (3) intent to injure and (4) arson are willful in nature yet are listed as situations for negligence; I required lackOfOrdinaryCare in all four as the header describes.
- In (2), "and the conduct ... was itself not the event that precipitated" is read as an extra requirement on (2) only, not on the other situations.
- The Donohue independent cause exception (e) may preserve liability in cases not caught by (1) to (4); it is not modelled. A person may decide whether it needs a field.
- "Employed by a public entity" is a single header field (injuredIsCoveredResponder); I did not check it applies to all three kinds of responder or only to emergency medical personnel.
- Whether "employed by a public entity" in P01 qualifies only emergency medical personnel or also peace officers and firefighters (the header folds this into one flag).
-/

/-!
## Points a checker marked as unclear or missing

- P08 bars 'an employer of a peace officer, firefighter, or emergency medical personnel'. The code reads this as the injured responder's employer, which is a fair reading.
- willful-act liability (first clause of P01), comparative fault (P06), subrogation (P07) and the Donohue exception (P09-P10) are not modelled. The docstring says so.
-/

namespace CaliforniaLaw.CIV.S1714_9

/-- Facts about an injury to a peace officer, firefighter or emergency medical personnel (CIV 1714.9). -/
structure Case where
  /-- The injured person is a peace officer, firefighter, or emergency medical personnel employed by a public entity (P01). -/
  injuredIsCoveredResponder : Bool := true
  /-- The defendant is the employer of the injured responder (P08). -/
  defendantIsEmployer : Bool := false
  /-- The injury came from the defendant's want of ordinary care or skill in managing property or person (P01); false if willful or no fault. -/
  lackOfOrdinaryCare : Bool := false
  /-- The injury-causing conduct occurred after the defendant knew or should have known the responder was present (P02). -/
  conductAfterKnowingOfPresence : Bool := false
  /-- The conduct violated a statute, ordinance or regulation (P03). -/
  conductViolatedLaw : Bool := false
  /-- The conduct was itself the event that precipitated the responder's response or presence (P03). -/
  conductPrecipitatedResponse : Bool := false
  /-- The conduct was intended to injure the responder (P04). -/
  conductIntendedToInjure : Bool := false
  /-- The conduct was arson as defined in Penal Code 451 (P05). -/
  conductIsArson : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendant is responsible under subdivision (a) for injury caused by want of ordinary care (in one of the four situations, and not barred because the defendant is the responder's employer). Does NOT cover comparative fault reduction (b), employer subrogation (c), or the Donohue common-law exception (e). -/
/- (a) "any person is responsible not only for the results of that person's willful acts causing
   injury to a peace officer, firefighter, or any emergency medical personnel employed by a public
   entity, but also for any injury occasioned to that person by the want of ordinary care or skill
   in the management of the person's property or person, in any of the following situations:
   (1) Where the conduct causing the injury occurs after the person knows or should have known of
   the presence of the peace officer, firefighter, or emergency medical personnel.
   (2) Where the conduct causing injury violates a statute, ordinance, or regulation, and the conduct
   causing injury was itself not the event that precipitated either the response or presence ...
   (3) Where the conduct causing the injury was intended to injure ...
   (4) Where the conduct causing the injury is arson as defined in Section 451 of the Penal Code."
   (d) "The liability imposed by this section shall not apply to an employer of a peace officer,
   firefighter, or emergency medical personnel."
   In (2) both parts must hold (violation AND not the precipitating event). The four situations
   are alternatives. -/
def liableForNegligence (c : Case) : Bool :=
  c.injuredIsCoveredResponder && !c.defendantIsEmployer && c.lackOfOrdinaryCare &&
  (c.conductAfterKnowingOfPresence ||
   (c.conductViolatedLaw && !c.conductPrecipitatedResponse) ||
   c.conductIntendedToInjure || c.conductIsArson)

/- Tests -/
def negC : Case := { lackOfOrdinaryCare := true }

#guard liableForNegligence negC = false
#guard liableForNegligence { negC with conductAfterKnowingOfPresence := true } = true
#guard liableForNegligence { negC with conductViolatedLaw := true } = true
#guard liableForNegligence { negC with conductViolatedLaw := true, conductPrecipitatedResponse := true } = false
#guard liableForNegligence { negC with conductPrecipitatedResponse := true } = false
#guard liableForNegligence { negC with conductIntendedToInjure := true } = true
#guard liableForNegligence { negC with conductIsArson := true } = true
#guard liableForNegligence { negC with conductIsArson := true, defendantIsEmployer := true } = false
#guard liableForNegligence { negC with conductIsArson := true, injuredIsCoveredResponder := false } = false
#guard liableForNegligence { negC with conductIsArson := true, lackOfOrdinaryCare := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- negligence after knowing of presence (P01 P02): situation (1)
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductAfterKnowingOfPresence := true} == true)

-- negligence, no situation (P01): none of the four situations
#guard (liableForNegligence {lackOfOrdinaryCare := true} == false)

-- violates law, not precipitating (P01 P03): situation (2)
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductViolatedLaw := true} == true)

-- violates law, precipitated response (P01 P03): conduct was the precipitating event
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductViolatedLaw := true, conductPrecipitatedResponse := true} == false)

-- precipitated but after knowing presence (P02 P03): situation (1) applies anyway
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductViolatedLaw := true, conductPrecipitatedResponse := true, conductAfterKnowingOfPresence := true} == true)

-- not violating law, not precipitating (P03): situation (2) needs a violation
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductPrecipitatedResponse := false, conductViolatedLaw := false} == false)

-- intended to injure (P01 P04): situation (3)
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductIntendedToInjure := true} == true)

-- arson (P01 P05): situation (4)
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductIsArson := true} == true)

-- employer defendant (P02 P08): liability does not apply to employer
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductAfterKnowingOfPresence := true, defendantIsEmployer := true} == false)

-- employer, arson (P05 P08): employer excluded
#guard (liableForNegligence {lackOfOrdinaryCare := true, conductIsArson := true, defendantIsEmployer := true} == false)

-- no want of ordinary care (P01): no negligence
#guard (liableForNegligence {lackOfOrdinaryCare := false, conductAfterKnowingOfPresence := true} == false)

-- not covered responder (P01): section covers only those responders
#guard (liableForNegligence {injuredIsCoveredResponder := false, lackOfOrdinaryCare := true, conductAfterKnowingOfPresence := true} == false)

end CaliforniaLaw.CIV.S1714_9
