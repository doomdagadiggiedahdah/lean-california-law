/-!
# Labor Code § 208

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Every employee who is discharged shall be paid at the place of discharge, and every employee who quits shall be paid at the office or agency of the employer in the county where the employee has been performing labor.

**P02** All payments shall be made in the manner provided by law.
-/

/-!
## Choices made where the text is open

- If an employee quits and the employer has no office or agency in the labor county, the section gives no place; the model returns notSpecified. A person should decide whether some other place applies.
- "Discharged" is taken to be the plain case; whether a layoff or end of a seasonal job counts as discharge is not decided here.
- P02 ("manner provided by law") points to other law that is not in this section, so it is not modelled.
- An employee who quits when the employer has no office or agency in the county where the employee worked: the section does not say where payment is made.
-/

/-!
## Points a checker marked as unclear or missing

- When an employee quits and the employer has no office or agency in the county of labor, the section does not say where to pay. The code returns notSpecified, which is a fair reading.
- Only discharge and quitting are modeled. Other separations, such as layoff, and P02 ('manner provided by law') are outside the facts.
-/

namespace CaliforniaLaw.LAB.S208

/-- How the employment ended (P01). -/
inductive Separation where
  /-- Employee was discharged (P01). -/
  | discharged
  /-- Employee quit (P01). -/
  | quit
  deriving DecidableEq, Repr

/-- Where final wages must be paid (P01). -/
inductive PayPlace where
  /-- At the place of discharge. -/
  | placeOfDischarge
  /-- At the employer's office or agency in the county where the employee performed labor. -/
  | officeInLaborCounty
  /-- The section does not fix a place (no such office or agency exists). -/
  | notSpecified
  deriving DecidableEq, Repr

/-- Facts about a separated employee (Labor Code 208). -/
structure Case where
  /-- Whether the employee was discharged or quit (P01). -/
  separation : Separation := Separation.discharged
  /-- The employer has an office or agency in the county where the employee performed labor (P01). -/
  employerHasOfficeInLaborCounty : Bool := true
  deriving DecidableEq, Repr

/-- The place where the employee must be paid final wages. Does NOT cover timing or manner of payment. -/
-- "Every employee who is discharged shall be paid at the place of discharge, and every
-- employee who quits shall be paid at the office or agency of the employer in the county
-- where the employee has been performing labor."
def requiredPayPlace (c : Case) : PayPlace :=
  match c.separation with
  | Separation.discharged => PayPlace.placeOfDischarge
  | Separation.quit =>
    if c.employerHasOfficeInLaborCounty then PayPlace.officeInLaborCounty
    else PayPlace.notSpecified

#guard requiredPayPlace ({} : Case) = PayPlace.placeOfDischarge
#guard requiredPayPlace ({ separation := Separation.discharged, employerHasOfficeInLaborCounty := false } : Case) = PayPlace.placeOfDischarge
#guard requiredPayPlace ({ separation := Separation.quit } : Case) = PayPlace.officeInLaborCounty
#guard requiredPayPlace ({ separation := Separation.quit, employerHasOfficeInLaborCounty := false } : Case) = PayPlace.notSpecified
#guard requiredPayPlace ({ separation := Separation.quit, employerHasOfficeInLaborCounty := true } : Case) != PayPlace.placeOfDischarge
#guard requiredPayPlace ({ separation := Separation.discharged, employerHasOfficeInLaborCounty := true } : Case) != PayPlace.officeInLaborCounty
#guard requiredPayPlace ({ separation := Separation.quit, employerHasOfficeInLaborCounty := false } : Case) != PayPlace.officeInLaborCounty
#guard requiredPayPlace ({ separation := Separation.discharged } : Case) != PayPlace.notSpecified

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- discharged, office exists (P01): discharged employees paid at place of discharge
#guard (requiredPayPlace {separation := Separation.discharged, employerHasOfficeInLaborCounty := true} == PayPlace.placeOfDischarge)

-- discharged, no office (P01): office irrelevant for discharge
#guard (requiredPayPlace {separation := Separation.discharged, employerHasOfficeInLaborCounty := false} == PayPlace.placeOfDischarge)

-- quit, office exists (P01): quitting employee paid at the office in the county of labor
#guard (requiredPayPlace {separation := Separation.quit, employerHasOfficeInLaborCounty := true} == PayPlace.officeInLaborCounty)

-- defaults (P01): default is discharged
#guard (requiredPayPlace {} == PayPlace.placeOfDischarge)

-- quit via decide (P01): default has office
#guard (decide (requiredPayPlace {separation := Separation.quit} = PayPlace.officeInLaborCounty))

-- quit not place of discharge (P01): quit is paid at office
#guard (!(requiredPayPlace {separation := Separation.quit} == PayPlace.placeOfDischarge))

-- discharged not office (P01): discharge paid at place of discharge
#guard (!(requiredPayPlace {separation := Separation.discharged} == PayPlace.officeInLaborCounty))

-- discharged not unspecified (P01): the section fixes the place
#guard (!(requiredPayPlace {separation := Separation.discharged} == PayPlace.notSpecified))

-- quit with office not unspecified (P01): office exists
#guard (!(requiredPayPlace {separation := Separation.quit, employerHasOfficeInLaborCounty := true} == PayPlace.notSpecified))

-- discharged no office not unspecified (P01): place of discharge always exists
#guard (!(requiredPayPlace {separation := Separation.discharged, employerHasOfficeInLaborCounty := false} == PayPlace.notSpecified))

-- discharge result independent of office (P01): both place of discharge
#guard (requiredPayPlace {separation := Separation.discharged, employerHasOfficeInLaborCounty := false} == requiredPayPlace {})

-- quit and discharge differ (P01): different places
#guard (!(requiredPayPlace {separation := Separation.quit} == requiredPayPlace {separation := Separation.discharged}))

end CaliforniaLaw.LAB.S208
