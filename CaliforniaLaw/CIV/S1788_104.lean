/-!
# Civil Code § 1788.104

Status: **passed**

## The law

Stats. 2022, Ch. 452, Sec. 22 (SB 1498, 2021-22 session). In force from 2023-01-01.

**P01** (a) Not later than 180 days following the operative date of this chapter, the commissioner shall designate a Student Loan Ombudsman to work within the department.

**P02** The Student Loan Ombudsman shall hire additional staff as necessary to implement this section.

**P03** (b) The Student Loan Ombudsman shall receive and review complaints from student loan borrowers.

**P04** (c) Any complaint regarding a student loan servicer licensed or subject to licensing under the Student Loan Servicing Act (Division 12.5 (commencing with Section 28100) of the Financial Code) shall be referred to the appropriate unit within the department.

**P05** This unit may investigate complaints referred by the Student Loan Ombudsman, and from the public,
who may also submit complaints directly to the department.

**P06** (d) Complaints regarding student loans not subject to the Student Loan Servicing Act (Division 12.5 (commencing with Section 28100) of the Financial Code) shall be referred to the Department of Justice.

**P07** The Department of Justice may investigate complaints regarding student loans referred by the Student Loan Ombudsman, and from the public, who may also submit complaints directly to the Department of Justice.

**P08** (e) Complaints regarding any private postsecondary educational institution licensed by the Bureau for Private Postsecondary Education shall be referred to the Bureau for Private Postsecondary Education’s Office of Student Assistance and Relief.

**P09** (f) The Student Loan Ombudsman shall confer with the Department of Justice and the Office of Student Assistance
and Relief regarding the student loan complaints, the proper referral processes for those complaints, and the reporting requirements of the Student Loan Ombudsman under this title.

**P10** (g) The Student Loan Ombudsman has all of the following duties:

**P11** (1) Compiling and analyzing data on the number of student loan borrower complaints received by the Department of Financial Protection and Innovation and referred to the Department of Justice.

**P12** (2) Providing information to the public, agencies, legislators, and others regarding the problems and concerns of student loan borrowers and making recommendations for resolving those problems and concerns.

**P13** (3) Analyzing and monitoring the development and implementation of federal and state laws, rules, regulations, and
policies relating to student loan borrowers.

**P14** (4) Disseminating information concerning the availability of the Department of Financial Protection and Innovation, the Department of Justice, and the Bureau of Private Postsecondary Education to accept complaints from individual student loan borrowers and potential student loan borrowers.

**P15** (5) Requesting and compiling information provided by any student loan servicer if reasonably determined by the Student Loan Ombudsman to be necessary to effectuate the duties described in this subdivision, except if that student loan servicer is a national bank, as defined in Section 25b of Title 12 of the United States Code, and only to the extent that the requirements of this paragraph are preempted with respect to national banks pursuant to Section 25b and following of Title 12 of the United States Code.

**P16** (6) Not later than 18 months after the operative date of this chapter, and not less frequently than once per year thereafter, the Student Loan Ombudsman shall submit a report to the appropriate committees of the Legislature having jurisdiction over higher education and financial institutions.

**P17** The Student Loan Ombudsman shall report on all of the following:

**P18** (A) The implementation of this section.

**P19** (B) The types of complaints received regarding student loan borrowing, student loan repayment and servicing, and how these complaints are resolved.

**P20** (C) Other data and analysis on outstanding student loan issues faced by borrowers.

**P21** (h) Notwithstanding subdivision (l) of Section 1788.100, for purposes of
this chapter, “student loan servicer” includes a state or nonprofit private institution or organization having an agreement with the United States Secretary of Education under the Higher Education Act of 1965 (20 U.S.C.

**P22** Sec. 1078(b)) in connection with its responsibilities as a guaranty agency engaged in default aversion.

**P23** (i) The operation of this chapter is contingent upon the enactment of an appropriation in the annual Budget Act for its purposes.

**P24** (j) This chapter shall become operative on July 1, 2021.
-/

/-!
## Choices made where the text is open

- P23 makes the chapter's operation contingent on an appropriation. I read this as: no appropriation means no referral duty. Is that right, or is it only about the chapter as a whole?
- P24 says the chapter is operative July 1, 2021, but the text is in force from 2023-01-01 and the header has no date. I ignored the date.
- A complaint can fall under more than one of P04, P06 and P08 (for example a servicer and a school). I give each referral independently. Please confirm.
- If a case sets both aboutLicensedServicer and aboutLoanNotUnderServicingAct, both referrals are 1; the header does not say these are exclusive.
- P21 and P22 add guaranty agencies to "student loan servicer". Should that be decided in aboutLicensedServicer by whoever fills the case, or does a guaranty agency count even when not licensed?
- P04 says "licensed or subject to licensing" and P06 says "not subject to the Act". I used the header's two yes/no fields as given.
-/

/-!
## Points a checker marked as unclear or missing

- P23 makes the chapter's operation contingent on an appropriation. The code reads this as no referral duty without an appropriation, which is a plain reading.
- There is no date input, so neither the July 1, 2021 operative date (P24) nor the 180-day and 18-month deadlines (P01, P16) can be tested.
- The P21–P22 expansion of 'student loan servicer' to cover guaranty agencies engaged in default aversion is left to the aboutLicensedServicer input.
-/

namespace CaliforniaLaw.CIV.S1788_104

/-- One complaint received by the Student Loan Ombudsman (P03-P08). -/
structure Case where
  /-- True if an appropriation for this chapter's purposes has been enacted in the annual Budget Act; the chapter's operation is contingent on it (P23). -/
  appropriationEnacted : Bool := true
  /-- True if the complaint concerns a student loan servicer licensed or subject to licensing under the Student Loan Servicing Act (P04). -/
  aboutLicensedServicer : Bool := false
  /-- True if the complaint concerns student loans not subject to the Student Loan Servicing Act (P06). -/
  aboutLoanNotUnderServicingAct : Bool := false
  /-- True if the complaint concerns a private postsecondary educational institution licensed by the Bureau for Private Postsecondary Education (P08). -/
  aboutBppeLicensedInstitution : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the Ombudsman must refer this complaint to the appropriate unit within the Department of Financial Protection and Innovation (P04), else 0. Does NOT cover whether the unit investigates. -/
-- "Any complaint regarding a student loan servicer licensed or subject to licensing under the
-- Student Loan Servicing Act ... shall be referred to the appropriate unit within the department."
-- P23: "The operation of this chapter is contingent upon the enactment of an appropriation";
-- read plainly: no appropriation, no referral duty.
def referToDepartmentUnit (c : Case) : Nat :=
  if c.appropriationEnacted && c.aboutLicensedServicer then 1 else 0

/-- 1 if the complaint must be referred to the Department of Justice (P06), else 0. -/
-- "Complaints regarding student loans not subject to the Student Loan Servicing Act ... shall be
-- referred to the Department of Justice."
def referToDOJ (c : Case) : Nat :=
  if c.appropriationEnacted && c.aboutLoanNotUnderServicingAct then 1 else 0

/-- 1 if the complaint must be referred to the Bureau for Private Postsecondary Education's Office of Student Assistance and Relief (P08), else 0. -/
-- "Complaints regarding any private postsecondary educational institution licensed by the Bureau
-- for Private Postsecondary Education shall be referred to the ... Office of Student Assistance and Relief."
def referToOSAR (c : Case) : Nat :=
  if c.appropriationEnacted && c.aboutBppeLicensedInstitution then 1 else 0

#guard referToDepartmentUnit { aboutLicensedServicer := true } == 1
#guard referToDepartmentUnit { aboutLicensedServicer := true, appropriationEnacted := false } == 0
#guard referToDepartmentUnit {} == 0
#guard referToDOJ { aboutLoanNotUnderServicingAct := true } == 1
#guard referToDOJ { aboutLoanNotUnderServicingAct := true, appropriationEnacted := false } == 0
#guard referToDOJ { aboutLicensedServicer := true } == 0
#guard referToOSAR { aboutBppeLicensedInstitution := true } == 1
#guard referToOSAR { aboutBppeLicensedInstitution := true, appropriationEnacted := false } == 0
#guard referToOSAR {} == 0
#guard referToOSAR { aboutLicensedServicer := true, aboutBppeLicensedInstitution := true } == 1
#guard referToDepartmentUnit { aboutLicensedServicer := true, aboutBppeLicensedInstitution := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- licensed servicer to department (P04): referred to unit within department
#guard (referToDepartmentUnit {aboutLicensedServicer := true} == 1)

-- licensed servicer not to DOJ (P04 P06): DOJ only for loans not under the Act
#guard (referToDOJ {aboutLicensedServicer := true} == 0)

-- licensed servicer not to OSAR (P08): not about BPPE institution
#guard (referToOSAR {aboutLicensedServicer := true} == 0)

-- non-Act loan to DOJ (P06): loans not subject to the Act go to DOJ
#guard (referToDOJ {aboutLoanNotUnderServicingAct := true} == 1)

-- non-Act loan not to department (P04): not about licensed servicer
#guard (referToDepartmentUnit {aboutLoanNotUnderServicingAct := true} == 0)

-- BPPE institution to OSAR (P08): BPPE institution complaints go to OSAR
#guard (referToOSAR {aboutBppeLicensedInstitution := true} == 1)

-- BPPE institution not to DOJ (P06): not about non-Act loans
#guard (referToDOJ {aboutBppeLicensedInstitution := true} == 0)

-- BPPE and licensed servicer: OSAR (P04 P08): each rule applies
#guard (referToOSAR {aboutLicensedServicer := true, aboutBppeLicensedInstitution := true} == 1)

-- BPPE and licensed servicer: department (P04 P08): each rule applies
#guard (referToDepartmentUnit {aboutLicensedServicer := true, aboutBppeLicensedInstitution := true} == 1)

-- no appropriation: department (P23): chapter not operating
#guard (referToDepartmentUnit {appropriationEnacted := false, aboutLicensedServicer := true} == 0)

-- no appropriation: DOJ (P23): chapter not operating
#guard (referToDOJ {appropriationEnacted := false, aboutLoanNotUnderServicingAct := true} == 0)

-- no appropriation: OSAR (P23): chapter not operating
#guard (referToOSAR {appropriationEnacted := false, aboutBppeLicensedInstitution := true} == 0)

-- nothing: department (P04): no category
#guard (referToDepartmentUnit {} == 0)

-- nothing: DOJ (P06): no category
#guard (referToDOJ {} == 0)

-- nothing: OSAR (P08): no category
#guard (referToOSAR {} == 0)

end CaliforniaLaw.CIV.S1788_104
