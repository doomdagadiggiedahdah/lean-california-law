/-!
# Code of Civil Procedure § 471.5

Status: **passed**

## The law

Stats. 1972, Ch. 73. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** (a) If the complaint is amended, a copy of the amendments shall be filed, or the court may, in its discretion, require the complaint as amended to be filed, and a copy of the amendments or amended complaint must be served upon the defendants affected thereby.

**P02** The defendant shall answer the amendments, or the complaint as amended, within 30 days after service thereof, or such other time as the court may direct, and judgment by default may be entered upon failure to answer, as in other cases.

**P03** For the purposes of this subdivision, “complaint” includes a cross-complaint, and “defendant” includes a person against whom a cross-complaint is filed.

**P04** (b) If the answer is amended, the adverse party has 10 days after service thereof, or such other time as the court may direct, in which to demur to the amended answer.
-/

/-!
## Choices made where the text is open

- P02/P04: "such other time as the court may direct" is taken as replacing the statutory period entirely, whether shorter or longer.
- P02: the 30 days run from service; the header does not model how service is counted (calendar days assumed).
- Court directs 0 days.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not model the filing and service duties in P01, the cross-complaint definitions in P03 (they do not change the day count), or when a default judgment may be entered (P02).
-/

namespace CaliforniaLaw.CCP.S471_5

/-- Which pleading was amended (P01-P04). -/
inductive Amended where
  /-- A complaint or cross-complaint was amended; the affected defendant (or person against whom a cross-complaint is filed) must answer (P01-P03). -/
  | complaint
  /-- An answer was amended; the adverse party may demur (P04). -/
  | answer
  deriving DecidableEq, Repr

/-- Facts about one amended pleading that has been served. -/
structure Case where
  /-- Which pleading was amended (P01, P04). -/
  amended : Amended := Amended.complaint
  /-- Days the court directed instead of the statutory period; none if the court directed no other time (P02, P04). -/
  courtDirectedDays : Option Nat := none
  deriving DecidableEq, Repr

/-- Number of days after service of the amendment within which the affected party must answer (complaint, default 30) or may demur (answer, default 10), or the court-directed number of days if any. Does not cover default judgment consequences or how service is counted. -/
/- "The defendant shall answer the amendments, or the complaint as amended, within 30 days after service
   thereof, or such other time as the court may direct" (P02)
   "If the answer is amended, the adverse party has 10 days after service thereof, or such other time as the
   court may direct, in which to demur to the amended answer." (P04) -/
def responseDays (c : Case) : Nat :=
  match c.courtDirectedDays with
  | some n => n
  | none =>
    match c.amended with
    | Amended.complaint => 30
    | Amended.answer => 10

-- Tests
#guard responseDays {} == 30
#guard responseDays { amended := Amended.answer } == 10
#guard responseDays { courtDirectedDays := some 15 } == 15
#guard responseDays { courtDirectedDays := some 45 } == 45
#guard responseDays { amended := Amended.answer, courtDirectedDays := some 20 } == 20
#guard responseDays { amended := Amended.answer, courtDirectedDays := some 5 } == 5
#guard responseDays { courtDirectedDays := some 30 } == 30
#guard responseDays { amended := Amended.answer, courtDirectedDays := some 10 } == 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default case (P02): complaint, 30 days
#guard (responseDays {} == 30)

-- complaint, no direction (P02): 30 days
#guard (responseDays {amended := Amended.complaint, courtDirectedDays := none} == 30)

-- answer, no direction (P04): 10 days
#guard (responseDays {amended := Amended.answer, courtDirectedDays := none} == 10)

-- complaint, court 45 (P02): other time directed
#guard (responseDays {amended := Amended.complaint, courtDirectedDays := some 45} == 45)

-- complaint, court 29 (P02): court direction
#guard (responseDays {amended := Amended.complaint, courtDirectedDays := some 29} == 29)

-- complaint, court 30 (P02): court direction
#guard (responseDays {amended := Amended.complaint, courtDirectedDays := some 30} == 30)

-- complaint, court 31 (P02): court direction
#guard (responseDays {amended := Amended.complaint, courtDirectedDays := some 31} == 31)

-- complaint, court 10 (P02): court may shorten
#guard (responseDays {amended := Amended.complaint, courtDirectedDays := some 10} == 10)

-- answer, court 5 (P04): court direction
#guard (responseDays {amended := Amended.answer, courtDirectedDays := some 5} == 5)

-- answer, court 9 (P04): court direction
#guard (responseDays {amended := Amended.answer, courtDirectedDays := some 9} == 9)

-- answer, court 10 (P04): court direction
#guard (responseDays {amended := Amended.answer, courtDirectedDays := some 10} == 10)

-- answer, court 11 (P04): court direction
#guard (responseDays {amended := Amended.answer, courtDirectedDays := some 11} == 11)

-- answer, court 30 (P04): court direction, not complaint default
#guard (responseDays {amended := Amended.answer, courtDirectedDays := some 30} == 30)

end CaliforniaLaw.CCP.S471_5
