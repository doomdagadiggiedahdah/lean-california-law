/-!
# Vehicle Code § 23520

Status: **passed**

## The law

Stats. 2003, Ch. 149, Sec. 85 (SB 79, 2003-04 session). In force from 2004-01-01.

**P01** (a) Whenever, in any county specified in subdivision (b), a judge of a juvenile court, a juvenile hearing officer, or referee of a juvenile court finds that a person has committed a first violation of Section 23152 or 23153, the person shall be required to participate in and successfully complete an alcohol or drug education program, or both of those programs, as designated by the court.

**P02** The expense of the person’s attendance in the program shall be paid by the person’s parents or guardian so long as the person is under the age of 18
years, and shall be paid by the person thereafter.

**P03** However, in approving the program, each county shall require the program to provide for the payment of the fee for the program in installments by any person who cannot afford to pay the full fee at the commencement of the program and shall require the program to provide for the waiver of the fee for any person who is indigent, as determined by criteria for indigency established by the board of supervisors.

**P04** Whenever it can be done without substantial additional cost, each county shall require that the program be provided for juveniles at a separate location from, or at a different time of day than, alcohol and drug education programs for adults.

**P05** (b) This section applies only in those counties that have one or more alcohol or drug education programs certified by the county alcohol program administrator and approved by the board of supervisors.
-/

/-!
## Choices made where the text is open

- "First violation" is taken as the supplied isFirstViolation fact; the text does not say whether earlier adult or out-of-county violations count.
- Indigent persons get the fee waived even if under 18 (waiver checked before the parents-pay rule); the text does not say explicitly whether parents' indigency or the minor's is meant.
- Whether the program may also be required of someone found a violator when the finder is not a juvenile officer is outside this section; modelled as no requirement.
- Whether a person who is not under 18 but was a minor at the time of the violation or at the start of the program pays personally; age measured at what moment is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- feePayer gives 'waived' for any indigent person. P03 is literally a duty on the county to make programs offer a waiver. Treating that as the person's actual fee outcome is a fair reading.
- ageYears is a single value. A person who turns 18 during the program cannot be represented, though P02 then splits the cost (parents before 18, the person after).
-/

namespace CaliforniaLaw.VEH.S23520

/-- Who pays the program fee. -/
inductive Payer where
  /-- The person pays. -/
  | person
  /-- The parents or guardian pay. -/
  | parentsOrGuardian
  /-- The fee is waived. -/
  | waived
  /-- No program is required, so no fee. -/
  | notApplicable
  deriving DecidableEq, Repr

/-- A juvenile finding under VEH 23520. -/
structure Case where
  /-- The county has at least one alcohol or drug education program certified by the county alcohol program administrator and approved by the board of supervisors (P05). -/
  countyHasApprovedProgram : Bool := true
  /-- The finder is a juvenile court judge, juvenile hearing officer or juvenile court referee (P01). -/
  foundByJuvenileOfficer : Bool := true
  /-- The finding is that the person committed a violation of Vehicle Code 23152 or 23153 (P01). -/
  foundViolation23152or23153 : Bool := true
  /-- It is the person's first violation of 23152 or 23153 (P01). -/
  isFirstViolation : Bool := true
  /-- The person's age in whole years (P02). -/
  ageYears : Nat := 16
  /-- The person is indigent under criteria set by the board of supervisors (P03). -/
  isIndigent : Bool := false
  /-- The person cannot afford the full fee at the start of the program (P03). -/
  cannotAffordFullFee : Bool := false
  deriving DecidableEq, Repr

-- "Whenever, in any county specified in subdivision (b), a judge of a juvenile court, a juvenile hearing officer, or referee of a juvenile court
-- finds that a person has committed a first violation of Section 23152 or 23153, the person shall be required to participate in and
-- successfully complete an alcohol or drug education program ..."
-- "(b) This section applies only in those counties that have one or more alcohol or drug education programs certified ... and approved ..."
/-- Whether the person must participate in and complete an alcohol or drug education program (P01, P05). Does NOT cover which program or the separate-location rule. -/
def mustCompleteProgram (c : Case) : Bool :=
  c.countyHasApprovedProgram && c.foundByJuvenileOfficer && c.foundViolation23152or23153 && c.isFirstViolation

-- "The expense ... shall be paid by the person's parents or guardian so long as the person is under the age of 18 years, and shall be paid by the person thereafter."
-- "... shall require the program to provide for the waiver of the fee for any person who is indigent ..."
-- Installments (cannotAffordFullFee) do not change who pays.
/-- Who bears the program fee (P02, P03): waived if indigent; otherwise parents or guardian if under 18, else the person; notApplicable if no program is required. Does NOT cover installment plans. -/
def feePayer (c : Case) : Payer :=
  if !mustCompleteProgram c then Payer.notApplicable
  else if c.isIndigent then Payer.waived
  else if c.ageYears < 18 then Payer.parentsOrGuardian
  else Payer.person

#guard mustCompleteProgram {} == true
#guard mustCompleteProgram { countyHasApprovedProgram := false } == false
#guard mustCompleteProgram { foundByJuvenileOfficer := false } == false
#guard mustCompleteProgram { foundViolation23152or23153 := false } == false
#guard mustCompleteProgram { isFirstViolation := false } == false
#guard feePayer { ageYears := 17 } == Payer.parentsOrGuardian
#guard feePayer { ageYears := 18 } == Payer.person
#guard feePayer { ageYears := 19 } == Payer.person
#guard feePayer { ageYears := 17, isIndigent := true } == Payer.waived
#guard feePayer { ageYears := 18, isIndigent := true } == Payer.waived
#guard feePayer { isFirstViolation := false, isIndigent := true } == Payer.notApplicable
#guard feePayer { ageYears := 16, cannotAffordFullFee := true } == Payer.parentsOrGuardian

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first violation, approved county (P01 P05): all conditions met
#guard (mustCompleteProgram {} == true)

-- county without approved program (P05): section applies only in counties with a certified, approved program
#guard (mustCompleteProgram {countyHasApprovedProgram := false} == false)

-- not found by juvenile officer (P01): finding must be by juvenile court judge, hearing officer or referee
#guard (mustCompleteProgram {foundByJuvenileOfficer := false} == false)

-- no 23152/23153 violation (P01): requires a violation of 23152 or 23153
#guard (mustCompleteProgram {foundViolation23152or23153 := false} == false)

-- second violation (P01): only a first violation
#guard (mustCompleteProgram {isFirstViolation := false} == false)

-- age 17 pays via parents (P02): under 18, parents or guardian pay
#guard (feePayer {ageYears := 17} == Payer.parentsOrGuardian)

-- age 18 pays self (P02): not under 18, person pays
#guard (feePayer {ageYears := 18} == Payer.person)

-- age 19 pays self (P02): over 18, person pays
#guard (feePayer {ageYears := 19} == Payer.person)

-- age 16 indigent (P02 P03): fee waived for indigent person
#guard (feePayer {ageYears := 16, isIndigent := true} == Payer.waived)

-- age 20 indigent (P03): fee waived for indigent person
#guard (feePayer {ageYears := 20, isIndigent := true} == Payer.waived)

-- cannot afford full fee, age 18 (P02 P03): installments only; person still pays
#guard (feePayer {ageYears := 18, cannotAffordFullFee := true} == Payer.person)

-- cannot afford full fee, age 15 (P02 P03): installments only; parents still pay
#guard (feePayer {ageYears := 15, cannotAffordFullFee := true} == Payer.parentsOrGuardian)

-- fee where county not covered (P05): no program required
#guard (feePayer {countyHasApprovedProgram := false, ageYears := 17} == Payer.notApplicable)

-- fee for second violation, indigent (P01): no program required, so no fee
#guard (feePayer {isFirstViolation := false, isIndigent := true} == Payer.notApplicable)

-- required regardless of age 20 (P01): P01 has no age condition
#guard (mustCompleteProgram {ageYears := 20} == true)

end CaliforniaLaw.VEH.S23520
