/-!
# Civil Code § 1788.105

Status: **passed**

## The law

Stats. 2021, Ch. 124, Sec. 6 (AB 938, 2021-22 session). In force from 2022-01-01.

**P01** (a) The commissioner may monitor for risks to consumers in the provision of student loan servicing in this state, including developments in the market for those services, by compiling and analyzing data and other information based on any of the following considerations:

**P02** (1) The likely risks and costs to consumers associated with using or repaying a student loan or with the servicing of a student loan.

**P03** (2) The understanding by consumers of the risks of a student loan or the servicing of a student loan.

**P04** (3) The legal protections applicable to the offering or provision of a student loan or the servicing of a student loan, including the
extent to which the law is likely to adequately protect consumers.

**P05** (4) The rates of growth in the offering or provision of a student loan or the servicing of that loan.

**P06** (5) The extent, if any, to which the risks of a student loan or the servicing of a student loan disproportionately affect traditionally underserved consumers.

**P07** (6) The type, number, and other pertinent characteristics of student loan servicers in this state.

**P08** (b) In conducting any monitoring or assessment authorized by this section, the commissioner may gather information regarding the organization, business conduct, markets, and activities of student loan servicers in this state, except if that student loan servicer is a national bank, as defined in Section 25b of Title 12 of the United
States Code, and only to the extent that the requirements of this paragraph are preempted with respect to national banks pursuant to Section 25b and following of Title 12 of the United States Code.

**P09** The commissioner may enter into contracts to perform the duties required in this section, as necessary.

**P10** (c) In order to gather information described in subdivision (b), the commissioner may do both of the following:

**P11** (1) Gather and compile information from a variety of sources, including consumer complaints, voluntary surveys and voluntary interviews of consumers, surveys and interviews with student loan servicers and service providers, and review of available databases.

**P12** (2) Require persons engaged in student loan servicing and licensed or subject to the licensing requirements of the Student Loan Servicing Act (Division 12.5 (commencing with Section 28100) of the Financial Code) to file, under oath or otherwise, in the form and within a reasonable period of time as the commissioner may prescribe, annual or special reports, or answers in writing to specific questions, as necessary for the commissioner to fulfill the monitoring, assessment, and reporting responsibilities required in this title.

**P13** (d) (1) In addition to any other market monitoring activities deemed necessary by the commissioner, pursuant to subdivision (a), the department may gather and compile information from student loan servicers to assemble data that assesses the total size of the student loan market in this state, the servicing of loans owed by borrowers at
risk of default, the servicing of private student loans owed by borrowers experiencing financial distress, and the servicing of federal student loans for borrowers who seek to repay their loans under an Income Driven Repayment Plan as described in Section 1070 et seq. of Title 20 of the United States Code.

**P14** (2) The commissioner may, on a quarterly basis, develop and publicize metrics based on data collected pursuant to this subdivision, and those metrics may identify each student loan servicer and publish relevant metrics related to performance of student loan servicing by each person.

**P15** In executing the function described in this subdivision, the commissioner may meet and confer with the Student Loan Ombudsman established pursuant to Chapter 4.

**P16** (e) Notwithstanding subdivision (l) of Section 1788.100, for purposes of this chapter, “student loan servicer” includes a state or nonprofit
private institution or organization having an agreement with the United States Secretary of Education under the Higher Education Act of 1965 (20 U.S.C.

**P17** Sec. 1078(b)) in connection with its responsibilities as a guaranty agency engaged in default aversion.

**P18** (f) This chapter shall become operative on July 1, 2021.

**P19** (g) The operation of this chapter is contingent upon the enactment of an appropriation in the annual Budget Act for its purposes.
-/

/-!
## Choices made where the text is open

- P08: "except if ... a national bank ... and only to the extent ... preempted" - I read the exception as applying only when the servicer is a national bank AND the requirement is preempted. A partial preemption is not modelled.
- P16-P17: I applied the guaranty-agency inclusion only while the chapter is operative (on or after July 1, 2021 and with an appropriation). The text could also mean the inclusion applies regardless.
- P12: the section's reports power is tied to (c) and to the information in (b); I did not apply the national-bank exception to it.
- Whether the "appropriation enacted" fact and the date are both needed for operation (P18 and P19) - I require both.
- "Notwithstanding subdivision (l) of Section 1788.100" is not modelled (other section).
- Whether the national-bank preemption carve-out in (b) also limits the report requirement in (c)(2), since (c) is "in order to gather information described in subdivision (b)".
- Whether the guaranty-agency inclusion in (e) depends on the chapter being operative and funded (P18-P19), since it is a definition rather than an action.
-/

/-!
## Points a checker marked as unclear or missing

- The national-bank exception in P08 applies only 'to the extent' preemption applies. The code uses one preempted yes/no fact for this.
- The discretionary powers in P01-P07, P09-P11, P13-P15 (monitoring considerations, contracts, publishing metrics, conferring with the Ombudsman) are not modeled. Only gathering information, requiring reports and the guaranty-agency inclusion are.
-/

namespace CaliforniaLaw.CIV.S1788_105

/-- Facts about one student loan servicer and the commissioner's monitoring. -/
structure Case where
  /-- True if the servicer is a national bank as defined in 12 U.S.C. 25b (P08). -/
  isNationalBank : Bool := false
  /-- True if the requirements of subdivision (b) are preempted as to national banks under 12 U.S.C. 25b and following (P08). Only matters if the servicer is a national bank. -/
  preemptedForNationalBanks : Bool := false
  /-- True if the person engages in student loan servicing and is licensed or subject to licensing under the Student Loan Servicing Act (P12). -/
  licensedOrSubjectToLicensing : Bool := false
  /-- True if the entity is a state or nonprofit private institution or organization with an agreement with the U.S. Secretary of Education under 20 U.S.C. 1078(b) as a guaranty agency engaged in default aversion (P16-P17). -/
  isGuarantyAgencyDefaultAversion : Bool := false
  /-- True if an appropriation for this chapter has been enacted in the annual Budget Act (P19). -/
  appropriationEnacted : Bool := false
  /-- True if the date in question is on or after July 1, 2021, when the chapter became operative (P18). -/
  onOrAfterJuly1_2021 : Bool := false
  deriving DecidableEq, Repr

-- P18: "This chapter shall become operative on July 1, 2021."
-- P19: "The operation of this chapter is contingent upon the enactment of an appropriation in
-- the annual Budget Act for its purposes."
def chapterOperative (c : Case) : Bool :=
  c.onOrAfterJuly1_2021 && c.appropriationEnacted

-- P08: "the commissioner may gather information regarding the organization, business conduct,
-- markets, and activities of student loan servicers in this state, except if that student loan
-- servicer is a national bank ... and only to the extent that the requirements of this paragraph
-- are preempted with respect to national banks"
-- Reading: the exception applies only when national bank AND preempted.
/-- True if the commissioner may gather information about the organization, business conduct, markets and activities of this servicer under subdivision (b) (P08). False if it is a national bank and the requirement is preempted, or if the chapter is not operative or lacks appropriation (P18-P19). Does NOT cover whether the entity counts as a servicer beyond the guaranty agency fact. -/
def mayGatherInformation (c : Case) : Bool :=
  chapterOperative c && !(c.isNationalBank && c.preemptedForNationalBanks)

-- P12: "Require persons engaged in student loan servicing and licensed or subject to the
-- licensing requirements of the Student Loan Servicing Act ... to file ... annual or special reports"
/-- True if the commissioner may require this person to file annual or special reports or written answers under oath or otherwise (P12): the person must be licensed or subject to licensing, and the chapter must be operative with appropriation (P18-P19). Does NOT cover the form or deadline. -/
def mayRequireReports (c : Case) : Bool :=
  chapterOperative c && c.licensedOrSubjectToLicensing

-- P16-P17: "'student loan servicer' includes a state or nonprofit private institution or
-- organization having an agreement with the United States Secretary of Education ... as a
-- guaranty agency engaged in default aversion."
-- Reading: "for purposes of this chapter", so only while the chapter is operative.
/-- True if the entity is treated as a "student loan servicer" for this chapter because of the guaranty agency inclusion (P16-P17). Does NOT cover other entities that are servicers by other definitions. -/
def includedAsServicerByGuarantyRule (c : Case) : Bool :=
  chapterOperative c && c.isGuarantyAgencyDefaultAversion

#guard mayGatherInformation { onOrAfterJuly1_2021 := true, appropriationEnacted := true }
#guard !mayGatherInformation { onOrAfterJuly1_2021 := true, appropriationEnacted := true, isNationalBank := true, preemptedForNationalBanks := true }
#guard mayGatherInformation { onOrAfterJuly1_2021 := true, appropriationEnacted := true, isNationalBank := true, preemptedForNationalBanks := false }
#guard mayGatherInformation { onOrAfterJuly1_2021 := true, appropriationEnacted := true, isNationalBank := false, preemptedForNationalBanks := true }
#guard !mayGatherInformation { onOrAfterJuly1_2021 := true, appropriationEnacted := false }
#guard !mayGatherInformation { onOrAfterJuly1_2021 := false, appropriationEnacted := true }
#guard mayRequireReports { onOrAfterJuly1_2021 := true, appropriationEnacted := true, licensedOrSubjectToLicensing := true }
#guard !mayRequireReports { onOrAfterJuly1_2021 := true, appropriationEnacted := true, licensedOrSubjectToLicensing := false }
#guard !mayRequireReports { onOrAfterJuly1_2021 := true, appropriationEnacted := false, licensedOrSubjectToLicensing := true }
#guard includedAsServicerByGuarantyRule { onOrAfterJuly1_2021 := true, appropriationEnacted := true, isGuarantyAgencyDefaultAversion := true }
#guard !includedAsServicerByGuarantyRule { onOrAfterJuly1_2021 := true, appropriationEnacted := true, isGuarantyAgencyDefaultAversion := false }
#guard !includedAsServicerByGuarantyRule { onOrAfterJuly1_2021 := false, appropriationEnacted := true, isGuarantyAgencyDefaultAversion := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- gather: ordinary servicer, operative, funded (P08 P18 P19): commissioner may gather information
#guard (mayGatherInformation {appropriationEnacted := true, onOrAfterJuly1_2021 := true} == true)

-- gather: national bank, preempted (P08): national bank exception to the extent preempted
#guard (mayGatherInformation {isNationalBank := true, preemptedForNationalBanks := true, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == false)

-- gather: national bank, not preempted (P08): exception only to the extent preempted
#guard (mayGatherInformation {isNationalBank := true, preemptedForNationalBanks := false, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == true)

-- gather: preemption flag but not national bank (P08): exception requires a national bank
#guard (mayGatherInformation {isNationalBank := false, preemptedForNationalBanks := true, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == true)

-- gather: no appropriation (P19): operation contingent on appropriation
#guard (mayGatherInformation {appropriationEnacted := false, onOrAfterJuly1_2021 := true} == false)

-- gather: before July 1 2021 (P18): chapter operative July 1, 2021
#guard (mayGatherInformation {appropriationEnacted := true, onOrAfterJuly1_2021 := false} == false)

-- reports: licensed, operative, funded (P12 P18 P19): may require reports from licensed persons
#guard (mayRequireReports {licensedOrSubjectToLicensing := true, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == true)

-- reports: not licensed (P12): only persons licensed or subject to licensing
#guard (mayRequireReports {licensedOrSubjectToLicensing := false, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == false)

-- reports: no appropriation (P12 P19): operation contingent on appropriation
#guard (mayRequireReports {licensedOrSubjectToLicensing := true, appropriationEnacted := false, onOrAfterJuly1_2021 := true} == false)

-- reports: before operative date (P12 P18): chapter operative July 1, 2021
#guard (mayRequireReports {licensedOrSubjectToLicensing := true, appropriationEnacted := true, onOrAfterJuly1_2021 := false} == false)

-- guaranty agency included (P16 P17): servicer includes guaranty agency engaged in default aversion
#guard (includedAsServicerByGuarantyRule {isGuarantyAgencyDefaultAversion := true, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == true)

-- not a guaranty agency (P16 P17): not within the inclusion
#guard (includedAsServicerByGuarantyRule {isGuarantyAgencyDefaultAversion := false, appropriationEnacted := true, onOrAfterJuly1_2021 := true} == false)

end CaliforniaLaw.CIV.S1788_105
