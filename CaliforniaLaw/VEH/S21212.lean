/-!
# Vehicle Code § 21212

Status: **passed**

## The law

Stats. 2025, Ch. 36, Sec. 2 (AB 544, 2025-26 session). In force from 2026-01-01.

**P01** (a) A person under 18 years of age shall not operate a bicycle, a nonmotorized scooter, or a skateboard, wear in-line or roller skates, or ride upon a bicycle, nonmotorized scooter, or skateboard as a passenger upon a street, bikeway, as defined in Section 890.4 of the Streets and Highways Code, or any other public bicycle path or trail unless they are wearing a properly fitted and fastened bicycle helmet that meets the standards of either the American Society for Testing and Materials (ASTM) or the United States Consumer Product Safety Commission (CPSC), or a standard subsequently established by those entities.

**P02** This requirement also applies to a person who rides upon a bicycle while in a restraining seat that is attached to the bicycle or in a trailer towed by the bicycle.

**P03** (b) A helmet sold or offered for sale for use by an operator or passenger of a bicycle, nonmotorized scooter, skateboard, or in-line or roller skates shall be conspicuously labeled in accordance with the standard described in subdivision (a), which shall constitute the manufacturer’s certification that the helmet conforms to the applicable safety standard.

**P04** (c) A person shall not sell or offer for sale, for use by an operator or passenger of a bicycle, nonmotorized scooter, skateboard, or in-line or roller skates, a helmet that is not of a type meeting requirements established by this section.

**P05** (d) A charge under this section shall be dismissed if the person charged alleges in court, under oath, that the charge against the person is the first charge against that person under this section, unless it is otherwise established in court that the charge is not the first
charge against the person.

**P06** (e) (1) Except as provided in subdivision (d), a violation of this section is an infraction punishable by a fine of not more than twenty-five dollars ($25).

**P07** (2) The parent or legal guardian having control or custody of an unemancipated minor whose conduct violates this section shall be jointly and severally liable with the minor for the amount of the fine imposed pursuant to this subdivision.

**P08** (f) A record of the action shall not be transmitted to the court and a fee shall not be imposed pursuant to Section 40611 for a citation for not wearing a properly fitted and fastened bicycle helmet pursuant to subdivision (a) if the parent or legal guardian of the person described in subdivision (a) delivers proof to the issuing agency within 120 days after the citation was
issued that the person has a helmet meeting the requirements specified in subdivision (a) and the person has completed a local bicycle safety course or, if the violation involved an electric bicycle, a specialized electric bicycle safety course, which may include, but is not limited to, the electric bicycle safety and training program developed by the Department of the California Highway Patrol pursuant to Section 894 of the Streets and Highways Code, or a related safety course, if one is available, as prescribed by authorities in the local jurisdiction.

**P09** (g) Notwithstanding Section 1463 of the Penal Code or any other law, the fines collected for a violation of this section shall be allocated as follows:

**P10** (1) Seventy-two and one-half percent of the amount collected shall be deposited in a special account of the county health department, to be used for bicycle, nonmotorized scooter,
skateboard, and in-line and roller skate safety education and for assisting low-income families in obtaining approved bicycle helmets for persons under 18 years of age, either on a loan or purchase basis.

**P11** The county may contract for the implementation of this program, which, to the extent practicable, shall be operated in conjunction with the child passenger restraint program pursuant to Section 27360.

**P12** (2) Two and one-half percent of the amount collected shall be deposited in the county treasury to be used by the county to administer the program described in paragraph (1).

**P13** (3) If the violation occurred within a city, 25 percent of the amount collected shall be transferred to, and deposited in, the treasury of that city.

**P14** If the violation occurred in an unincorporated area, this 25 percent shall be deposited and used pursuant to paragraph (1).
-/

/-!
## Choices made where the text is open

- Subdivision (f) waives only the court record and the Section 40611 fee. It does not say the fine is cancelled. I followed the header and set the maximum fine to 0 when proof is delivered. A person should confirm.
- "A local bicycle safety course ... if one is available, as prescribed by local authorities": no fact in the header says whether a course was available. If none is available, it is unclear whether (f) can apply.
- "Charge ... is the first charge" under (d): a sworn allegation is rebutted only by what is "otherwise established in court". I treated that as the single fact `establishedNotFirstCharge`.
- "Wear in-line or roller skates" has no "operate" or "ride" wording. I treated wearing skates as covered like the other activities.
- Fine is "not more than $25", so I return the maximum 2500 cents. The actual fine is for the court.
- Percentages in (g): 72.5 + 2.5 + 25 = 100. Rounding of the other shares and of the city share is not stated. I rounded the city share down, per the header.
- Header may be missing a fact: whether the helmet meets "a standard subsequently established" is folded into `helmetMeetsStandard`, and whether the person is an unemancipated minor (P07) is absent. P07 is not modelled.
- Whether cityShareCents should be 0 when the facts show no violation of (a) but a fine amount was entered; left out (all city-share cases use a violating set of facts).
-/

/-!
## Points a checker marked as unclear or missing

- P08 says that when proof is delivered, no record goes to the court and no Section 40611 fee is imposed. It does not expressly waive the P06 fine. The code treats proof as making the maximum fine 0. That is a fair reading, because a citation that never reaches the court cannot lead to a fine.
- In cityShareCents, the 25 percent city share (P13) is rounded down to whole cents. The section says nothing about rounding.
-/

namespace CaliforniaLaw.VEH.S21212

/-- What the person was doing (P01). -/
inductive Activity where
  /-- Operating a bicycle (including electric bicycle). -/
  | bicycleOperator
  /-- Riding on a bicycle as passenger, including in a restraining seat or towed trailer (P02). -/
  | bicyclePassenger
  /-- Operating a nonmotorized scooter. -/
  | scooterOperator
  /-- Riding on a nonmotorized scooter as passenger. -/
  | scooterPassenger
  /-- Operating a skateboard. -/
  | skateboardOperator
  /-- Riding on a skateboard as passenger. -/
  | skateboardPassenger
  /-- Wearing in-line or roller skates. -/
  | skates
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A helmet citation under this section and the later fine split. -/
structure Case where
  /-- The person's age in whole years (P01). -/
  ageYears : Nat := 0
  /-- What the person was doing (P01). -/
  activity : Activity := Activity.other
  /-- It happened upon a street, a bikeway (Streets and Highways Code 890.4), or another public bicycle path or trail (P01). -/
  onCoveredWay : Bool := true
  /-- The person wore a helmet meeting ASTM or CPSC standard (or a later standard by them) (P01). -/
  helmetMeetsStandard : Bool := false
  /-- The helmet was properly fitted (P01). -/
  helmetProperlyFitted : Bool := false
  /-- The helmet was fastened (P01). -/
  helmetFastened : Bool := false
  /-- The person charged alleged in court, under oath, that this is the first charge against them under this section (P05). -/
  allegedFirstChargeUnderOath : Bool := false
  /-- It was otherwise established in court that the charge is not the first charge (P05). -/
  establishedNotFirstCharge : Bool := false
  /-- A parent or legal guardian delivered proof to the issuing agency within 120 days after the citation that the person has a compliant helmet and completed the local safety course (or the e-bike course if the violation involved an electric bicycle) (P08). -/
  proofDeliveredWithin120Days : Bool := false
  /-- Amount of fine actually collected for the violation, in cents (P09). -/
  fineCollectedCents : Nat := 0
  /-- The violation occurred within a city (true) rather than an unincorporated area (P13, P14). -/
  violationInCity : Bool := false
  deriving DecidableEq, Repr

/- Every listed activity (operating, riding as passenger, wearing skates) is covered. -/
def isCoveredActivity (a : Activity) : Bool :=
  match a with
  | Activity.other => false
  | _ => true

/-- The maximum fine in cents that may be imposed on the person for a violation of subdivision (a). 0 if there is no violation (not under 18, not a covered activity or place, or helmet is compliant, fitted and fastened), or if the charge must be dismissed under (d), or the fee/record is waived under (f). Otherwise 2500. Does NOT cover parental joint liability, fees under Section 40611, or sale of helmets (b, c). -/
/- "(a) A person under 18 years of age shall not operate a bicycle, a nonmotorized scooter,
   or a skateboard, wear in-line or roller skates, or ride upon a bicycle, nonmotorized
   scooter, or skateboard as a passenger upon a street, bikeway ... or any other public
   bicycle path or trail unless they are wearing a properly fitted and fastened bicycle
   helmet that meets the standards ..."
   "(d) A charge under this section shall be dismissed if the person charged alleges in
   court, under oath, that the charge against the person is the first charge against that
   person under this section, unless it is otherwise established in court that the charge
   is not the first charge against the person."
   "(e)(1) Except as provided in subdivision (d), a violation of this section is an
   infraction punishable by a fine of not more than twenty-five dollars ($25)."
   "(f) A record of the action shall not be transmitted to the court and a fee shall not be
   imposed ... if the parent or legal guardian ... delivers proof ... within 120 days ..."
   Reading chosen (follows the header): proof under (f) makes the maximum fine 0.
   The helmet must be standard-meeting AND properly fitted AND fastened. -/
def maxFineCents (c : Case) : Nat :=
  let helmetOk := c.helmetMeetsStandard && c.helmetProperlyFitted && c.helmetFastened
  let violation := decide (c.ageYears < 18) && isCoveredActivity c.activity
    && c.onCoveredWay && !helmetOk
  let dismissed := c.allegedFirstChargeUnderOath && !c.establishedNotFirstCharge
  if violation && !dismissed && !c.proofDeliveredWithin120Days then 2500 else 0

/-- The amount in cents of fineCollectedCents transferred to the city treasury: 25 percent, rounded down, if the violation occurred in a city; 0 if in an unincorporated area (where that 25 percent goes to the health department account instead) (P13, P14). Does NOT cover the 72.5 and 2.5 percent shares. -/
/- "(3) If the violation occurred within a city, 25 percent of the amount collected shall be
   transferred to, and deposited in, the treasury of that city. If the violation occurred in
   an unincorporated area, this 25 percent shall be deposited and used pursuant to
   paragraph (1)."
   Rounding down is from the header. -/
def cityShareCents (c : Case) : Nat :=
  if c.violationInCity then c.fineCollectedCents * 25 / 100 else 0

#guard maxFineCents { ageYears := 17, activity := Activity.bicycleOperator } == 2500
#guard maxFineCents { ageYears := 18, activity := Activity.bicycleOperator } == 0
#guard maxFineCents { ageYears := 0, activity := Activity.skates } == 2500
#guard maxFineCents { ageYears := 17, activity := Activity.other } == 0
#guard maxFineCents { ageYears := 17, activity := Activity.bicyclePassenger, onCoveredWay := false } == 0
#guard maxFineCents { ageYears := 17, activity := Activity.scooterOperator, helmetMeetsStandard := true, helmetProperlyFitted := true, helmetFastened := true } == 0
#guard maxFineCents { ageYears := 17, activity := Activity.scooterOperator, helmetMeetsStandard := true, helmetProperlyFitted := true, helmetFastened := false } == 2500
#guard maxFineCents { ageYears := 17, activity := Activity.skateboardPassenger, helmetMeetsStandard := false, helmetProperlyFitted := true, helmetFastened := true } == 2500
#guard maxFineCents { ageYears := 10, activity := Activity.skateboardOperator, allegedFirstChargeUnderOath := true } == 0
#guard maxFineCents { ageYears := 10, activity := Activity.skateboardOperator, allegedFirstChargeUnderOath := true, establishedNotFirstCharge := true } == 2500
#guard maxFineCents { ageYears := 10, activity := Activity.bicycleOperator, establishedNotFirstCharge := true } == 2500
#guard maxFineCents { ageYears := 10, activity := Activity.bicycleOperator, proofDeliveredWithin120Days := true } == 0
#guard cityShareCents { fineCollectedCents := 1000, violationInCity := true } == 250
#guard cityShareCents { fineCollectedCents := 999, violationInCity := true } == 249
#guard cityShareCents { fineCollectedCents := 3, violationInCity := true } == 0
#guard cityShareCents { fineCollectedCents := 1000, violationInCity := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 17, bicycle, no helmet (P01 P06): under 18 without helmet; fine up to $25
#guard (maxFineCents {ageYears := 17, activity := Activity.bicycleOperator} == 2500)

-- 18, bicycle, no helmet (P01): not under 18
#guard (maxFineCents {ageYears := 18, activity := Activity.bicycleOperator} == 0)

-- 19, skateboard, no helmet (P01): not under 18
#guard (maxFineCents {ageYears := 19, activity := Activity.skateboardOperator} == 0)

-- 10, skates, no helmet (P01 P06): in-line or roller skates covered
#guard (maxFineCents {ageYears := 10, activity := Activity.skates} == 2500)

-- 3, bicycle passenger (P01 P02 P06): passengers covered
#guard (maxFineCents {ageYears := 3, activity := Activity.bicyclePassenger} == 2500)

-- 12, scooter operator (P01 P06): nonmotorized scooter covered
#guard (maxFineCents {ageYears := 12, activity := Activity.scooterOperator} == 2500)

-- 12, skateboard passenger (P01 P06): skateboard passenger covered
#guard (maxFineCents {ageYears := 12, activity := Activity.skateboardPassenger} == 2500)

-- other activity (P01): not a covered activity
#guard (maxFineCents {ageYears := 12, activity := Activity.other} == 0)

-- not on covered way (P01): only on street, bikeway, or public path
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, onCoveredWay := false} == 0)

-- compliant helmet (P01): wearing proper helmet
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, helmetMeetsStandard := true, helmetProperlyFitted := true, helmetFastened := true} == 0)

-- helmet not fastened (P01 P06): must be fastened
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, helmetMeetsStandard := true, helmetProperlyFitted := true, helmetFastened := false} == 2500)

-- helmet not fitted (P01 P06): must be properly fitted
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, helmetMeetsStandard := true, helmetProperlyFitted := false, helmetFastened := true} == 2500)

-- helmet not to standard (P01 P06): must meet ASTM/CPSC
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, helmetMeetsStandard := false, helmetProperlyFitted := true, helmetFastened := true} == 2500)

-- first charge under oath (P05 P06): charge dismissed
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, allegedFirstChargeUnderOath := true} == 0)

-- first charge alleged but shown not first (P05 P06): unless established not first
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, allegedFirstChargeUnderOath := true, establishedNotFirstCharge := true} == 2500)

-- not first, no allegation (P05 P06): no dismissal
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, establishedNotFirstCharge := true} == 2500)

-- proof within 120 days (P08): waived under (f)
#guard (maxFineCents {ageYears := 12, activity := Activity.bicycleOperator, proofDeliveredWithin120Days := true} == 0)

-- city share 10000 (P13): 25% of 10000
#guard (cityShareCents {ageYears := 12, activity := Activity.bicycleOperator, fineCollectedCents := 10000, violationInCity := true} == 2500)

-- city share 2500 (P13): 25% of 2500
#guard (cityShareCents {ageYears := 12, activity := Activity.bicycleOperator, fineCollectedCents := 2500, violationInCity := true} == 625)

-- city share 2503 rounds down (P13): 625.75 rounded down
#guard (cityShareCents {ageYears := 12, activity := Activity.bicycleOperator, fineCollectedCents := 2503, violationInCity := true} == 625)

-- city share 2504 (P13): exactly 626
#guard (cityShareCents {ageYears := 12, activity := Activity.bicycleOperator, fineCollectedCents := 2504, violationInCity := true} == 626)

-- city share 3 (P13): 0.75 rounded down
#guard (cityShareCents {ageYears := 12, activity := Activity.bicycleOperator, fineCollectedCents := 3, violationInCity := true} == 0)

-- unincorporated (P14): goes to health account instead
#guard (cityShareCents {ageYears := 12, activity := Activity.bicycleOperator, fineCollectedCents := 10000, violationInCity := false} == 0)

end CaliforniaLaw.VEH.S21212
