/-!
# Civil Code § 1788.101

Status: **passed**

## The law

Stats. 2020, Ch. 154, Sec. 2 (AB 376, 2019-20 session). In force from 2021-01-01.

**P01** (a) (1) A person shall not engage in abusive acts or practices when servicing a student loan in this state.

**P02** (2) An act or practice is abusive in connection with the servicing of a student loan, if the act or practice does either of the following:

**P03** (A) Materially interferes with the ability of a borrower to understand a term or condition of a student loan.

**P04** (B) Takes unreasonable advantage of any of the following:

**P05** (i) A lack of
understanding on the part of a borrower of the material risks, costs, or conditions of the student loan.

**P06** (ii) The inability of a borrower to protect the interests of the borrower when selecting or using either of the following:

**P07** (I) A student loan.
(II) A feature, term, or condition of a student loan.

**P08** (iii) The reasonable reliance by the borrower on a person engaged in servicing a student loan to act in the interests of the borrower.

**P09** (3) Abusive acts and practices include, but are not limited to, those described in paragraph (2).

**P10** (b) A
student loan servicer shall not do any of the following:

**P11** (1) Directly or indirectly employ a scheme, device, or artifice to defraud or mislead a borrower.

**P12** (2) Engage in an unfair or deceptive practice toward a borrower or misrepresent or omit material information in connection with the servicing of a student loan, including, but not limited to, misrepresenting the amount, nature, or terms of a fee or payment due or claimed to be due on a student loan, the terms and conditions of the student loan agreement, or the borrower’s obligations under the student loan.

**P13** (3) Misapply payments made by a borrower to the outstanding balance of a student loan.

**P14** (4) (A) If the student loan servicer is required to or voluntarily reports to a consumer reporting agency, fail to accurately report each borrower’s payment performance to at least one consumer reporting agency that compiles and maintains files on consumers on a nationwide basis, upon acceptance as a data furnisher by that consumer reporting agency.

**P15** (B) For purposes of this paragraph, “consumer reporting agency that compiles and maintains files on consumers on a nationwide basis” has the same meaning as defined in the federal Fair Credit Reporting Act (15 U.S.C.

**P16** Sec. 1681a(p)).
(5) Refuse to communicate with an authorized representative of the borrower who provides a written authorization signed by the borrower, provided the student loan servicer may adopt reasonable
procedures for verifying that the representative is in fact authorized to act on behalf of the borrower and for protecting the borrower from fraud or abusive practices.

**P17** (6) Negligently or intentionally make a false statement or knowingly and willfully make an omission of a material fact in connection with information or reports filed with the department or another governmental agency.

**P18** (7) Engage in an unfair or deceptive practice toward a military borrower or misrepresent or omit material information in connection with the servicing of a student loan owed by a military borrower.

**P19** For purposes of this paragraph, “misrepresent or omit material information” includes, but is not limited to:

**P20** (A) Misrepresenting or omitting
the availability of a program or protection specific to military borrowers or applicable to military borrowers.

**P21** (B) A misrepresentation or omission in violation of paragraph (2) of this subdivision.

**P22** (8) Engage in an unfair or deceptive practice toward any borrower working in public service or misrepresent or omit material information in connection with the servicing of a student loan owed by a borrower working in public service.

**P23** For purposes of this paragraph, “misrepresent or omit material information” includes, but is not limited to:

**P24** (A) Misrepresenting or omitting the availability of a program or protection specific to borrowers working in public service or applicable to those borrowers.

**P25** (B) A misrepresentation or omission in violation of paragraph (2).

**P26** (9) Engage in an unfair or deceptive practice toward an older borrower or older cosigner or misrepresent or omit material information in connection with the servicing of a student loan owed or cosigned by an older borrower.

**P27** For purposes of this paragraph, “misrepresent or omit material information” includes, but is not limited to:

**P28** (A) Misrepresenting or omitting the availability of a program or protection specific to older borrowers or older cosigners or applicable to those borrowers or cosigners.

**P29** (B) Misrepresenting or omitting the older borrower’s or older cosigner’s obligations under
the student loan.

**P30** (C) A misrepresentation or omission in violation of paragraph (2).

**P31** (10) Engage in an unfair or deceptive practice toward a borrower with a disability or misrepresent or omit material information in connection with the servicing of a student loan owed by a borrower with a disability.

**P32** For purposes of this paragraph, “misrepresent or omit material information” includes, but is not limited to:

**P33** (A) Misrepresenting or omitting the availability of a program or protection specific to borrowers with disabilities or applicable to those borrowers.

**P34** (B) A misrepresentation or omission in violation of paragraph (2) of this
subdivision.
-/

/-!
## Choices made where the text is open

- Whether an act is "abusive" (material interference, unreasonable advantage) is a judgment for a court; the rule takes the yes/no facts from the header as given.
- (a)(3) and the "includes, but is not limited to" lists in (b)(7) to (b)(10) are non-exhaustive; only the listed facts are modelled.
- (a)(2)(B) is read as: any one of the three kinds of unreasonable advantage is enough (the "any of the following" and the "either of the following" are alternatives).
- (b)(5) is read as a violation only when the servicer refuses to talk to a representative with signed written authorization AND the refusal was not under reasonable procedures.
- (b)(4) is read as a violation only when the servicer reports (required or voluntarily) AND fails to report accurately.
- The header has one flag (isServicerInState) for both "servicing a student loan in this state" in (a) and "student loan servicer" in (b); (b) does not say "in this state", so it is applied to both the same way.
- The military, public service, older borrower and disability terms are defined elsewhere and taken from the header facts.
- A refusal to communicate with an authorized representative made under the servicer's reasonable verification/fraud-protection procedures (P16): the proviso says the servicer "may adopt" such procedures but does not say plainly that a refusal under them is outside the prohibition.
-/

/-!
## Points a checker marked as unclear or missing

- P16 - the code excuses a refusal made under reasonable verification/anti-fraud procedures. The proviso allows such procedures but doesn't clearly say a refusal under them is lawful when the representative is in fact authorized. The code's reading is fair.
- P09 - abusive acts are 'not limited to' those in paragraph (2). The facts can't express any other abusive act, so it would always come out not prohibited.
- P01/P10 - (a) binds any 'person' servicing a loan 'in this state', while (b) binds a 'student loan servicer' with no in-state wording. Both are folded into one isServicerInState flag, so a non-servicer person acting abusively, or a servicer acting outside the state, can't be expressed separately.
- P14 - 'upon acceptance as a data furnisher' is folded into failedAccurateReporting rather than being a separate fact.
-/

namespace CaliforniaLaw.CIV.S1788_101

/-- Facts about one act or practice in servicing a student loan (CIV 1788.101). -/
structure Case where
  /-- The actor is a student loan servicer / servicing a student loan in this state (P01, P10). -/
  isServicerInState : Bool := false
  /-- The act materially interferes with the borrower's ability to understand a term or condition (P03). -/
  interferesWithUnderstanding : Bool := false
  /-- The act takes unreasonable advantage of the borrower's lack of understanding of material risks, costs or conditions (P05). -/
  exploitsLackOfUnderstanding : Bool := false
  /-- The act takes unreasonable advantage of the borrower's inability to protect their interests in selecting or using a loan or feature (P06). -/
  exploitsInabilityToProtect : Bool := false
  /-- The act takes unreasonable advantage of the borrower's reasonable reliance on the servicer to act in their interest (P08). -/
  exploitsReasonableReliance : Bool := false
  /-- Employs a scheme, device or artifice to defraud or mislead (P11). -/
  schemeToDefraud : Bool := false
  /-- Unfair or deceptive practice, or misrepresentation/omission of material information, including fees, terms or obligations (P12). -/
  unfairOrDeceptiveOrMisrepresents : Bool := false
  /-- Misapplies borrower payments to the balance (P13). -/
  misappliesPayments : Bool := false
  /-- The servicer is required to, or voluntarily, reports to a consumer reporting agency (P14). -/
  reportsToCRA : Bool := false
  /-- It failed to accurately report payment performance to at least one nationwide agency after acceptance as data furnisher (P14). -/
  failedAccurateReporting : Bool := false
  /-- Refused to communicate with a representative who gave signed written authorization (P16). -/
  refusedAuthorizedRepresentative : Bool := false
  /-- The refusal was under reasonable procedures for verifying authority or protecting the borrower (P16). -/
  refusalUnderReasonableProcedures : Bool := false
  /-- Negligently or intentionally made a false statement, or knowingly and willfully omitted a material fact, in information filed with the department or another agency (P17). -/
  falseStatementToAgency : Bool := false
  /-- Unfair/deceptive practice or material misrepresentation/omission toward a military borrower (P18-P21). -/
  harmsMilitaryBorrower : Bool := false
  /-- Same toward a borrower working in public service (P22-P25). -/
  harmsPublicServiceBorrower : Bool := false
  /-- Same toward an older borrower or older cosigner (P26-P30). -/
  harmsOlderBorrower : Bool := false
  /-- Same toward a borrower with a disability (P31-P34). -/
  harmsDisabledBorrower : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act or practice is prohibited by (a) (abusive) or (b)(1)-(10). Does not cover remedies. -/
/- "(a)(1) A person shall not engage in abusive acts or practices when servicing a student loan in this state. (2) An act or practice is abusive ... if the act or practice does either of the following: (A) Materially interferes with the ability of a borrower to understand a term or condition of a student loan. (B) Takes unreasonable advantage of any of the following: (i) A lack of understanding ... (ii) The inability of a borrower to protect the interests of the borrower ... (iii) The reasonable reliance by the borrower on a person engaged in servicing a student loan ...
   (b) A student loan servicer shall not do any of the following: (1) ... scheme, device, or artifice to defraud or mislead a borrower. (2) Engage in an unfair or deceptive practice ... or misrepresent or omit material information ... (3) Misapply payments ... (4)(A) If the student loan servicer is required to or voluntarily reports to a consumer reporting agency, fail to accurately report ... (5) Refuse to communicate with an authorized representative of the borrower who provides a written authorization signed by the borrower, provided the student loan servicer may adopt reasonable procedures for verifying ... (6) Negligently or intentionally make a false statement or knowingly and willfully make an omission of a material fact in connection with information or reports filed with the department or another governmental agency. (7) ... military borrower ... (8) ... public service ... (9) ... older borrower or older cosigner ... (10) ... borrower with a disability."
   Readings are in the open points above. -/
def isProhibited (c : Case) : Bool :=
  c.isServicerInState &&
    (-- (a): abusive acts or practices
     c.interferesWithUnderstanding
     || c.exploitsLackOfUnderstanding
     || c.exploitsInabilityToProtect
     || c.exploitsReasonableReliance
     -- (b)(1) to (b)(10)
     || c.schemeToDefraud
     || c.unfairOrDeceptiveOrMisrepresents
     || c.misappliesPayments
     || (c.reportsToCRA && c.failedAccurateReporting)
     || (c.refusedAuthorizedRepresentative && !c.refusalUnderReasonableProcedures)
     || c.falseStatementToAgency
     || c.harmsMilitaryBorrower
     || c.harmsPublicServiceBorrower
     || c.harmsOlderBorrower
     || c.harmsDisabledBorrower)

-- Tests
#guard isProhibited {} == false
#guard isProhibited { isServicerInState := true } == false
#guard isProhibited { isServicerInState := true, interferesWithUnderstanding := true } == true
#guard isProhibited { isServicerInState := false, interferesWithUnderstanding := true } == false
#guard isProhibited { isServicerInState := true, exploitsLackOfUnderstanding := true } == true
#guard isProhibited { isServicerInState := true, exploitsInabilityToProtect := true } == true
#guard isProhibited { isServicerInState := true, exploitsReasonableReliance := true } == true
#guard isProhibited { isServicerInState := true, schemeToDefraud := true } == true
#guard isProhibited { isServicerInState := true, unfairOrDeceptiveOrMisrepresents := true } == true
#guard isProhibited { isServicerInState := true, misappliesPayments := true } == true
#guard isProhibited { isServicerInState := true, reportsToCRA := true, failedAccurateReporting := true } == true
#guard isProhibited { isServicerInState := true, reportsToCRA := false, failedAccurateReporting := true } == false
#guard isProhibited { isServicerInState := true, reportsToCRA := true, failedAccurateReporting := false } == false
#guard isProhibited { isServicerInState := true, refusedAuthorizedRepresentative := true, refusalUnderReasonableProcedures := false } == true
#guard isProhibited { isServicerInState := true, refusedAuthorizedRepresentative := true, refusalUnderReasonableProcedures := true } == false
#guard isProhibited { isServicerInState := true, falseStatementToAgency := true } == true
#guard isProhibited { isServicerInState := true, harmsMilitaryBorrower := true } == true
#guard isProhibited { isServicerInState := true, harmsPublicServiceBorrower := true } == true
#guard isProhibited { isServicerInState := true, harmsOlderBorrower := true } == true
#guard isProhibited { isServicerInState := true, harmsDisabledBorrower := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing done (P01 P10): no listed act
#guard (isProhibited {isServicerInState := true} == false)

-- interferes with understanding (P01 P02 P03): abusive (a)(2)(A)
#guard (isProhibited {isServicerInState := true, interferesWithUnderstanding := true} == true)

-- exploits lack of understanding (P04 P05): abusive (B)(i)
#guard (isProhibited {isServicerInState := true, exploitsLackOfUnderstanding := true} == true)

-- exploits inability to protect (P04 P06 P07): abusive (B)(ii)
#guard (isProhibited {isServicerInState := true, exploitsInabilityToProtect := true} == true)

-- exploits reasonable reliance (P04 P08): abusive (B)(iii)
#guard (isProhibited {isServicerInState := true, exploitsReasonableReliance := true} == true)

-- scheme to defraud (P10 P11): (b)(1)
#guard (isProhibited {isServicerInState := true, schemeToDefraud := true} == true)

-- unfair or deceptive / misrepresents (P12): (b)(2)
#guard (isProhibited {isServicerInState := true, unfairOrDeceptiveOrMisrepresents := true} == true)

-- misapplies payments (P13): (b)(3)
#guard (isProhibited {isServicerInState := true, misappliesPayments := true} == true)

-- reports to CRA and fails to report accurately (P14): (b)(4)
#guard (isProhibited {isServicerInState := true, reportsToCRA := true, failedAccurateReporting := true} == true)

-- fails accurate reporting but does not report to any CRA (P14): (b)(4) applies only if it reports
#guard (isProhibited {isServicerInState := true, reportsToCRA := false, failedAccurateReporting := true} == false)

-- refuses authorized representative, no reasonable procedure (P16): (b)(5)
#guard (isProhibited {isServicerInState := true, refusedAuthorizedRepresentative := true, refusalUnderReasonableProcedures := false} == true)

-- false statement to agency (P17): (b)(6)
#guard (isProhibited {isServicerInState := true, falseStatementToAgency := true} == true)

-- harms military borrower (P18): (b)(7)
#guard (isProhibited {isServicerInState := true, harmsMilitaryBorrower := true} == true)

-- harms public service borrower (P22): (b)(8)
#guard (isProhibited {isServicerInState := true, harmsPublicServiceBorrower := true} == true)

-- harms older borrower (P26): (b)(9)
#guard (isProhibited {isServicerInState := true, harmsOlderBorrower := true} == true)

-- harms disabled borrower (P31): (b)(10)
#guard (isProhibited {isServicerInState := true, harmsDisabledBorrower := true} == true)

-- not a servicer in this state (P01 P10): section reaches servicing in this state / servicers only
#guard (isProhibited {isServicerInState := false, schemeToDefraud := true, interferesWithUnderstanding := true} == false)

-- reporting combined with other violation (P13 P14): (b)(3) still applies
#guard (isProhibited {isServicerInState := true, reportsToCRA := false, failedAccurateReporting := true, misappliesPayments := true} == true)

end CaliforniaLaw.CIV.S1788_101
