/-!
# Labor Code § 1295

Status: **passed**

## The law

Stats. 1995, Ch. 91, Sec. 105 (SB 975, 1995-96 session). In force from 1996-01-01.

**P01** (a) Sections 1292, 1293, 1294, and 1294.5 shall not apply to any of the following:

**P02** (1) Courses of training in vocational or manual training schools or in state institutions.

**P03** (2) Apprenticeship training provided in an apprenticeship training program established pursuant to Chapter 4 (commencing with Section 3070) of Division 3.

**P04** (3) Work experience education programs conducted pursuant to either or both Section 29007.5 and Article 5.5 (commencing with Section 5985) of Chapter 6 of Division 6 of the Education Code, provided that the work experience coordinator determines that the students have been sufficiently trained in the employment or work otherwise prohibited by these sections, if parental approval is obtained, and the principal or the counselor of the student has determined that the progress of the student toward graduation will not be impaired.

**P05** (b) Section 1294.1 shall not apply to the following persons as provided by Section 570.72 of Title 29 of the Code of Federal Regulations:

**P06** (1) Student-learners in a bona fide vocational agriculture program working in the occupations specified in paragraph (1) of subdivision (a) of Section 1294.1 under a written agreement that provides that the student-learner’s work is incidental to training, intermittent, for short periods of time, and under close supervision of a qualified person, and includes all of the following:

**P07** (A) Safety instructions given by the school and correlated with the student-learners’s on-the-job training.

**P08** (B) A schedule of organized and progressive work processes for the student-learner.

**P09** (C) The name of the student-learner.

**P10** (D) The signature of the employer and a school authority, each of whom must keep copies of the agreement.

**P11** (2) Minors 14 or 15 years of age who hold certificates of completion of either a tractor operation or a machine operation program and who are working in the occupations for which they have been trained.

**P12** These certificates are valid only for the occupations specified in paragraph (1) of subdivision (a) of Section 1294.1.

**P13** Farmers employing minors who have completed this program shall keep a copy of the certificates of completion on file with the minor’s records.

**P14** (3) Minors 14 and 15 years old who hold certificates of completion of either a tractor operation or a machine operation program of the United States Office of Education Vocational Agriculture Training Program and are working in the occupations for which they have been trained.

**P15** These certificates are valid only for the occupations specified in paragraph (1) of subdivision (a) of Section 1294.1.

**P16** Farmers employing minors who have completed this program shall keep a copy of the certificate of completion on file with the minor’s records.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says the exemption applies "as provided by Section 570.72 of Title 29 of the Code of Federal Regulations". That regulation is outside this section. Does it add or narrow any conditions? I ignored it.
- P03 says "14 and 15" and P11 says "14 or 15". I read them the same: age 14 or age 15.
- The "if parental approval is obtained" and the principal or counselor condition in (a)(3): I read all three conditions as applying to work experience programs only, not to (a)(1) or (a)(2).
- A student-learner's agreement is "under a written agreement" with the terms and four contents. I need all of them, and the agreementTermsOk field covers the terms in P06.
- Farmers' duty to keep certificate copies (P13, P16) is not modelled. Does failing to keep a copy remove the exemption? The text does not say.
- Does a person who holds both a state and a USOE certificate need anything extra? I treated either as enough.
- Whether the farmer's failure to keep a copy of the certificate on file (P13, P16) defeats the exemption under (b)(2) or (b)(3); the header has no field for it and no situation tests it.
-/

/-!
## Points a checker marked as unclear or missing

- P14 says '14 and 15 years old'. The code reads this as age 14 or 15, the same as P11, which is the only sensible reading for one person.
- for the certificate paths (P11/P14), the code also requires the occupation to be in 1294.1(a)(1). P12/P15 say the certificates are valid only for those occupations, so this is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1295

/-- A minor's work or training situation (LAB 1295). -/
structure Case where
  /-- P05, P11, P14: the minor's age in whole years. -/
  age : Nat := 16
  /-- P02: the work is a course of training in a vocational or manual training school or state institution. -/
  vocationalOrManualCourse : Bool := false
  /-- P03: the work is apprenticeship training in a program established under Chapter 4 (Section 3070 et seq.) of Division 3. -/
  apprenticeshipProgram : Bool := false
  /-- P04: the work is in a work experience education program under Education Code 29007.5 and/or Article 5.5 of Chapter 6 of Division 6. -/
  workExperienceProgram : Bool := false
  /-- P04: the work experience coordinator determined the students are sufficiently trained in the work. -/
  coordinatorFoundTrained : Bool := false
  /-- P04: parental approval was obtained. -/
  parentalApproval : Bool := false
  /-- P04: the principal or counselor determined the student's progress toward graduation will not be impaired. -/
  graduationNotImpaired : Bool := false
  /-- P06: the work is in the occupations specified in paragraph (1) of subdivision (a) of Section 1294.1 (a separate section; one yes/no). -/
  occupationInSection1294_1a1 : Bool := false
  /-- P06: the minor is a student-learner in a bona fide vocational agriculture program. -/
  studentLearnerBonaFide : Bool := false
  /-- P06: there is a written agreement providing the work is incidental to training, intermittent, for short periods, and under close supervision of a qualified person. -/
  agreementTermsOk : Bool := false
  /-- P07: the agreement includes safety instructions given by the school and correlated with on-the-job training. -/
  agreementHasSafety : Bool := false
  /-- P08: the agreement includes a schedule of organized and progressive work processes. -/
  agreementHasSchedule : Bool := false
  /-- P09: the agreement includes the student-learner's name. -/
  agreementHasName : Bool := false
  /-- P10: the agreement is signed by the employer and a school authority, each keeping a copy. -/
  agreementSignedAndCopied : Bool := false
  /-- P11: the minor holds a certificate of completion of a tractor operation or machine operation program. -/
  hasTractorOrMachineCertificate : Bool := false
  /-- P14: the minor holds a certificate of completion of a tractor or machine operation program of the United States Office of Education Vocational Agriculture Training Program. -/
  hasUSOECertificate : Bool := false
  /-- P11, P14: the minor is working in the occupations for which they were trained. -/
  workingInTrainedOccupation : Bool := false
  deriving DecidableEq, Repr

/-- True if Sections 1292, 1293, 1294 and 1294.5 do not apply (subdivision (a), P01-P04): vocational course, apprenticeship, or a work experience program with all three P04 conditions. -/
/-
  "(a) Sections 1292, 1293, 1294, and 1294.5 shall not apply to any of the following:
  (1) Courses of training in vocational or manual training schools or in state institutions.
  (2) Apprenticeship training ... (3) Work experience education programs ... provided that the
  work experience coordinator determines that the students have been sufficiently trained ...,
  if parental approval is obtained, and the principal or the counselor of the student has
  determined that the progress of the student toward graduation will not be impaired."
  The three provisos attach to item (3) only, and all three must hold.
-/
def exemptFromMainSections (c : Case) : Bool :=
  c.vocationalOrManualCourse || c.apprenticeshipProgram ||
    (c.workExperienceProgram && c.coordinatorFoundTrained && c.parentalApproval && c.graduationNotImpaired)

/-- True if Section 1294.1 does not apply (subdivision (b), P05-P16): a qualifying student-learner agreement, or a minor age 14 or 15 with a state or USOE certificate working in the trained occupation. All paths require the occupation to be one in Section 1294.1(a)(1). -/
/-
  "(b) Section 1294.1 shall not apply to the following persons as provided by Section 570.72 of
  Title 29 of the Code of Federal Regulations: (1) Student-learners ... under a written
  agreement ... and includes all of the following: (A) Safety instructions ... (B) A schedule
  ... (C) The name of the student-learner. (D) The signature of the employer and a school
  authority ... (2) Minors 14 or 15 years of age who hold certificates of completion ...
  (3) Minors 14 and 15 years old who hold certificates ... of the United States Office of
  Education ..."  Certificates valid only for the occupations in 1294.1(a)(1).
  Reading: "14 and 15" in (3) is the same as "14 or 15" in (2).
-/
def exemptFrom1294_1 (c : Case) : Bool :=
  let studentPath : Bool :=
    c.studentLearnerBonaFide && c.agreementTermsOk && c.agreementHasSafety &&
      c.agreementHasSchedule && c.agreementHasName && c.agreementSignedAndCopied
  let certPath : Bool :=
    (c.age == 14 || c.age == 15) && (c.hasTractorOrMachineCertificate || c.hasUSOECertificate) &&
      c.workingInTrainedOccupation
  c.occupationInSection1294_1a1 && (studentPath || certPath)

def fullStudent : Case :=
  { occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementTermsOk := true,
    agreementHasSafety := true, agreementHasSchedule := true, agreementHasName := true,
    agreementSignedAndCopied := true }

def fullWorkExp : Case :=
  { workExperienceProgram := true, coordinatorFoundTrained := true, parentalApproval := true,
    graduationNotImpaired := true }

#guard exemptFromMainSections { vocationalOrManualCourse := true }
#guard exemptFromMainSections { apprenticeshipProgram := true }
#guard exemptFromMainSections fullWorkExp
#guard !exemptFromMainSections { fullWorkExp with coordinatorFoundTrained := false }
#guard !exemptFromMainSections { fullWorkExp with parentalApproval := false }
#guard !exemptFromMainSections { fullWorkExp with graduationNotImpaired := false }
#guard !exemptFromMainSections {}
#guard exemptFrom1294_1 fullStudent
#guard !exemptFrom1294_1 { fullStudent with agreementHasName := false }
#guard !exemptFrom1294_1 { fullStudent with agreementSignedAndCopied := false }
#guard !exemptFrom1294_1 { fullStudent with occupationInSection1294_1a1 := false }
#guard exemptFrom1294_1 { occupationInSection1294_1a1 := true, age := 14, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true }
#guard exemptFrom1294_1 { occupationInSection1294_1a1 := true, age := 15, hasUSOECertificate := true, workingInTrainedOccupation := true }
#guard !exemptFrom1294_1 { occupationInSection1294_1a1 := true, age := 16, hasUSOECertificate := true, workingInTrainedOccupation := true }
#guard !exemptFrom1294_1 { occupationInSection1294_1a1 := true, age := 13, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true }
#guard !exemptFrom1294_1 { occupationInSection1294_1a1 := true, age := 14, hasTractorOrMachineCertificate := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing applies (P01): none of the three (a) categories
#guard (exemptFromMainSections {} == false)

-- vocational course (P01 P02): courses in vocational or manual training schools are excluded
#guard (exemptFromMainSections {vocationalOrManualCourse := true} == true)

-- apprenticeship program (P01 P03): apprenticeship under Chapter 4 is excluded
#guard (exemptFromMainSections {apprenticeshipProgram := true} == true)

-- work experience with all three conditions (P01 P04): all P04 conditions met
#guard (exemptFromMainSections {workExperienceProgram := true, coordinatorFoundTrained := true, parentalApproval := true, graduationNotImpaired := true} == true)

-- work experience without parental approval (P04): parental approval required
#guard (exemptFromMainSections {workExperienceProgram := true, coordinatorFoundTrained := true, graduationNotImpaired := true} == false)

-- work experience without coordinator finding (P04): coordinator must find students sufficiently trained
#guard (exemptFromMainSections {workExperienceProgram := true, parentalApproval := true, graduationNotImpaired := true} == false)

-- work experience without graduation finding (P04): principal or counselor must find graduation not impaired
#guard (exemptFromMainSections {workExperienceProgram := true, coordinatorFoundTrained := true, parentalApproval := true} == false)

-- three conditions but no program (P04): must be a work experience education program
#guard (exemptFromMainSections {coordinatorFoundTrained := true, parentalApproval := true, graduationNotImpaired := true} == false)

-- student-learner full agreement (P05 P06 P07 P08 P09 P10): all agreement elements present
#guard (exemptFrom1294_1 {occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementTermsOk := true, agreementHasSafety := true, agreementHasSchedule := true, agreementHasName := true, agreementSignedAndCopied := true} == true)

-- student-learner aged 17 full agreement (P06): P06 has no age limit
#guard (exemptFrom1294_1 {age := 17, occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementTermsOk := true, agreementHasSafety := true, agreementHasSchedule := true, agreementHasName := true, agreementSignedAndCopied := true} == true)

-- student-learner agreement missing name (P06 P09): agreement must include name
#guard (exemptFrom1294_1 {occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementTermsOk := true, agreementHasSafety := true, agreementHasSchedule := true, agreementSignedAndCopied := true} == false)

-- student-learner agreement missing safety (P06 P07): agreement must include safety instructions
#guard (exemptFrom1294_1 {occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementTermsOk := true, agreementHasSchedule := true, agreementHasName := true, agreementSignedAndCopied := true} == false)

-- student-learner agreement unsigned (P06 P10): signatures required
#guard (exemptFrom1294_1 {occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementTermsOk := true, agreementHasSafety := true, agreementHasSchedule := true, agreementHasName := true} == false)

-- student-learner terms not ok (P06): agreement must provide incidental, intermittent, supervised work
#guard (exemptFrom1294_1 {occupationInSection1294_1a1 := true, studentLearnerBonaFide := true, agreementHasSafety := true, agreementHasSchedule := true, agreementHasName := true, agreementSignedAndCopied := true} == false)

-- student-learner other occupation (P06): must work in 1294.1(a)(1) occupations
#guard (exemptFrom1294_1 {studentLearnerBonaFide := true, agreementTermsOk := true, agreementHasSafety := true, agreementHasSchedule := true, agreementHasName := true, agreementSignedAndCopied := true} == false)

-- age 14 certificate (P11 P12): 14 with certificate in trained occupation
#guard (exemptFrom1294_1 {age := 14, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true, occupationInSection1294_1a1 := true} == true)

-- age 15 certificate (P11): 15 is within 14 or 15
#guard (exemptFrom1294_1 {age := 15, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true, occupationInSection1294_1a1 := true} == true)

-- age 16 certificate (P11): over 15
#guard (exemptFrom1294_1 {age := 16, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true, occupationInSection1294_1a1 := true} == false)

-- age 13 certificate (P11): under 14
#guard (exemptFrom1294_1 {age := 13, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true, occupationInSection1294_1a1 := true} == false)

-- age 14 USOE certificate (P14 P15): USOE certificate path
#guard (exemptFrom1294_1 {age := 14, hasUSOECertificate := true, workingInTrainedOccupation := true, occupationInSection1294_1a1 := true} == true)

-- age 16 USOE certificate (P14): over 15
#guard (exemptFrom1294_1 {age := 16, hasUSOECertificate := true, workingInTrainedOccupation := true, occupationInSection1294_1a1 := true} == false)

-- certificate but not trained occupation (P11): must work in occupation trained for
#guard (exemptFrom1294_1 {age := 14, hasTractorOrMachineCertificate := true, occupationInSection1294_1a1 := true} == false)

-- certificate outside 1294.1(a)(1) (P12): certificates valid only for (a)(1) occupations
#guard (exemptFrom1294_1 {age := 15, hasTractorOrMachineCertificate := true, workingInTrainedOccupation := true} == false)

-- vocational course does not exempt from 1294.1 (P01 P05): subdivision (a) exemptions do not cover 1294.1
#guard (exemptFrom1294_1 {vocationalOrManualCourse := true, apprenticeshipProgram := true, occupationInSection1294_1a1 := true} == false)

end CaliforniaLaw.LAB.S1295
