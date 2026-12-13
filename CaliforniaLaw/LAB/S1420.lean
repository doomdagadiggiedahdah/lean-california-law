/-!
# Labor Code § 1420

Status: **passed**

## The law

Stats. 2024, Ch. 394, Sec. 1 (AB 2364, 2023-24 session). In force from 2025-01-01.

**P01** For purposes of this part:

**P02** (a) “Commissioner” means the Labor Commissioner of the Division of Labor Standards Enforcement of the department.

**P03** (b) (1) “Covered worker” means a janitor, including any individual predominantly working, whether as an employee, independent contractor, or franchisee, as a janitor, as that term is defined in the Service Contract Act Directory of Occupations maintained by the United States Department of Labor.

**P04** (2) “Covered worker” does not include any individual whose work duties are predominantly final cleanup of debris, grounds, and buildings near the completion of a construction, alteration, demolition,
installation, or repair work project, including, but not limited to, street cleaners.

**P05** (c) “Current and valid registration” means an active registration pursuant to this part that is not expired or revoked.

**P06** (d) “Department” means the Department of Industrial Relations.

**P07** (e) “Director” means the Director of Industrial Relations.

**P08** (f) “Division” means the Division of Labor Standards Enforcement.

**P09** (g) (1) “Employer” means any person or entity that employs at least one covered worker or otherwise engages by contract, subcontract, or franchise agreement for the provision of janitorial services by one or more covered workers.

**P10** The term “employer” includes the term “covered
successor employer,” but does not include an entity that is the recipient of the janitorial services.

**P11** (2) “Covered successor employer” means an employer who meets one or more of the following criteria:

**P12** (A) Uses substantially the same equipment, supervisors, and workforce to offer substantially the same services to substantially the same clients as a predecessor employer, unless the employer maintains the same workforce pursuant to Chapter 4.5 (commencing with Section 1060) of Part 3.

**P13** In addition, an employer who has operated with a current and valid registration for at least the preceding three years shall not be considered a covered successor employer for using substantially the same equipment, supervisors, and workforce to substantially the same clients, if all of the following apply:

**P14** (i) The individuals in the
workforce were not referred or supplied for employment by the predecessor employer to the successor employer.

**P15** (ii) The successor employer has not had any interest in, or connection with, the operation, ownership, management, or control of the business of the predecessor employer within the preceding three years.

**P16** (B) Shares in the ownership, management, control of the workforce, or interrelations of business operations with the predecessor employer.

**P17** (C) Is an immediate family member of any owner, partner, officer, licensee, or director of the predecessor employer or of any person who had a financial interest in the predecessor employer. “Immediate family member” means a spouse, parent, sibling, son, daughter, uncle, aunt, niece, nephew, grandparent, grandson, granddaughter, mother-in-law, father-in-law,
brother-in-law, sister-in-law, or cousin.

**P18** (h) “Production rates” means the average number of square feet the employee cleaned each hour during their shift, calculated by dividing the cleanable square footage of the property cleaned by the total hours worked to clean that square footage.

**P19** (i) “Shift” means designated hours of work by an employee, with a designated beginning time and quitting time.

**P20** (j) “Square footage” means a unit of area equal to a square one foot long on each side.

**P21** (k) “Supervisor” has the same meaning as in subdivision (t) of Section 12926 of the Government Code.
-/

/-!
## Choices made where the text is open

- P13: the three-year registered-employer exception is worded "for using substantially the same equipment, supervisors, and workforce", so I applied it only to criterion (A), not to (B) shared ownership or (C) family. Confirm.
- P11 and P09: a "covered successor employer" is "an employer who meets" the criteria, but "employer" includes successors. I treated a successor as meeting the criteria alone, without also needing to employ a covered worker. Confirm.
- P10: I applied the recipient-of-services exclusion to successors too, so a recipient is never an employer. Confirm.
- P12: "substantially the same" equipment, supervisors, workforce, services and clients is a judgment for a court; the header gives it as one yes/no fact.
- P03: whether someone is a janitor under the US Department of Labor directory is taken as the header's yes/no fact.
- P12 to P15: "maintains the same workforce pursuant to Chapter 4.5" and "interest in, or connection with" are taken as yes/no facts from the header.
- isEmployer when the business does not itself employ or engage a covered worker but meets a covered-successor criterion: P10 says "employer" includes "covered successor employer", but P11 defines that term as "an employer who meets" the criteria, so it is unclear whether successor status alone makes it an employer.
- isEmployer for a recipient of janitorial services that also meets a covered-successor criterion: the inclusion of covered successors and the exclusion of recipients in P10 conflict.
-/

/-!
## Points a checker marked as unclear or missing

- P11 defines a covered successor employer as 'an employer who meets' (A)/(B)/(C), but isEmployer counts any covered successor as an employer even with no covered worker employed or engaged (e.g. isEmployer {familyOfPredecessorOwner := true} == true). The definition is circular (P10 says employer includes covered successor employer), and the code openly chose to break the circle this way.
- P09 asks whether the business employs or engages a covered worker, but that is a separate Bool (employsOrEngagesCoveredWorker) with no link to isCoveredWorker. So the P04 construction-cleanup exclusion never flows into employer status; the caller has to apply it.
- P17's closed list of immediate family members (which leaves out, e.g., son-in-law and stepchild) is folded into one Bool, familyOfPredecessorOwner, so the code cannot check the list.
-/

namespace CaliforniaLaw.LAB.S1420

/-- Facts about one worker and one business under Labor Code 1420 definitions. -/
structure Case where
  /-- P03: the individual predominantly works as a janitor (as defined in the US Dept of Labor Service Contract Act Directory of Occupations), whether as employee, independent contractor, or franchisee. -/
  predominantlyJanitor : Bool := false
  /-- P04: the individual's duties are predominantly final cleanup of debris, grounds, and buildings near completion of a construction, alteration, demolition, installation, or repair project (including street cleaners). -/
  predominantlyFinalConstructionCleanup : Bool := false
  /-- P09: the business employs at least one covered worker or engages by contract, subcontract, or franchise agreement for janitorial services by covered workers. -/
  employsOrEngagesCoveredWorker : Bool := false
  /-- P10: the business is only the recipient of the janitorial services. -/
  isRecipientOfServices : Bool := false
  /-- P12: the employer uses substantially the same equipment, supervisors, and workforce to offer substantially the same services to substantially the same clients as a predecessor employer. -/
  sameEquipmentSupervisorsWorkforceAsPredecessor : Bool := false
  /-- P12: the employer maintains the same workforce pursuant to Chapter 4.5 (Section 1060) of Part 3. -/
  maintainsWorkforceUnderChapter4_5 : Bool := false
  /-- P13: the employer has operated with a current and valid registration for at least the preceding three years. -/
  registeredThreeYears : Bool := false
  /-- P14: the workforce individuals were referred or supplied for employment by the predecessor to the successor. -/
  workforceReferredByPredecessor : Bool := false
  /-- P15: the successor has had any interest in or connection with the predecessor's operation, ownership, management, or control within the preceding three years. -/
  connectionToPredecessorWithinThreeYears : Bool := false
  /-- P16: shares in ownership, management, control of the workforce, or interrelations of business operations with the predecessor. -/
  sharesOwnershipOrControlWithPredecessor : Bool := false
  /-- P17: is an immediate family member (spouse, parent, sibling, son, daughter, uncle, aunt, niece, nephew, grandparent, grandchild, in-law parent or sibling, or cousin) of an owner, partner, officer, licensee, or director of the predecessor, or of a person with a financial interest in it. -/
  familyOfPredecessorOwner : Bool := false
  deriving DecidableEq, Repr

/-- True if the individual is a "covered worker" under P03-P04. -/
/- "“Covered worker” means a janitor, including any individual predominantly working, whether as an employee, independent contractor, or franchisee, as a janitor ... “Covered worker” does not include any individual whose work duties are predominantly final cleanup of debris, grounds, and buildings near the completion of a construction, alteration, demolition, installation, or repair work project" -/
def isCoveredWorker (c : Case) : Bool :=
  c.predominantlyJanitor && !c.predominantlyFinalConstructionCleanup

/-- True if the business is a "covered successor employer" under P11-P17 (including the three-year registered-employer exception in P13-P15). -/
/- "“Covered successor employer” means an employer who meets one or more of the following criteria: (A) Uses substantially the same equipment, supervisors, and workforce ... as a predecessor employer, unless the employer maintains the same workforce pursuant to Chapter 4.5 ... an employer who has operated with a current and valid registration for at least the preceding three years shall not be considered a covered successor employer for using substantially the same equipment, supervisors, and workforce to substantially the same clients, if all of the following apply: (i) ... not referred or supplied ... (ii) ... not had any interest in, or connection with ... within the preceding three years. (B) Shares in the ownership, management, control of the workforce, or interrelations of business operations ... (C) Is an immediate family member ..."
   Plainest reading: the three-year exception removes only criterion (A); (B) and (C) still count.
   Also: being a successor does not itself require employing a covered worker (otherwise isEmployer would be circular). -/
def isCoveredSuccessor (c : Case) : Bool :=
  let exception :=
    c.registeredThreeYears && !c.workforceReferredByPredecessor
      && !c.connectionToPredecessorWithinThreeYears
  let critA :=
    c.sameEquipmentSupervisorsWorkforceAsPredecessor
      && !c.maintainsWorkforceUnderChapter4_5 && !exception
  critA || c.sharesOwnershipOrControlWithPredecessor || c.familyOfPredecessorOwner

/-- True if the business is an "employer" under P09-P10 (employing or engaging a covered worker and not merely a recipient of services; covered successor employers are included). -/
/- "“Employer” means any person or entity that employs at least one covered worker or otherwise engages by contract, subcontract, or franchise agreement for the provision of janitorial services by one or more covered workers. The term “employer” includes the term “covered successor employer,” but does not include an entity that is the recipient of the janitorial services."
   Plainest reading: the recipient exclusion applies to everything, successors included. -/
def isEmployer (c : Case) : Bool :=
  (c.employsOrEngagesCoveredWorker || isCoveredSuccessor c) && !c.isRecipientOfServices

#guard isCoveredWorker { predominantlyJanitor := true } == true
#guard isCoveredWorker {} == false
#guard isCoveredWorker { predominantlyJanitor := true, predominantlyFinalConstructionCleanup := true } == false
#guard isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true } == true
#guard isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, maintainsWorkforceUnderChapter4_5 := true } == false
#guard isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true } == false
#guard isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true, workforceReferredByPredecessor := true } == true
#guard isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true, connectionToPredecessorWithinThreeYears := true } == true
#guard isCoveredSuccessor { sharesOwnershipOrControlWithPredecessor := true, registeredThreeYears := true } == true
#guard isCoveredSuccessor { familyOfPredecessorOwner := true } == true
#guard isCoveredSuccessor {} == false
#guard isEmployer { employsOrEngagesCoveredWorker := true } == true
#guard isEmployer { employsOrEngagesCoveredWorker := true, isRecipientOfServices := true } == false
#guard isEmployer { familyOfPredecessorOwner := true } == true
#guard isEmployer { familyOfPredecessorOwner := true, isRecipientOfServices := true } == false
#guard isEmployer {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- janitor (P03): predominantly working as janitor
#guard (isCoveredWorker { predominantlyJanitor := true } == true)

-- janitor doing final construction cleanup (P03 P04): excluded by (b)(2)
#guard (isCoveredWorker { predominantlyJanitor := true, predominantlyFinalConstructionCleanup := true } == false)

-- not janitor (P03): not a janitor
#guard (isCoveredWorker { predominantlyJanitor := false } == false)

-- construction cleanup only (P04): not janitor and excluded
#guard (isCoveredWorker { predominantlyFinalConstructionCleanup := true } == false)

-- same equipment etc, not registered (P12): (A)
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true } == true)

-- same, workforce kept under Ch. 4.5 (P12): unless clause of (A)
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, maintainsWorkforceUnderChapter4_5 := true } == false)

-- same, registered 3 years, no referral, no connection (P13 P14 P15): three-year registered exception
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true, workforceReferredByPredecessor := false, connectionToPredecessorWithinThreeYears := false } == false)

-- same, registered 3 years, workforce referred (P13 P14): condition (i) fails
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true, workforceReferredByPredecessor := true } == true)

-- same, registered 3 years, connection (P13 P15): condition (ii) fails
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true, connectionToPredecessorWithinThreeYears := true } == true)

-- same, not registered, no referral, no connection (P12 P13): exception needs three years registration
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := false } == true)

-- shares ownership (P16): (B)
#guard (isCoveredSuccessor { sharesOwnershipOrControlWithPredecessor := true } == true)

-- family member (P17): (C)
#guard (isCoveredSuccessor { familyOfPredecessorOwner := true } == true)

-- no criteria (P11): none of (A)-(C)
#guard (isCoveredSuccessor { registeredThreeYears := true } == false)

-- Ch. 4.5 workforce but shares ownership (P12 P16): one or more criteria; (B) met
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, maintainsWorkforceUnderChapter4_5 := true, sharesOwnershipOrControlWithPredecessor := true } == true)

-- registered exception but family (P13 P17): exception only removes the (A) basis
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, registeredThreeYears := true, familyOfPredecessorOwner := true } == true)

-- registered exception and Ch. 4.5 (P12 P13): both remove (A); nothing else
#guard (isCoveredSuccessor { sameEquipmentSupervisorsWorkforceAsPredecessor := true, maintainsWorkforceUnderChapter4_5 := true, registeredThreeYears := true } == false)

-- employer engaging covered worker (P09): (g)(1)
#guard (isEmployer { employsOrEngagesCoveredWorker := true } == true)

-- recipient of services (P10): recipient excluded
#guard (isEmployer { employsOrEngagesCoveredWorker := true, isRecipientOfServices := true } == false)

-- no covered worker (P09): does not employ or engage
#guard (isEmployer { employsOrEngagesCoveredWorker := false } == false)

end CaliforniaLaw.LAB.S1420
