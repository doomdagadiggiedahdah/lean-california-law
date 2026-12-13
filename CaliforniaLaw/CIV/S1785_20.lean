/-!
# Civil Code § 1785.20

Status: **passed**

## The law

Stats. 1992, Ch. 1194, Sec. 9 (AB 1629, 1991-92 session). In force from 1993-07-01.

**P01** (a) If any person takes any adverse action with respect to any consumer, and the adverse action is based, in whole or in part, on any information contained in a consumer credit report, that person shall do all of the following:

**P02** (1) Provide written notice of the adverse action to the consumer.

**P03** (2) Provide the consumer with the name, address, and telephone number of the consumer credit reporting agency which
furnished the report to the person.

**P04** (3) Provide a statement that the credit grantor’s decision to take adverse action was based in whole or in part upon information contained in a consumer credit report.

**P05** (4) Provide the consumer with a written notice of the following rights of the consumer:

**P06** (A) The right of the consumer to obtain within 60 days a free copy of the consumer’s consumer credit report from the consumer credit reporting agency identified pursuant to paragraph (2) and from any other consumer credit reporting agency which compiles and maintains files on consumers on a nationwide basis.

**P07** (B) The right of the consumer under Section 1785.16 to dispute the accuracy or completeness of any information in a consumer credit report furnished by the
consumer credit reporting agency.

**P08** (b) Whenever credit or insurance for personal, family, or household purposes involving a consumer is denied or the charge for such credit is increased either wholly or in part because of information obtained from a person other than a consumer credit reporting agency bearing upon consumer’s credit worthiness or credit standing, the user of that information shall, within a reasonable period of time, and upon the consumer’s written request for the reasons for that adverse action received within 60 days after learning of the adverse action, disclose the nature and substance of the information to the consumer.

**P09** The user of the information shall clearly and accurately disclose to the consumer his or her right to make such a written request at the time the adverse action is communicated to the consumer.

**P10** (c) No person shall be held liable for any
violation of this section if he or she shows by a preponderance of the evidence that at the time of the alleged violation he or she maintained reasonable procedures to assure compliance with this section.

**P11** (d) Nothing in this chapter shall excuse compliance with the requirements of Section 1787.2.
-/

/-!
## Choices made where the text is open

- "Within a reasonable period of time" (P08) is left to a court; not modelled.
- P08 duty is modelled only when a written request is received within 60 days (day 60 included). The header has no fact for whether the consumer was told of the right to request (P09); please decide if that needs a field.
- P10 says no liability for "any violation of this section"; I treat it as a full shield for both subdivisions (a) and (b).
- P08 applies "wholly or in part" to non-agency information; I do not exclude cases that also rely on a credit report.
- Whether P08 disclosure depends on the `adverseAction` flag when credit was denied but `adverseAction` is false; all cases set it true.
-/

/-!
## Points a checker marked as unclear or missing

- P08 covers denial of credit or insurance but an increased charge only for credit ('the charge for such credit is increased'). The single flag personalCreditOrInsuranceDeniedOrIncreased cannot separate an increase in insurance charges (not covered) from an increase in credit charges (covered), so an insurance-premium increase based on non-agency info is wrongly treated as triggering disclosure if the flag is set.
- P09's duty to disclose the right to make a written request at the time the adverse action is communicated is independent of any request; no function models it.
- P10 requires procedures maintained 'at the time of the alleged violation'; the flag has no timing.
-/

namespace CaliforniaLaw.CIV.S1785_20

/-- Facts about an adverse action against a consumer. -/
structure Case where
  /-- P01: the person took adverse action against a consumer. -/
  adverseAction : Bool := false
  /-- P01: the action was based wholly or partly on information in a consumer credit report. -/
  basedOnCreditReport : Bool := false
  /-- P08: credit or insurance for personal, family or household purposes was denied or its charge increased. -/
  personalCreditOrInsuranceDeniedOrIncreased : Bool := false
  /-- P08: the denial/increase was wholly or partly because of information from a source other than a consumer credit reporting agency bearing on credit worthiness or standing. -/
  basedOnNonAgencyInfo : Bool := false
  /-- P08: days after learning of the adverse action that the consumer's written request for reasons was received; `none` if no written request. -/
  writtenRequestDays : Option Nat := none
  /-- P10: the person shows by a preponderance of evidence it maintained reasonable procedures to assure compliance. -/
  hadReasonableProcedures : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person must give the consumer the written notice, agency name/address/phone, statement, and rights notice of P01-P07 (subdivision (a)). Does NOT cover liability (P10) or Section 1787.2. -/
-- P01: "If any person takes any adverse action with respect to any consumer, and the adverse
-- action is based, in whole or in part, on any information contained in a consumer credit
-- report, that person shall do all of the following:" (P02-P07 list the items)
def mustGiveReportNotice (c : Case) : Bool :=
  c.adverseAction && c.basedOnCreditReport

/-- Whether the user of non-agency information must disclose its nature and substance to the consumer (P08, within a reasonable time after a timely request). Does NOT cover liability (P10) or when the disclosure is due. -/
-- P08: "Whenever credit or insurance for personal, family, or household purposes involving a
-- consumer is denied or the charge for such credit is increased either wholly or in part
-- because of information obtained from a person other than a consumer credit reporting agency
-- ... upon the consumer's written request ... received within 60 days after learning of the
-- adverse action, disclose the nature and substance of the information to the consumer."
-- "within 60 days": day 60 counts, day 61 does not.
def mustDiscloseNonAgencyInfo (c : Case) : Bool :=
  c.personalCreditOrInsuranceDeniedOrIncreased && c.basedOnNonAgencyInfo &&
    (match c.writtenRequestDays with
     | some d => decide (d ≤ 60)
     | none => false)

/-- Whether the person is shielded from liability for a violation by the reasonable-procedures defense (P10). -/
-- P10: "No person shall be held liable for any violation of this section if he or she shows by
-- a preponderance of the evidence that ... he or she maintained reasonable procedures to
-- assure compliance with this section."
def isShieldedFromLiability (c : Case) : Bool :=
  c.hadReasonableProcedures

#guard mustGiveReportNotice { adverseAction := true, basedOnCreditReport := true } == true
#guard mustGiveReportNotice { adverseAction := true } == false
#guard mustGiveReportNotice { basedOnCreditReport := true } == false
#guard mustGiveReportNotice {} == false
#guard mustDiscloseNonAgencyInfo { personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 60 } == true
#guard mustDiscloseNonAgencyInfo { personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 61 } == false
#guard mustDiscloseNonAgencyInfo { personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 59 } == true
#guard mustDiscloseNonAgencyInfo { personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 0 } == true
#guard mustDiscloseNonAgencyInfo { personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true } == false
#guard mustDiscloseNonAgencyInfo { basedOnNonAgencyInfo := true, writtenRequestDays := some 10 } == false
#guard mustDiscloseNonAgencyInfo { personalCreditOrInsuranceDeniedOrIncreased := true, writtenRequestDays := some 10 } == false
#guard isShieldedFromLiability { hadReasonableProcedures := true } == true
#guard isShieldedFromLiability {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adverse action based on credit report (P01): both P01 conditions
#guard (mustGiveReportNotice { adverseAction := true, basedOnCreditReport := true } == true)

-- adverse action not based on report (P01): needs to be based on a credit report
#guard (mustGiveReportNotice { adverseAction := true, basedOnCreditReport := false } == false)

-- no adverse action (P01): needs an adverse action
#guard (mustGiveReportNotice { adverseAction := false, basedOnCreditReport := true } == false)

-- notice still required despite reasonable procedures (P01 P10): P10 only limits liability, not the duty
#guard (mustGiveReportNotice { adverseAction := true, basedOnCreditReport := true, hadReasonableProcedures := true } == true)

-- non-agency info, request on day 60 (P08): received within 60 days
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 60 } == true)

-- non-agency info, request on day 59 (P08): within 60 days
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 59 } == true)

-- non-agency info, request on day 61 (P08): past 60 days
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 61 } == false)

-- non-agency info, request on day 0 (P08): within 60 days
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 0 } == true)

-- non-agency info, no written request (P08): disclosure is upon the consumer's written request
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := none } == false)

-- denial not based on non-agency info (P08): P08 needs info from a non-agency source
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := false, writtenRequestDays := some 10 } == false)

-- non-agency info but no personal credit/insurance denial or increase (P08): P08 needs denial or increased charge for personal credit or insurance
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := false, basedOnNonAgencyInfo := true, writtenRequestDays := some 10 } == false)

-- reasonable procedures shield (P10): P10 defense
#guard (isShieldedFromLiability { adverseAction := true, basedOnCreditReport := true, hadReasonableProcedures := true } == true)

-- no reasonable procedures (P10): no P10 defense shown
#guard (isShieldedFromLiability { adverseAction := true, basedOnCreditReport := true, hadReasonableProcedures := false } == false)

-- both report and non-agency info (P01 P08): both duties apply independently
#guard (mustGiveReportNotice { adverseAction := true, basedOnCreditReport := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 30 } && mustDiscloseNonAgencyInfo { adverseAction := true, basedOnCreditReport := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 30 })

-- non-agency disclosure shielded case (P08 P10): P10 only limits liability
#guard (mustDiscloseNonAgencyInfo { adverseAction := true, personalCreditOrInsuranceDeniedOrIncreased := true, basedOnNonAgencyInfo := true, writtenRequestDays := some 5, hadReasonableProcedures := true } == true)

end CaliforniaLaw.CIV.S1785_20
