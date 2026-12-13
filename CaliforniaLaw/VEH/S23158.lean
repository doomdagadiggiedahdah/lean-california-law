/-!
# Vehicle Code § 23158

Status: **passed**

## The law

Stats. 2004, Ch. 14, Sec. 2 (AB 371, 2003-04 session). In force from 2004-02-11.

**P01** (a) Notwithstanding any other provision of law, only a licensed physician and surgeon, registered nurse, licensed vocational nurse, duly licensed clinical laboratory scientist or clinical laboratory bioanalyst, a person who has been issued a “certified phlebotomy technician” certificate pursuant to Section 1246 of the Business and Professions Code, unlicensed laboratory personnel regulated pursuant to Sections 1242, 1242.5, and 1246 of the Business and Professions Code, or certified paramedic acting at the request of a peace officer may withdraw blood for the purpose of determining the alcoholic content therein.

**P02** This limitation does not apply to the taking of breath specimens.

**P03** An emergency call for paramedic services takes precedence over a peace officer’s request for a paramedic to withdraw blood for determining its alcoholic content.

**P04** A certified paramedic shall not withdraw blood for this purpose unless authorized by his or her employer to do so.

**P05** (b) The person tested may, at his or her own expense, have a licensed physician and surgeon, registered nurse, licensed vocational nurse, duly licensed clinical laboratory scientist or clinical laboratory bioanalyst, person who has been issued a “certified phlebotomy technician” certificate pursuant to Section 1246 of the Business and Professions Code, unlicensed laboratory personnel regulated pursuant to Sections 1242, 1242.5, and 1246 of the Business and Professions Code, or any other person of his or her own choosing administer a test in addition to any test administered at the direction of a peace officer for the purpose of determining the amount of alcohol in the person’s blood at the time alleged as shown by chemical analysis of his or her blood, breath, or urine.

**P06** The failure or inability to obtain an additional test by a person does not preclude the admissibility in evidence of the test taken at the direction of a peace officer.

**P07** (c) Upon the request of the person tested, full information concerning the test taken at the direction of the peace officer shall be made available to the person or the person’s attorney.

**P08** (d) Notwithstanding any other provision of law, no licensed physician and surgeon, registered nurse, licensed vocational nurse, duly licensed clinical laboratory scientist or clinical laboratory bioanalyst, person who has been issued a “certified phlebotomy technician” certificate pursuant to Section 1246 of the Business and Professions Code, unlicensed laboratory personnel regulated pursuant to Sections 1242, 1242.5, and 1246 of the Business and Professions Code, or certified paramedic, or hospital, laboratory, or clinic employing or utilizing the services of the licensed physician and surgeon, registered nurse, licensed vocational nurse, duly licensed clinical laboratory scientist or clinical laboratory bioanalyst, person who has been issued a “certified phlebotomy technician” certificate pursuant to Section 1246 of the Business and Professions Code, unlicensed laboratory personnel regulated pursuant to Sections 1242, 1242.5, and 1246 of the Business and Professions Code, or certified paramedic, owning or leasing the premises on which tests are performed, shall incur any civil or criminal liability as a result of the administering of a blood test in a reasonable manner in a hospital, clinical laboratory, medical clinic environment, jail, or law enforcement facility, according to accepted venipuncture practices, without violence by the person administering the test, and when requested in writing by a peace officer to administer the test.

**P09** (e) Notwithstanding any other provision of law, a person who has been issued a “certified phlebotomy technician” certificate pursuant to Section 1246 of the Business and Professions Code and who is authorized by this section to draw blood at the request and in the presence of a peace officer for purposes of determining its alcoholic content, may do so in a jail, law enforcement facility, or medical facility, with general supervision.

**P10** The “certified phlebotomy technician” shall draw blood following the policies and procedures approved by a physician and surgeon licensed under Chapter 5 (commencing with Section 2000) of Division 2 of the Business and Professions Code, appropriate to the location where the blood is being drawn and in accordance with state regulations.

**P11** (f) The Certified Phlebotomy Technician I or II shall carry a current, valid identification card issued by the State Department of Health Services, attesting to the technician’s name, certificate type, and effective dates of certification, when performing blood withdrawals.

**P12** (g) As used in this section, “general supervision” means that the supervisor of the technician is licensed under the Business and Professions Code as a physician and surgeon, physician assistant, clinical laboratory bioanalyst, registered nurse, or clinical laboratory scientist, and reviews the competency of the technician before the technician may perform blood withdrawals without direct supervision, and on an annual basis thereafter.

**P13** The supervisor is also required to review the work of the technician at least once a month to ensure compliance with venipuncture policies, procedures, and regulations.

**P14** The supervisor, or another person licensed as a physician and surgeon, physician assistant, clinical laboratory bioanalyst, registered nurse, or clinical laboratory scientist, shall be accessible to the location where the technician is working to provide onsite, telephone, or electronic consultation, within 30 minutes when needed.

**P15** (h) Nothing in this section shall be construed as requiring the certified phlebotomy technician who is authorized to withdraw blood by this section at the request and in the presence of a peace officer for purposes of determining alcoholic content to be associated with a clinical laboratory or to be directly supervised after competency has been established.

**P16** (i) If the test given under Section 23612 is a chemical test of urine, the person tested shall be given such privacy in the taking of the urine specimen as will ensure the accuracy of the specimen and, at the same time, maintain the dignity of the individual involved.

**P17** (j) The department, in cooperation with the State Department of Health Services or any other appropriate agency, shall adopt uniform standards for the withdrawal, handling, and preservation of blood samples prior to analysis.

**P18** (k) As used in this section, “certified paramedic” does not include any employee of a fire department.
( l ) Consent, waiver of liability, or the offering to, acceptance by, or refusal of consent or waiver of liability by the person on whom a test is administered, is not an issue or relevant to the immunity from liability for medical or law enforcement personnel or other facilities designated under subdivision (d).
-/

/-!
## Choices made where the text is open

- Does "acting at the request of a peace officer" in (a) apply only to paramedics or to every listed person? Read as paramedics only.
- Phlebotomy technicians: (a) lists them without conditions but (e) mentions general supervision. Followed the header (supervision required).
- Does the (d) immunity need the draw to be for alcohol determination? Not required in immuneFromLiability.
- Does the (d) immunity for a paramedic require employer authorization or officer request? Not required; only written officer request for all.
- Does the (d) place list (medical clinic environment) match "hospital, clinical laboratory, medical clinic, jail, law enforcement facility" in the header? Assumed yes.
- Header gap: no input for (e) place limits, the (f) ID card, the (g) physician-approved policies, or emergency paramedic calls (P03); not modelled.
- Header gap: no input for whether the defendant is the hospital/lab/clinic employer versus the drawer; both treated alike.
- What `mayWithdrawBlood` should return when `forAlcoholDetermination` is false; the limitation would not apply, but "may" is then not addressed.
- Whether a phlebotomy technician with general supervision may draw at `Place.otherPlace`; P09 names jail, law enforcement facility, or medical facility, while P01 lists technicians without a place limit.
- Whether immunity under (d) for a certified paramedic or phlebotomy technician also requires the officer-request, employer-authorization, or general-supervision conditions of (a) and (e).
-/

/-!
## Points a checker marked as unclear or missing

- Immunity does not depend on whether the paramedic had employer authorization. (d) lists only 'certified paramedic', so this is a fair reading.
- audit 1 case 0: Reading 1: P01 lists certified phlebotomy technicians with no condition, and (e) only adds places where an already authorized technician may draw, so the claim is true. Reading 2: (e) and (g) set the conditions, since the supervisor must review competency 'before the technician may perform blood withdrawals without direct supervision', so a technician without general supervision may not draw, and the claim is false.
- P03 (an emergency call for paramedic services takes precedence over an officer's request) has no input. A paramedic who has an officer's request and employer authorization is always allowed.
- P05-P07, P10, P11, P16 and P17 (the tested person's own additional test, admissibility, access to information, technician policies and ID card, urine privacy, standards) are not modelled.
-/

namespace CaliforniaLaw.VEH.S23158

/-- Who is drawing blood. -/
inductive Person where
  /-- Licensed physician and surgeon (P01). -/
  | physician
  /-- Registered nurse (P01). -/
  | registeredNurse
  /-- Licensed vocational nurse (P01). -/
  | vocationalNurse
  /-- Duly licensed clinical laboratory scientist or clinical laboratory bioanalyst (P01). -/
  | clinicalLabScientist
  /-- Holder of a "certified phlebotomy technician" certificate under B&P 1246 (P01). -/
  | certifiedPhlebotomyTechnician
  /-- Unlicensed laboratory personnel regulated under B&P 1242, 1242.5, 1246 (P01). -/
  | unlicensedLabPersonnel
  /-- Certified paramedic who is not a fire-department employee (P01, P18). -/
  | certifiedParamedic
  /-- Certified paramedic who is an employee of a fire department (P18); not a "certified paramedic" for this section. -/
  | fireDepartmentParamedic
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Where the blood test is given. -/
inductive Place where
  /-- Hospital, clinical laboratory, medical clinic, jail or law enforcement facility (P08). -/
  | listedFacility
  /-- Any other place. -/
  | otherPlace
  deriving DecidableEq, Repr

/-- A blood draw to determine alcohol content (P01-P18). -/
structure Case where
  /-- The kind of person who withdraws the blood (P01). -/
  drawer : Person := Person.other
  /-- Blood is withdrawn to determine alcohol content (P01). Breath specimens are not covered (P02). -/
  forAlcoholDetermination : Bool := true
  /-- The drawer is a paramedic acting at the request of a peace officer (P01). -/
  paramedicActsAtOfficerRequest : Bool := false
  /-- The paramedic's employer has authorized paramedics to withdraw blood for this purpose (P04). -/
  paramedicAuthorizedByEmployer : Bool := false
  /-- Technician is supervised under "general supervision" as defined in (g): qualified supervisor, competency reviewed annually,
  work reviewed at least monthly, and a licensed person accessible within 30 minutes (P09, P12-P14). Only relevant to phlebotomy technicians. -/
  generalSupervision : Bool := false
  /-- Place of the draw (P08). -/
  place : Place := Place.otherPlace
  /-- The test was done in a reasonable manner according to accepted venipuncture practices (P08). -/
  reasonableManner : Bool := true
  /-- The test was done without violence by the person administering it (P08). -/
  withoutViolence : Bool := true
  /-- A peace officer requested the test in writing (P08). -/
  writtenRequestByOfficer : Bool := false
  deriving DecidableEq, Repr

/-- True if the drawer may withdraw blood for alcohol determination under (a) and (e): drawer is a listed type of person
(paramedic only if acting at the officer's request, employer-authorized, and not a fire-department employee; phlebotomy
technician only with general supervision). Does not cover breath tests or the tested person's own additional test (P05). -/
-- (a) "only a licensed physician and surgeon, registered nurse, licensed vocational nurse, ... or
-- certified paramedic acting at the request of a peace officer may withdraw blood for the purpose of
-- determining the alcoholic content therein."  Plainest reading: "acting at the request of a peace
-- officer" attaches to the paramedic only.
-- (a) "This limitation does not apply to the taking of breath specimens." If the draw is not for
-- alcohol determination, the limitation does not bite, so True.
-- (a) "A certified paramedic shall not withdraw blood for this purpose unless authorized by his or her employer."
-- (e) technician "with general supervision" (header treats it as a condition for technicians).
-- (k) "certified paramedic" does not include a fire department employee.
def mayWithdrawBlood (c : Case) : Bool :=
  if !c.forAlcoholDetermination then true
  else
    match c.drawer with
    | Person.physician => true
    | Person.registeredNurse => true
    | Person.vocationalNurse => true
    | Person.clinicalLabScientist => true
    | Person.unlicensedLabPersonnel => true
    | Person.certifiedPhlebotomyTechnician => c.generalSupervision
    | Person.certifiedParamedic => c.paramedicActsAtOfficerRequest && c.paramedicAuthorizedByEmployer
    | Person.fireDepartmentParamedic => false
    | Person.other => false

/-- Helper: the drawer is one of the persons listed in (d). Fire-department paramedics are not
"certified paramedics" (k). -/
def listedPerson (p : Person) : Bool :=
  match p with
  | Person.physician => true
  | Person.registeredNurse => true
  | Person.vocationalNurse => true
  | Person.clinicalLabScientist => true
  | Person.certifiedPhlebotomyTechnician => true
  | Person.unlicensedLabPersonnel => true
  | Person.certifiedParamedic => true
  | Person.fireDepartmentParamedic => false
  | Person.other => false

/-- True if the drawer (or hospital, laboratory or clinic employing them or owning/leasing the premises) incurs no civil or
criminal liability for the draw under (d): drawer is a listed person (including a fire-department-excluded paramedic rule),
at a listed facility, reasonable manner, without violence, on written peace officer request. Consent of the tested person is irrelevant (P18). -/
-- (d) "no ... shall incur any civil or criminal liability as a result of the administering of a blood
-- test in a reasonable manner in a hospital, clinical laboratory, medical clinic environment, jail, or
-- law enforcement facility, according to accepted venipuncture practices, without violence ..., and
-- when requested in writing by a peace officer".  All conditions are cumulative.
-- (l) consent or waiver "is not an issue or relevant", so it is not an input.
def immuneFromLiability (c : Case) : Bool :=
  listedPerson c.drawer && c.place == Place.listedFacility && c.reasonableManner
    && c.withoutViolence && c.writtenRequestByOfficer

#guard mayWithdrawBlood { drawer := Person.physician } == true
#guard mayWithdrawBlood { drawer := Person.other } == false
#guard mayWithdrawBlood { drawer := Person.other, forAlcoholDetermination := false } == true
#guard mayWithdrawBlood { drawer := Person.certifiedPhlebotomyTechnician } == false
#guard mayWithdrawBlood { drawer := Person.certifiedPhlebotomyTechnician, generalSupervision := true } == true
#guard mayWithdrawBlood { drawer := Person.certifiedParamedic, paramedicActsAtOfficerRequest := true } == false
#guard mayWithdrawBlood { drawer := Person.certifiedParamedic, paramedicAuthorizedByEmployer := true } == false
#guard mayWithdrawBlood { drawer := Person.certifiedParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := true } == true
#guard mayWithdrawBlood { drawer := Person.fireDepartmentParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := true } == false
#guard immuneFromLiability { drawer := Person.registeredNurse, place := Place.listedFacility, writtenRequestByOfficer := true } == true
#guard immuneFromLiability { drawer := Person.registeredNurse, place := Place.listedFacility } == false
#guard immuneFromLiability { drawer := Person.registeredNurse, writtenRequestByOfficer := true } == false
#guard immuneFromLiability { drawer := Person.registeredNurse, place := Place.listedFacility, writtenRequestByOfficer := true, withoutViolence := false } == false
#guard immuneFromLiability { drawer := Person.registeredNurse, place := Place.listedFacility, writtenRequestByOfficer := true, reasonableManner := false } == false
#guard immuneFromLiability { drawer := Person.fireDepartmentParamedic, place := Place.listedFacility, writtenRequestByOfficer := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- physician may draw (P01): listed
#guard (mayWithdrawBlood {drawer := Person.physician} == true)

-- registered nurse may draw (P01): listed
#guard (mayWithdrawBlood {drawer := Person.registeredNurse} == true)

-- vocational nurse may draw (P01): listed
#guard (mayWithdrawBlood {drawer := Person.vocationalNurse} == true)

-- lab scientist may draw (P01): listed
#guard (mayWithdrawBlood {drawer := Person.clinicalLabScientist} == true)

-- unlicensed lab personnel may draw (P01): listed
#guard (mayWithdrawBlood {drawer := Person.unlicensedLabPersonnel} == true)

-- other person may not draw (P01): only listed persons
#guard (mayWithdrawBlood {drawer := Person.other, place := Place.listedFacility} == false)

-- paramedic, requested and authorized (P01 P04): acting at officer request and employer-authorized
#guard (mayWithdrawBlood {drawer := Person.certifiedParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := true} == true)

-- paramedic, not requested (P01): must act at request of a peace officer
#guard (mayWithdrawBlood {drawer := Person.certifiedParamedic, paramedicActsAtOfficerRequest := false, paramedicAuthorizedByEmployer := true} == false)

-- paramedic, not employer-authorized (P04): shall not withdraw unless authorized by employer
#guard (mayWithdrawBlood {drawer := Person.certifiedParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := false} == false)

-- fire department paramedic (P01 P18): fire department employee is not a certified paramedic
#guard (mayWithdrawBlood {drawer := Person.fireDepartmentParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := true} == false)

-- phlebotomy tech with general supervision in jail (P01 P09): tech in jail with general supervision
#guard (mayWithdrawBlood {drawer := Person.certifiedPhlebotomyTechnician, generalSupervision := true, place := Place.listedFacility} == true)

-- phlebotomy tech without supervision (P09): header: tech only with general supervision
#guard (mayWithdrawBlood {drawer := Person.certifiedPhlebotomyTechnician, generalSupervision := false, place := Place.listedFacility} == false)

-- immunity, physician all conditions (P08): all (d) conditions met
#guard (immuneFromLiability {drawer := Person.physician, place := Place.listedFacility, writtenRequestByOfficer := true} == true)

-- immunity, nurse all conditions (P08): all (d) conditions met
#guard (immuneFromLiability {drawer := Person.registeredNurse, place := Place.listedFacility, reasonableManner := true, withoutViolence := true, writtenRequestByOfficer := true} == true)

-- immunity, no written request (P08): requires written request by peace officer
#guard (immuneFromLiability {drawer := Person.physician, place := Place.listedFacility, writtenRequestByOfficer := false} == false)

-- immunity, other place (P08): must be at listed facility
#guard (immuneFromLiability {drawer := Person.physician, place := Place.otherPlace, writtenRequestByOfficer := true} == false)

-- immunity, unreasonable manner (P08): requires reasonable manner
#guard (immuneFromLiability {drawer := Person.physician, place := Place.listedFacility, writtenRequestByOfficer := true, reasonableManner := false} == false)

-- immunity, with violence (P08): requires without violence
#guard (immuneFromLiability {drawer := Person.physician, place := Place.listedFacility, writtenRequestByOfficer := true, withoutViolence := false} == false)

-- immunity, other person (P08): not a listed person
#guard (immuneFromLiability {drawer := Person.other, place := Place.listedFacility, writtenRequestByOfficer := true} == false)

-- immunity, fire department paramedic (P08 P18): not a certified paramedic for this section
#guard (immuneFromLiability {drawer := Person.fireDepartmentParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := true, place := Place.listedFacility, writtenRequestByOfficer := true} == false)

-- immunity, certified paramedic all conditions (P08): listed in (d)
#guard (immuneFromLiability {drawer := Person.certifiedParamedic, paramedicActsAtOfficerRequest := true, paramedicAuthorizedByEmployer := true, place := Place.listedFacility, writtenRequestByOfficer := true} == true)

-- immunity, unlicensed lab personnel (P08): listed in (d)
#guard (immuneFromLiability {drawer := Person.unlicensedLabPersonnel, place := Place.listedFacility, writtenRequestByOfficer := true} == true)

end CaliforniaLaw.VEH.S23158
