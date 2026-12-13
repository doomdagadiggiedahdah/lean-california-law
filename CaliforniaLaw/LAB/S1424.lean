/-!
# Labor Code § 1424

Status: **passed**

## The law

Stats. 2022, Ch. 48, Sec. 60 (SB 189, 2021-22 session). In force from 2022-06-30.

**P01** When a certificate of current and valid registration is originally issued or renewed under this part, the Division of Labor Standards Enforcement shall provide related and supplemental information to the registrant regarding business administration and applicable labor laws.

**P02** As of July 1, 2018, employers covered by this part shall provide all covered workers a copy of the Civil Rights Department pamphlet CRD-185,
entitled “Sexual Harassment,” until the sexual violence and harassment prevention training requirement is established pursuant to Section 1429.5.
-/

/-!
## Choices made where the text is open

- P02: "As of July 1, 2018" is read as including July 1, 2018 itself.
- P02: "until the ... requirement is established" is read as ending the duty entirely once the header's flag is true, with no date for when it was established.
- P02: whether workers hired after the first distribution need a copy is not modelled; the rule just counts covered workers.
-/

/-!
## Points a checker marked as unclear or missing

- the model has no fact for whether the certificate is 'current and valid'. It treats every issuance or renewal as triggering P01.
-/

namespace CaliforniaLaw.LAB.S1424

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2025
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What happened to the registrant's certificate of registration (P01). -/
inductive RegistrationEvent where
  /-- A certificate of current and valid registration was originally issued under this part. -/
  | originallyIssued
  /-- The certificate was renewed under this part. -/
  | renewed
  /-- Neither issued nor renewed. -/
  | neither
  deriving DecidableEq, Repr

/-- Facts for LAB 1424. -/
structure Case where
  /-- P01: the registration event. -/
  event : RegistrationEvent := RegistrationEvent.neither
  /-- P02: the employer is covered by this part. -/
  employerCovered : Bool := false
  /-- P02: number of covered workers of that employer who must be given a copy. -/
  coveredWorkers : Nat := 0
  /-- P02: the date on which the question is asked (pamphlet duty runs as of July 1, 2018). -/
  asOfDate : Date := {}
  /-- P02: the sexual violence and harassment prevention training requirement has been established pursuant to Section 1429.5. -/
  trainingRequirementEstablished : Bool := false
  deriving DecidableEq, Repr

/-- P01: 1 if the Division of Labor Standards Enforcement must provide the registrant related and supplemental information on business administration and applicable labor laws (certificate originally issued or renewed); 0 otherwise. -/
/- "When a certificate of current and valid registration is originally issued or renewed under this part, the Division of Labor Standards Enforcement shall provide related and supplemental information to the registrant regarding business administration and applicable labor laws." -/
def divisionMustProvideInfo (c : Case) : Nat :=
  match c.event with
  | RegistrationEvent.originallyIssued => 1
  | RegistrationEvent.renewed => 1
  | RegistrationEvent.neither => 0

/-- P02: number of copies of Civil Rights Department pamphlet CRD-185 "Sexual Harassment" the employer must provide (one per covered worker) as of asOfDate; 0 if the employer is not covered, the date is before July 1, 2018, or the training requirement has been established. Does NOT cover whether copies were already given. -/
/- "As of July 1, 2018, employers covered by this part shall provide all covered workers a copy of the Civil Rights Department pamphlet CRD-185, entitled “Sexual Harassment,” until the sexual violence and harassment prevention training requirement is established pursuant to Section 1429.5."
   July 1, 2018 itself is included. -/
def pamphletCopiesRequired (c : Case) : Nat :=
  let n := c.asOfDate.year * 10000 + c.asOfDate.month * 100 + c.asOfDate.day
  if c.employerCovered && !c.trainingRequirementEstablished && decide (20180701 ≤ n)
  then c.coveredWorkers else 0

#guard divisionMustProvideInfo { event := RegistrationEvent.originallyIssued } == 1
#guard divisionMustProvideInfo { event := RegistrationEvent.renewed } == 1
#guard divisionMustProvideInfo { event := RegistrationEvent.neither } == 0
#guard divisionMustProvideInfo {} == 0
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 5 } == 5
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 5, asOfDate := { year := 2018, month := 7, day := 1 } } == 5
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 5, asOfDate := { year := 2018, month := 6, day := 30 } } == 0
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 5, asOfDate := { year := 2018, month := 7, day := 2 } } == 5
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 5, asOfDate := { year := 2017, month := 12, day := 31 } } == 0
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 5, trainingRequirementEstablished := true } == 0
#guard pamphletCopiesRequired { coveredWorkers := 5 } == 0
#guard pamphletCopiesRequired { employerCovered := true, coveredWorkers := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- original issuance (P01): originally issued
#guard (divisionMustProvideInfo {event := RegistrationEvent.originallyIssued} == 1)

-- renewal (P01): renewed
#guard (divisionMustProvideInfo {event := RegistrationEvent.renewed} == 1)

-- neither (P01): no issuance or renewal
#guard (divisionMustProvideInfo {event := RegistrationEvent.neither} == 0)

-- info duty independent of employer coverage (P01): P01 has no other conditions
#guard (divisionMustProvideInfo {event := RegistrationEvent.renewed, employerCovered := false, trainingRequirementEstablished := true} == 1)

-- covered employer, 10 workers (P02): one copy for each covered worker
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 10, asOfDate := {year := 2025, month := 1, day := 1}} == 10)

-- exactly July 1, 2018 (P02): as of July 1, 2018
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 5, asOfDate := {year := 2018, month := 7, day := 1}} == 5)

-- June 30, 2018 (P02): before duty starts
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 5, asOfDate := {year := 2018, month := 6, day := 30}} == 0)

-- July 2, 2018 (P02): after start
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 5, asOfDate := {year := 2018, month := 7, day := 2}} == 5)

-- early month in later year (P02): 2019 is after July 2018
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 5, asOfDate := {year := 2019, month := 1, day := 1}} == 5)

-- late month in earlier year (P02): 2017 is before July 2018
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 5, asOfDate := {year := 2017, month := 12, day := 31}} == 0)

-- employer not covered (P02): only employers covered by this part
#guard (pamphletCopiesRequired {employerCovered := false, coveredWorkers := 5, asOfDate := {year := 2025, month := 1, day := 1}} == 0)

-- training requirement established (P02): duty runs until training requirement established
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 5, asOfDate := {year := 2025, month := 1, day := 1}, trainingRequirementEstablished := true} == 0)

-- no covered workers (P02): zero workers, zero copies
#guard (pamphletCopiesRequired {employerCovered := true, coveredWorkers := 0, asOfDate := {year := 2025, month := 1, day := 1}} == 0)

-- pamphlet independent of registration event (P02): P02 does not depend on issuance or renewal
#guard (pamphletCopiesRequired {event := RegistrationEvent.neither, employerCovered := true, coveredWorkers := 3, asOfDate := {year := 2025, month := 1, day := 1}} == 3)

end CaliforniaLaw.LAB.S1424
