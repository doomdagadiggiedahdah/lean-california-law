/-!
# Vehicle Code § 23224

Status: **passed**

## The law

Stats. 2019, Ch. 505, Sec. 14 (SB 485, 2019-20 session). In force from 2020-01-01.

**P01** (a) No person under 21 years of age shall knowingly drive any motor vehicle carrying any alcoholic beverage, unless the person is accompanied by a parent, responsible adult relative, any other adult designated by the parent, or legal guardian for the purpose of transportation of an alcoholic beverage, or is employed by a licensee under the Alcoholic Beverage Control Act (Division 9 (commencing with Section 23000) of the Business and Professions Code), and is driving the motor vehicle during regular hours and in the course of the person’s employment.

**P02** If the driver was unaccompanied, they shall have a complete defense if they were following, in a timely manner, the reasonable instructions of a parent, legal guardian, responsible adult relative, or adult designee relating to disposition of
the alcoholic beverage.

**P03** (b) No passenger in any motor vehicle who is under 21 years of age shall knowingly possess or have under that person’s control any alcoholic beverage, unless the passenger is accompanied by a parent, legal guardian, responsible adult relative, any other adult designated by the parent, or legal guardian for the purpose of transportation of an alcoholic beverage, or is employed by a licensee under the Alcoholic Beverage Control Act (Division 9 (commencing with Section 23000) of the Business and Professions Code), and possession or control is during regular hours and in the course of the passenger’s employment.

**P04** If the passenger was unaccompanied, they shall have a complete defense if they were following, in a timely manner, the reasonable instructions of a parent, legal guardian, responsible adult relative or adult designee relating to disposition of the alcoholic beverage.

**P05** (c) If the vehicle used in any violation of subdivision (a) or (b) is registered to an offender who is under 21 years of age, the vehicle may be impounded at the owner’s expense for not less than one day nor more than 30 days for each violation.

**P06** (d) Any person convicted for a violation of subdivision (a) or (b) is guilty of a misdemeanor and shall be punished upon conviction by a fine of not more than one thousand dollars ($1,000) or by imprisonment in the county jail for not more than six months, or by both that fine and imprisonment.
-/

/-!
## Choices made where the text is open

- P01/P03: does "during regular hours and in the course of the person's employment" qualify only the employed-by-licensee exception, or also the accompanied-by-adult exception? I read it as employment only.
- P05: "may be impounded" is discretionary; the model only says whether impound is permitted, not whether it happens.
- The complete defense (P02/P04) is applied whenever the person was not accompanied, including an employee outside regular hours.
-/

/-!
## Points a checker marked as unclear or missing

- Whether 'during regular hours and in the course of employment' qualifies only the employment exception. The code attaches it to employment only, the natural reading.
- If someone qualified is present but not 'for the purpose of transportation', 'unaccompanied' for the P02 defense may still be false. The single accompaniedByQualifiedAdult flag cannot express that.
- P06 penalties (fine up to $1,000, up to 6 months jail, or both) and the 1-30 day impound length are not modeled as outputs.
-/

namespace CaliforniaLaw.VEH.S23224

/-- Whether the person was the driver or a passenger (P01, P03). -/
inductive Role where
  /-- Driver of the motor vehicle (subdivision (a), P01). -/
  | driver
  /-- Passenger in the motor vehicle (subdivision (b), P03). -/
  | passenger
  deriving DecidableEq, Repr

/-- One person under scrutiny in a motor vehicle with alcohol. -/
structure Case where
  /-- Driver or passenger (P01, P03). -/
  role : Role := Role.driver
  /-- The person's age in whole years (P01, P03). -/
  ageYears : Nat := 20
  /-- The motor vehicle was carrying an alcoholic beverage (driver, P01) or the person possessed or controlled one in the vehicle (passenger, P03). -/
  alcoholPresent : Bool := false
  /-- The person acted knowingly: knowingly drove carrying alcohol, or knowingly possessed or controlled it (P01, P03). -/
  knowing : Bool := true
  /-- The person was accompanied by a parent, legal guardian, responsible adult relative, or other adult designated by the parent or legal guardian, for the purpose of transportation of the alcoholic beverage (P01, P03). -/
  accompaniedByQualifiedAdult : Bool := false
  /-- The person is employed by a licensee under the Alcoholic Beverage Control Act (P01, P03). -/
  employedByAbcLicensee : Bool := false
  /-- The driving (or the possession or control) was during regular hours and in the course of the person's employment (P01, P03). -/
  duringRegularHoursInCourseOfEmployment : Bool := false
  /-- The person was following, in a timely manner, the reasonable instructions of a parent, legal guardian, responsible adult relative, or adult designee about disposition of the alcoholic beverage (P02, P04). It is a defense only when the person was unaccompanied. -/
  followingDispositionInstructionsInTime : Bool := false
  /-- The vehicle used in the violation is registered to the offender (P05). -/
  vehicleRegisteredToOffender : Bool := false
  deriving DecidableEq, Repr

/- P01/P03: "unless the person is accompanied by a parent, ... or is employed by a licensee ...,
   and is driving the motor vehicle during regular hours and in the course of the person's
   employment." Plain reading: the "regular hours and in the course of employment" condition
   attaches only to the employment exception, not to the accompanied exception (flagged). -/
def isExempt (c : Case) : Bool :=
  c.accompaniedByQualifiedAdult ||
  (c.employedByAbcLicensee && c.duringRegularHoursInCourseOfEmployment)

/- P02/P04: "If the driver was unaccompanied, they shall have a complete defense if they were
   following, in a timely manner, the reasonable instructions ...". -/
def hasDefense (c : Case) : Bool :=
  !c.accompaniedByQualifiedAdult && c.followingDispositionInstructionsInTime

/- P01: "No person under 21 years of age shall knowingly drive any motor vehicle carrying any
   alcoholic beverage, unless ..."; P03: same for a passenger who "knowingly possess[es] or
   [has] under that person's control any alcoholic beverage". -/
/-- True if the person commits the offense of subdivision (a) (driver) or (b) (passenger), after considering the exceptions and the complete defense (P01-P04). Does NOT cover conviction, punishment, or impound. -/
def commitsOffense (c : Case) : Bool :=
  decide (c.ageYears < 21) && c.alcoholPresent && c.knowing &&
  !isExempt c && !hasDefense c

/- P05: "If the vehicle used in any violation of subdivision (a) or (b) is registered to an
   offender who is under 21 years of age, the vehicle may be impounded". -/
/-- True if the vehicle may be impounded at the owner's expense under P05: the person committed the offense, is under 21, and the vehicle is registered to that offender. The allowed length (1 to 30 days per violation) is fixed by the section; this does NOT cover fines or jail (P06). -/
def mayImpoundVehicle (c : Case) : Bool :=
  commitsOffense c && decide (c.ageYears < 21) && c.vehicleRegisteredToOffender

#guard commitsOffense { alcoholPresent := true } = true
#guard commitsOffense { alcoholPresent := true, ageYears := 21 } = false
#guard commitsOffense { alcoholPresent := true, ageYears := 20 } = true
#guard commitsOffense { alcoholPresent := false } = false
#guard commitsOffense { alcoholPresent := true, knowing := false } = false
#guard commitsOffense { alcoholPresent := true, accompaniedByQualifiedAdult := true } = false
#guard commitsOffense { alcoholPresent := true, employedByAbcLicensee := true, duringRegularHoursInCourseOfEmployment := true } = false
#guard commitsOffense { alcoholPresent := true, employedByAbcLicensee := true } = true
#guard commitsOffense { alcoholPresent := true, followingDispositionInstructionsInTime := true } = false
#guard commitsOffense { role := Role.passenger, alcoholPresent := true } = true
#guard commitsOffense { role := Role.passenger, alcoholPresent := true, followingDispositionInstructionsInTime := true } = false
#guard mayImpoundVehicle { alcoholPresent := true, vehicleRegisteredToOffender := true } = true
#guard mayImpoundVehicle { alcoholPresent := true } = false
#guard mayImpoundVehicle { alcoholPresent := true, ageYears := 21, vehicleRegisteredToOffender := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver 20 with alcohol (P01): under 21, knowingly, no exception
#guard (commitsOffense { role := Role.driver, ageYears := 20, alcoholPresent := true } == true)

-- driver exactly 21 (P01): not under 21
#guard (commitsOffense { role := Role.driver, ageYears := 21, alcoholPresent := true } == false)

-- driver 22 (P01): not under 21
#guard (commitsOffense { role := Role.driver, ageYears := 22, alcoholPresent := true } == false)

-- no alcohol (P01): not carrying alcohol
#guard (commitsOffense { role := Role.driver, ageYears := 18, alcoholPresent := false } == false)

-- not knowing (P01): must be knowingly
#guard (commitsOffense { role := Role.driver, ageYears := 18, alcoholPresent := true, knowing := false } == false)

-- driver accompanied (P01): accompanied exception
#guard (commitsOffense { role := Role.driver, ageYears := 18, alcoholPresent := true, accompaniedByQualifiedAdult := true } == false)

-- driver employed during hours (P01): employment exception
#guard (commitsOffense { role := Role.driver, ageYears := 19, alcoholPresent := true, employedByAbcLicensee := true, duringRegularHoursInCourseOfEmployment := true } == false)

-- driver employed outside hours (P01): both employment and regular hours required
#guard (commitsOffense { role := Role.driver, ageYears := 19, alcoholPresent := true, employedByAbcLicensee := true, duringRegularHoursInCourseOfEmployment := false } == true)

-- in hours but not ABC employee (P01): employment by licensee required
#guard (commitsOffense { role := Role.driver, ageYears := 19, alcoholPresent := true, employedByAbcLicensee := false, duringRegularHoursInCourseOfEmployment := true } == true)

-- driver following disposal instructions (P02): complete defense when unaccompanied
#guard (commitsOffense { role := Role.driver, ageYears := 17, alcoholPresent := true, followingDispositionInstructionsInTime := true } == false)

-- passenger 20 with alcohol (P03): under 21 passenger possession
#guard (commitsOffense { role := Role.passenger, ageYears := 20, alcoholPresent := true } == true)

-- passenger 21 (P03): not under 21
#guard (commitsOffense { role := Role.passenger, ageYears := 21, alcoholPresent := true } == false)

-- passenger accompanied (P03): accompanied exception
#guard (commitsOffense { role := Role.passenger, ageYears := 16, alcoholPresent := true, accompaniedByQualifiedAdult := true } == false)

-- passenger following instructions (P04): complete defense
#guard (commitsOffense { role := Role.passenger, ageYears := 16, alcoholPresent := true, followingDispositionInstructionsInTime := true } == false)

-- passenger employed during hours (P03): employment exception
#guard (commitsOffense { role := Role.passenger, ageYears := 20, alcoholPresent := true, employedByAbcLicensee := true, duringRegularHoursInCourseOfEmployment := true } == false)

-- impound driver owner (P05): violation, vehicle registered to under-21 offender
#guard (mayImpoundVehicle { role := Role.driver, ageYears := 20, alcoholPresent := true, vehicleRegisteredToOffender := true } == true)

-- impound not registered to offender (P05): must be registered to offender
#guard (mayImpoundVehicle { role := Role.driver, ageYears := 20, alcoholPresent := true, vehicleRegisteredToOffender := false } == false)

-- impound age 21 (P05): no violation
#guard (mayImpoundVehicle { role := Role.driver, ageYears := 21, alcoholPresent := true, vehicleRegisteredToOffender := true } == false)

-- impound with employment exception (P01 P05): no violation
#guard (mayImpoundVehicle { role := Role.driver, ageYears := 20, alcoholPresent := true, employedByAbcLicensee := true, duringRegularHoursInCourseOfEmployment := true, vehicleRegisteredToOffender := true } == false)

-- impound passenger owner (P03 P05): violation of (b), registered to offender under 21
#guard (mayImpoundVehicle { role := Role.passenger, ageYears := 19, alcoholPresent := true, vehicleRegisteredToOffender := true } == true)

-- impound with defense (P02 P05): complete defense, no violation
#guard (mayImpoundVehicle { role := Role.driver, ageYears := 18, alcoholPresent := true, followingDispositionInstructionsInTime := true, vehicleRegisteredToOffender := true } == false)

end CaliforniaLaw.VEH.S23224
