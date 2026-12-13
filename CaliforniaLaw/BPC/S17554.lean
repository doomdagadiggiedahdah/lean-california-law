/-!
# Business and Professions Code § 17554

Status: **passed**

## The law

Stats. 1995, Ch. 772, Sec. 2 (SB 142, 1995-96 session). In force from 1996-01-01.

**P01** An educational travel organization may not arrange an educational travel program before the organization involved has first entered into a written contract with the educational institution.

**P02** The written contract shall include all of the following:

**P03** (a) The educational travel organization’s name, trade or business name, business address, and business telephone number, including a 24-hour emergency telephone number or 24-hour emergency contact by pager, voice mail, or other method of 24-hour
telecommunications.

**P04** (b) An itemized statement of the services to be provided as a part of the program and the agreed cost for the services.

**P05** The statement shall include, but not be limited to, the following:

**P06** (1) A statement as to whether or not the educational travel organization maintains insurance that supplies coverage in the event of injury to any student traveler.

**P07** The statement shall include the type and amount of coverage, the policy number and issuer, and the name, address, and telephone number of the person or organization who is able to verify the coverage.

**P08** (2) Any additional costs to students.

**P09** (3) The qualifications, if any, for experience and training that are required to be met by the educational travel organization’s staff who shall
accompany students on the educational travel program.

**P10** (c) A written description of the educational program being contracted for, including a copy of all materials to be provided to students.

**P11** (d) The number of times the educational travel program or a substantially similar educational travel program that is the subject of the contract has been conducted by the educational travel organization and the number of students who completed that program.

**P12** (e) The length of time the educational travel organization has either been arranging or conducting educational travel programs, and, at the option of the educational travel organization, other travel services with substantially similar components.

**P13** (f) The name of each owner and principal of the educational travel
organization.

**P14** (g) A statement as to whether any owner or principal of the educational travel organization has had entered against him or her any judgment, including a stipulated judgment, order, made a plea of nolo contendere, or been convicted of any criminal violation, in connection with the sale of any travel services for a period of 10 years predating the contract.

**P15** For purposes of this section, “owner” means a person or organization who owns or controls 10 percent or more of the equity of, or otherwise has claim to 10 percent or more of the net income of, the educational travel organization; and “principal” means an owner, an officer of a corporation, a general partner of a partnership, or a sole proprietor of a sole proprietorship.
-/

/-!
## Choices made where the text is open

- P07 says the insurance statement "shall include" type, amount, policy number, issuer and verifier. Required always, or only if the organization maintains insurance? Read as only if it maintains insurance.
- The contract must have a statement whether any owner or principal has the 10-year record (P14), even if nobody does. Read as always required.
- Does the contract have to name a person in `people` who is neither an owner nor a principal (for example a 5 percent holder who is not an officer)? Read as no; only owners and principals must be named.
- Header gap: the 24-hour contact and other multi-part items are single flags, so partial content cannot be checked.
- "Current" ten-year look-back is "predating the contract"; the header precomputes it in hasTenYearRecord.
- Whether the contract must be entered before "arranging" at all times, or only before the program is arranged for that institution, is taken as the header flag.
- If the organization does not maintain insurance, whether P07's coverage details (type, amount, policy number, issuer, verifier) are still required.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 — mayArrangeProgram requires both a prior written contract and a complete one. P01 literally bars arranging only before a written contract exists; the contents are a separate 'shall include' duty. Treating an incomplete contract as not satisfying P01 is a fair reading.
- P06/P07 — the code requires the insurance details only when insurance is maintained. That is a fair reading: the details cannot exist without a policy.
- P12 — the optional statement about other travel services is correctly not required.
- P15 — equityPercent and incomePercent are whole numbers. A fractional share must be truncated (9.9 -> 9), which is safe for the 10% threshold. Rounding up would misclassify the person.
-/

namespace CaliforniaLaw.BPC.S17554

/-- One owner or principal of the educational travel organization (P13, P14, P15). -/
structure Person where
  /-- P15: percent of the organization's equity owned or controlled (0-100). -/
  equityPercent : Nat := 0
  /-- P15: percent of the organization's net income the person has claim to (0-100). -/
  incomePercent : Nat := 0
  /-- P15: the person is an officer of a corporation. -/
  isCorporateOfficer : Bool := false
  /-- P15: the person is a general partner of a partnership. -/
  isGeneralPartner : Bool := false
  /-- P15: the person is the sole proprietor of a sole proprietorship. -/
  isSoleProprietor : Bool := false
  /-- P13: the contract names this person. -/
  namedInContract : Bool := false
  /-- P14: within the 10 years before the contract, a judgment (incl. stipulated), order, nolo contendere plea or criminal conviction was entered against the person in connection with sale of travel services. -/
  hasTenYearRecord : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an educational travel organization, the contract, and the program. -/
structure Case where
  /-- P01: a written contract with the educational institution has been entered into before the program is arranged. -/
  writtenContractBeforeArranging : Bool := false
  /-- P03: contract gives name, trade name, business address, business phone, and a 24-hour emergency contact. -/
  hasContactInfo : Bool := false
  /-- P04: contract has an itemized statement of services and agreed cost. -/
  hasItemizedServices : Bool := false
  /-- P06: contract states whether the organization carries insurance for injury to student travelers. -/
  statesInsuranceYesNo : Bool := false
  /-- P06: the organization actually maintains such insurance. -/
  maintainsInsurance : Bool := false
  /-- P07: contract gives type and amount of coverage, policy number and issuer, and name, address and phone of a verifier. -/
  insuranceDetailsGiven : Bool := false
  /-- P08: contract states any additional costs to students. -/
  statesAdditionalCosts : Bool := false
  /-- P09: contract states required qualifications (if any) of accompanying staff. -/
  statesStaffQualifications : Bool := false
  /-- P10: contract has a written description of the program and a copy of all student materials. -/
  hasProgramDescriptionAndMaterials : Bool := false
  /-- P11: contract states how many times the (or a substantially similar) program was conducted and how many students completed it. -/
  statesPriorRunsAndCompleters : Bool := false
  /-- P12: contract states how long the organization has been arranging or conducting programs. -/
  statesTimeInBusiness : Bool := false
  /-- P14: contract has a statement whether any owner or principal has the 10-year record described in Person.hasTenYearRecord. -/
  hasRecordStatement : Bool := false
  /-- P13-P15: all owners and principals of the organization. -/
  people : List Person := []
  deriving DecidableEq, Repr

-- P15: "'owner' means a person or organization who owns or controls 10 percent or more of
-- the equity of, or otherwise has claim to 10 percent or more of the net income of" the
-- organization. Either test suffices; "10 percent or more" is inclusive.
def isOwner (p : Person) : Bool :=
  decide (10 ≤ p.equityPercent) || decide (10 ≤ p.incomePercent)

-- P15: "'principal' means an owner, an officer of a corporation, a general partner of a
-- partnership, or a sole proprietor of a sole proprietorship."
def isPrincipal (p : Person) : Bool :=
  isOwner p || p.isCorporateOfficer || p.isGeneralPartner || p.isSoleProprietor

-- Every owner is a principal, so this is just isPrincipal; kept for readability.
def isOwnerOrPrincipal (p : Person) : Bool :=
  isOwner p || isPrincipal p

/-- Whether the written contract contains everything P02-P14 require (true = complete). Does NOT cover whether a contract was entered first. -/
-- "The written contract shall include all of the following:" (a) names, address, phones incl.
-- 24-hour contact; (b) itemized services and cost, including "a statement as to whether or
-- not the ... organization maintains insurance", "Any additional costs to students", and
-- "The qualifications, if any, ... of the ... staff"; (c) program description and materials;
-- (d) prior runs and completers; (e) time in business; (f) "The name of each owner and
-- principal"; (g) a statement whether any owner or principal has the 10-year record.
-- Insurance details (type, amount, policy number, issuer, verifier) are read as required
-- only if insurance is maintained (P07 is open).
def contractComplete (c : Case) : Bool :=
  c.hasContactInfo && c.hasItemizedServices && c.statesInsuranceYesNo
    && (!c.maintainsInsurance || c.insuranceDetailsGiven)
    && c.statesAdditionalCosts && c.statesStaffQualifications
    && c.hasProgramDescriptionAndMaterials && c.statesPriorRunsAndCompleters
    && c.statesTimeInBusiness
    && ((c.people.filter isOwnerOrPrincipal).all (fun p => p.namedInContract))
    && c.hasRecordStatement

/-- Whether the organization may arrange the educational travel program (P01): needs a prior written contract that is complete. Does NOT cover penalties. -/
-- "An educational travel organization may not arrange an educational travel program before
-- the organization involved has first entered into a written contract with the educational
-- institution." The contract must also contain everything in P02-P14.
def mayArrangeProgram (c : Case) : Bool :=
  c.writtenContractBeforeArranging && contractComplete c

def okCase : Case :=
  { writtenContractBeforeArranging := true, hasContactInfo := true, hasItemizedServices := true,
    statesInsuranceYesNo := true, statesAdditionalCosts := true, statesStaffQualifications := true,
    hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true,
    statesTimeInBusiness := true, hasRecordStatement := true }

#guard mayArrangeProgram okCase
#guard contractComplete okCase
#guard !(mayArrangeProgram { okCase with writtenContractBeforeArranging := false })
#guard !(mayArrangeProgram { okCase with hasContactInfo := false })
#guard !(mayArrangeProgram { okCase with hasRecordStatement := false })
#guard !(mayArrangeProgram { okCase with maintainsInsurance := true })
#guard mayArrangeProgram { okCase with maintainsInsurance := true, insuranceDetailsGiven := true }
#guard isOwner { equityPercent := 10 }
#guard !(isOwner { equityPercent := 9, incomePercent := 9 })
#guard isOwner { incomePercent := 10 }
#guard isPrincipal { isCorporateOfficer := true }
#guard !(isPrincipal {})
#guard !(mayArrangeProgram { okCase with people := [{ equityPercent := 10 }] })
#guard mayArrangeProgram { okCase with people := [{ equityPercent := 10, namedInContract := true }] }
#guard mayArrangeProgram { okCase with people := [{ equityPercent := 9 }] }
#guard !(mayArrangeProgram { okCase with people := [{ isGeneralPartner := true, namedInContract := false }] })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete contract, no people listed (P02 P03 P04 P06 P07 P08 P09 P10 P11 P12 P14): every required item present
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == true)

-- missing contact info (P03): (a) required
#guard (contractComplete {hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing itemized services (P04): (b) required
#guard (contractComplete {hasContactInfo := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing insurance yes/no statement (P06): (b)(1) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- insured but no coverage details (P06 P07): statement must include type, amount, policy, issuer, verifier
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing additional costs (P08): (b)(2) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing staff qualifications (P09): (b)(3) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing program description (P10): (c) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing prior runs (P11): (d) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- missing time in business (P12): (e) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, hasRecordStatement := true} == false)

-- missing record statement (P14): (g) required
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true} == false)

-- 10 percent equity owner not named (P13 P15): 10 percent or more equity is an owner who must be named
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{equityPercent := 10, namedInContract := false}]} == false)

-- 11 percent equity owner not named (P13 P15): owner must be named
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{equityPercent := 11, namedInContract := false}]} == false)

-- 9 percent holder with no role not named (P13 P15): under 10 percent and no officer, partner or proprietor role: not an owner or principal
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{equityPercent := 9, incomePercent := 9, namedInContract := false}]} == true)

-- 10 percent income claim not named (P13 P15): claim to 10 percent of net income makes an owner
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{incomePercent := 10, namedInContract := false}]} == false)

-- corporate officer not named (P13 P15): corporate officer is a principal
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{isCorporateOfficer := true, namedInContract := false}]} == false)

-- general partner not named (P13 P15): general partner is a principal
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{isGeneralPartner := true, namedInContract := false}]} == false)

-- sole proprietor not named (P13 P15): sole proprietor is a principal
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{isSoleProprietor := true, namedInContract := false}]} == false)

-- owner named, with a 10-year record disclosed (P13 P14 P15): owner named and record statement present; a record only needs to be stated
#guard (contractComplete {hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{equityPercent := 50, namedInContract := true, hasTenYearRecord := true}]} == true)

-- may arrange: complete and prior contract (P01): written contract entered first and complete
#guard (mayArrangeProgram {writtenContractBeforeArranging := true, hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == true)

-- may not arrange: no prior contract (P01): may not arrange before entering a written contract
#guard (mayArrangeProgram {writtenContractBeforeArranging := false, hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- may not arrange: contract incomplete (P01 P03): contract lacks required contact info
#guard (mayArrangeProgram {writtenContractBeforeArranging := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true} == false)

-- may not arrange: unnamed principal (P01 P13): contract must name each principal
#guard (mayArrangeProgram {writtenContractBeforeArranging := true, hasContactInfo := true, hasItemizedServices := true, statesInsuranceYesNo := true, maintainsInsurance := true, insuranceDetailsGiven := true, statesAdditionalCosts := true, statesStaffQualifications := true, hasProgramDescriptionAndMaterials := true, statesPriorRunsAndCompleters := true, statesTimeInBusiness := true, hasRecordStatement := true, people := [{isCorporateOfficer := true, namedInContract := false}]} == false)

end CaliforniaLaw.BPC.S17554
