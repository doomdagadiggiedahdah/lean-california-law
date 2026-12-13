/-!
# Code of Civil Procedure § 116.240

Status: **passed**

## The law

Stats. 2005, Ch. 618, Sec. 4 (AB 1459, 2005-06 session). In force from 2006-01-01.

**P01** (a) With the consent of the parties who appear at the hearing, the court may order a case to be heard by a temporary judge who is a member of the State Bar, and who has been sworn and empowered to act until final determination of the case.

**P02** (b) Prior to serving as a temporary judge in small claims court, on and after July 1, 2006, and at least every three years thereafter, each temporary judge shall take the course of study offered by the courts on ethics and substantive
law under rules adopted by the Judicial Council.

**P03** The course shall include, but not be limited to, state and federal consumer laws, landlord-tenant law along with any applicable county specific rent deposit law, the state and federal Fair Debt Collection Practices Acts, the federal Truth in Lending Act, the federal Fair Credit Billing Act, the federal Electronic Fund Transfer Act, tort law, and contract law, including defenses to contracts and defenses to debts.

**P04** On substantive law, the courts may receive assistance from the Department of Consumer Affairs, to the extent that the department is fiscally able to provide that assistance.
-/

/-!
## Choices made where the text is open

- P02: "prior to serving" read as the course date strictly earlier than the service date; a course finished on the service day itself is not counted.
- P02: "at least every three years" read as the service date being at most three years (inclusive) after the latest course date.
- P02: the course may have been taken before July 1, 2006; only the service date is tested against that date.
- P02: it is unclear whether the three-year rule applies to a judge who serves continuously, or per case; modelled per case from the header facts.
- P02: "small claims court" service by a judge who started before July 1, 2006 is treated as needing no course until a later service date.
- Course completed on the same day as service: whether that counts as "prior to serving".
- Course completed exactly three years (to the day) before service: whether "at least every three years" is satisfied.
- Whether "every three years thereafter" is measured from the last course or from July 1, 2006.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'Prior to serving ..., on and after July 1, 2006': the code reads 'on and after July 1, 2006' as modifying the service date. So a course completed before 2006-07-01 counts if it is within 3 years before service (e.g., a course on 2006-06-01 for service on 2006-07-01). Another reading would require the course itself to be taken on or after 2006-07-01.
- 'Prior to serving' is coded as strictly before the service date, so a course completed the same day does not count. This is a fair but strict reading.
- 'at least every three years thereafter' is coded as 'some course within the 3 years before service (exactly 3 years allowed)'. A lapse that is cured by retaking the course before serving is therefore treated as compliant.
- P01 makes the court's order discretionary ('may'). mayHear returns whether the order is permitted, not whether it is required, which is consistent with the words.
- P03 lists required course subjects. The Case cannot represent a completed course that left some of them out; every listed date is assumed to be a compliant course.
-/

namespace CaliforniaLaw.CCP.S116_240

/-- A calendar date. -/
structure Date where
  year : Nat := 2006
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a proposed temporary judge in a small claims case. Source: CCP 116.240. -/
structure Case where
  /-- All parties who appear at the hearing consent to the temporary judge. P01 -/
  allAppearingPartiesConsent : Bool := false
  /-- The temporary judge is a member of the State Bar. P01 -/
  isStateBarMember : Bool := false
  /-- The temporary judge has been sworn and empowered to act until final determination. P01 -/
  sworn : Bool := false
  /-- Date the judge would begin serving in the small claims case. P02 -/
  serviceDate : Date := {}
  /-- Dates on which the judge completed the court-offered ethics and substantive law course (with required subjects). P02, P03 -/
  courseCompletionDates : List Date := []
  deriving DecidableEq, Repr

/-- Sortable number for a date (year, month, day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- (b) "Prior to serving as a temporary judge in small claims court, on and after July 1, 2006, and at least every three years thereafter, each temporary judge shall take the course"
   Service before 2006-07-01 needs no course. Otherwise some course date must be strictly before the service date and
   the service date must be no more than three years after it (exactly three years allowed). -/
def courseOk (c : Case) : Bool :=
  decide (dateKey c.serviceDate < 20060701)
    || c.courseCompletionDates.any (fun d =>
        decide (dateKey d < dateKey c.serviceDate)
          && decide (dateKey c.serviceDate ≤ dateKey d + 30000))

/-- Whether the court may order the case heard by this temporary judge: consent, State Bar membership, sworn, and, for service on or after July 1, 2006, having taken the course before serving and within the preceding three years. Does NOT cover the content of the course. -/
/- (a) "With the consent of the parties who appear at the hearing, the court may order a case to be heard by a temporary judge who is a member of the State Bar, and who has been sworn and empowered to act until final determination of the case." -/
def mayHear (c : Case) : Bool :=
  c.allAppearingPartiesConsent && c.isStateBarMember && c.sworn && courseOk c

def okBase : Case :=
  { allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true }

#guard mayHear okBase == true
#guard mayHear { okBase with serviceDate := { year := 2006, month := 6, day := 30 } } == true
#guard mayHear { okBase with serviceDate := { year := 2006, month := 7, day := 1 } } == false
def withCourse (y m d : Nat) : Case :=
  { okBase with serviceDate := { year := 2006, month := 7, day := 1 }, courseCompletionDates := [{ year := y, month := m, day := d }] }

#guard mayHear (withCourse 2006 6 1) == true
#guard mayHear (withCourse 2003 7 1) == true
#guard mayHear (withCourse 2003 6 30) == false
#guard mayHear (withCourse 2006 7 1) == false
#guard mayHear { okBase with allAppearingPartiesConsent := false } == false
#guard mayHear { okBase with isStateBarMember := false } == false
#guard mayHear { okBase with sworn := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- before July 2006 no course (P01 P02): course duty starts July 1, 2006
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2006, month := 6, day := 30}} == true)

-- on July 1 2006 no course (P02): on and after July 1, 2006 course required
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2006, month := 7, day := 1}} == false)

-- July 2 2006 no course (P02): course required
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2006, month := 7, day := 2}} == false)

-- July 1 2006 course a month earlier (P01 P02): course taken prior to serving, recent
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2006, month := 7, day := 1}, courseCompletionDates := [{year := 2006, month := 6, day := 1}]} == true)

-- recent course 2010 (P01 P02): course two years before serving
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2010, month := 1, day := 1}, courseCompletionDates := [{year := 2008, month := 1, day := 1}]} == true)

-- stale course (P02): more than three years since course
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2010, month := 1, day := 1}, courseCompletionDates := [{year := 2006, month := 6, day := 1}]} == false)

-- course only after service (P02): must be taken prior to serving
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2010, month := 1, day := 1}, courseCompletionDates := [{year := 2010, month := 2, day := 1}]} == false)

-- old and recent course (P02): recent course within three years
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := true, serviceDate := {year := 2010, month := 6, day := 1}, courseCompletionDates := [{year := 2001, month := 1, day := 1}, {year := 2009, month := 1, day := 1}]} == true)

-- no consent (P01): consent of appearing parties required
#guard (mayHear {allAppearingPartiesConsent := false, isStateBarMember := true, sworn := true, serviceDate := {year := 2010, month := 1, day := 1}, courseCompletionDates := [{year := 2009, month := 1, day := 1}]} == false)

-- not State Bar (P01): must be State Bar member
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := false, sworn := true, serviceDate := {year := 2010, month := 1, day := 1}, courseCompletionDates := [{year := 2009, month := 1, day := 1}]} == false)

-- not sworn (P01): must be sworn and empowered
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := true, sworn := false, serviceDate := {year := 2010, month := 1, day := 1}, courseCompletionDates := [{year := 2009, month := 1, day := 1}]} == false)

-- pre-2006 no consent (P01): consent needed regardless of date
#guard (mayHear {allAppearingPartiesConsent := false, isStateBarMember := true, sworn := true, serviceDate := {year := 2006, month := 1, day := 1}} == false)

-- pre-2006 not bar member (P01): bar membership needed regardless of date
#guard (mayHear {allAppearingPartiesConsent := true, isStateBarMember := false, sworn := true, serviceDate := {year := 2006, month := 1, day := 1}} == false)

-- default (P01): no consent
#guard (mayHear {} == false)

end CaliforniaLaw.CCP.S116_240
