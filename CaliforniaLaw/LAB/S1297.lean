/-!
# Labor Code § 1297

Status: **passed**

## The law

Stats. 1992, Ch. 1189, Sec. 3 (AB 662, 1991-92 session). In force from 1993-01-01.

**P01** No minor under the age of 16 years shall be employed or permitted to work as a messenger for any telegraph, telephone, or messenger company, or for the United States government or any of its departments while operating a telegraph, telephone, or messenger service, in the distribution, transmission, or delivery of goods or messages in cities of more than 15,000 inhabitants; nor shall any minor under the age of 18 years be employed, permitted, or suffered to engage in such work before 6 o'clock in the morning or after 9 o'clock in the evening.

**P02** Nothing in this section shall apply to any minor employed to deliver newspapers to consumers.
-/

/-!
## Choices made where the text is open

- The 15,000-inhabitant city condition is read as applying to both the under-16 ban and the under-18 hours ban (through "such work"). Please confirm.
- "Before 6 o'clock" and "after 9 o'clock" are read strictly: work at exactly 6:00 a.m. or exactly 9:00 p.m. is allowed.
- The under-16 ban is read as applying at all hours. Please confirm.
- "Messenger for the United States government ... while operating a telegraph, telephone, or messenger service": the header has the case as a single employer value, so no separate check was made.
- Whether the under-18 night rule ("such work") also requires a city of more than 15,000 inhabitants and a listed employer, e.g. a 17-year-old messenger at 10 p.m. in a city of 15,000, or for an "other" employer.
-/

/-!
## Points a checker marked as unclear or missing

- 'such work' in the under-18 hours clause is read to include the city-over-15,000 condition. The 6:00 a.m. and 9:00 p.m. boundaries are treated as allowed. Both are fair readings of 'before' and 'after'.
-/

namespace CaliforniaLaw.LAB.S1297

/-- Who employs the minor. -/
inductive Employer where
  /-- A telegraph, telephone, or messenger company (P01). -/
  | communicationsCompany
  /-- The United States government or a department, while operating a telegraph, telephone, or messenger service (P01). -/
  | usGovernmentService
  /-- Any other employer. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a minor's work as a messenger, under LAB 1297. -/
structure Case where
  /-- Age of the minor in whole years (P01). -/
  age : Nat := 0
  /-- The minor's employer (P01). -/
  employer : Employer := Employer.other
  /-- The work is as a messenger in the distribution, transmission, or delivery of goods or messages (P01). -/
  messengerWork : Bool := false
  /-- Number of inhabitants of the city where the work is done (P01). -/
  cityInhabitants : Nat := 0
  /-- Time of day of the work in question, in minutes after midnight (0 to 1439). 6 a.m. is 360; 9 p.m. is 1260 (P01). -/
  workMinuteOfDay : Nat := 720
  /-- The minor is employed to deliver newspapers to consumers (P02). -/
  newspaperDeliveryToConsumers : Bool := false
  deriving DecidableEq, Repr

-- Helper: the employer is one of the listed kinds.
def listedEmployer (e : Employer) : Bool :=
  match e with
  | Employer.communicationsCompany => true
  | Employer.usGovernmentService => true
  | Employer.other => false

-- Helper. "as a messenger for any telegraph, telephone, or messenger company, or for the
-- United States government ... in the distribution, transmission, or delivery of goods or
-- messages in cities of more than 15,000 inhabitants" and "Nothing in this section shall
-- apply to any minor employed to deliver newspapers to consumers."
def coveredMessengerWork (c : Case) : Bool :=
  c.messengerWork && listedEmployer c.employer && decide (15000 < c.cityInhabitants)
    && !c.newspaperDeliveryToConsumers

/-- True if this section forbids the minor to be employed, permitted or suffered to work in this way: under 16 as such a messenger in a city of over 15,000 inhabitants, or under 18 in such messenger work (in a city of over 15,000) before 6 a.m. or after 9 p.m. Newspaper delivery to consumers is not covered. Does NOT cover other laws. -/
-- "No minor under the age of 16 years shall be employed or permitted to work as a messenger
-- ...; nor shall any minor under the age of 18 years be employed, permitted, or suffered to
-- engage in such work before 6 o'clock in the morning or after 9 o'clock in the evening."
-- Reading: "such work" includes the 15,000-inhabitant city condition. 6:00 and 21:00 exactly are allowed.
def workForbidden (c : Case) : Bool :=
  coveredMessengerWork c &&
    (decide (c.age < 16) ||
      (decide (c.age < 18) && (decide (c.workMinuteOfDay < 360) || decide (1260 < c.workMinuteOfDay))))

#guard workForbidden { age := 15, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15001 } == true
#guard workForbidden { age := 16, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15001 } == false
#guard workForbidden { age := 15, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15000 } == false
#guard workForbidden { age := 17, employer := Employer.usGovernmentService, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 359 } == true
#guard workForbidden { age := 17, employer := Employer.usGovernmentService, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 360 } == false
#guard workForbidden { age := 17, employer := Employer.usGovernmentService, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 1260 } == false
#guard workForbidden { age := 17, employer := Employer.usGovernmentService, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 1261 } == true
#guard workForbidden { age := 18, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 1400 } == false
#guard workForbidden { age := 15, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, newspaperDeliveryToConsumers := true } == false
#guard workForbidden { age := 15, employer := Employer.other, messengerWork := true, cityInhabitants := 20000 } == false
#guard workForbidden { age := 15, employer := Employer.communicationsCompany, messengerWork := false, cityInhabitants := 20000 } == false
#guard workForbidden { age := 17, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15000, workMinuteOfDay := 100 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 15 messenger big city (P01): under 16, city over 15,000
#guard (workForbidden {age := 15, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15001, workMinuteOfDay := 720} == true)

-- age 16 daytime (P01): not under 16, daytime
#guard (workForbidden {age := 16, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15001, workMinuteOfDay := 720} == false)

-- age 15 city exactly 15000 (P01): city not more than 15,000
#guard (workForbidden {age := 15, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 15000, workMinuteOfDay := 720} == false)

-- age 15 US government service (P01): US government service is covered
#guard (workForbidden {age := 15, employer := Employer.usGovernmentService, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 720} == true)

-- age 15 other employer (P01): not a listed employer
#guard (workForbidden {age := 15, employer := Employer.other, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 720} == false)

-- age 15 not messenger work (P01): not messenger work
#guard (workForbidden {age := 15, employer := Employer.communicationsCompany, messengerWork := false, cityInhabitants := 20000, workMinuteOfDay := 720} == false)

-- age 17 at 5:59 am (P01): under 18 before 6 a.m.
#guard (workForbidden {age := 17, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 359} == true)

-- age 17 at 6:00 am (P01): not before 6 a.m.
#guard (workForbidden {age := 17, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 360} == false)

-- age 17 at 9:00 pm (P01): not after 9 p.m.
#guard (workForbidden {age := 17, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 1260} == false)

-- age 17 at 9:01 pm (P01): under 18 after 9 p.m.
#guard (workForbidden {age := 17, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 1261} == true)

-- age 18 at night (P01): not under 18
#guard (workForbidden {age := 18, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 1300} == false)

-- age 16 at 1:40 am (P01): under 18 before 6 a.m.
#guard (workForbidden {age := 16, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 100} == true)

-- age 15 newspaper delivery (P01 P02): newspaper delivery to consumers excepted
#guard (workForbidden {age := 15, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 720, newspaperDeliveryToConsumers := true} == false)

-- age 17 newspaper delivery at night (P01 P02): newspaper delivery to consumers excepted
#guard (workForbidden {age := 17, employer := Employer.communicationsCompany, messengerWork := true, cityInhabitants := 20000, workMinuteOfDay := 300, newspaperDeliveryToConsumers := true} == false)

-- age 15 at night big city (P01): under 16 and at night
#guard (workForbidden {age := 15, employer := Employer.usGovernmentService, messengerWork := true, cityInhabitants := 15001, workMinuteOfDay := 1400} == true)

end CaliforniaLaw.LAB.S1297
