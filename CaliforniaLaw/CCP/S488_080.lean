/-!
# Code of Civil Procedure § 488.080

Status: **passed**

## The law

Stats. 2016, Ch. 102, Sec. 1 (AB 2211, 2015-16 session). In force from 2017-01-01.

**P01** (a) A registered process server may levy under a writ of attachment on the following types of property:

**P02** (1) Real property, pursuant to Section 488.315.

**P03** (2) Growing crops, timber to be cut, or minerals or the like, including oil and gas, to be extracted or accounts
receivable resulting from the sale thereof at the wellhead or minehead, pursuant to Section 488.325.

**P04** (3) Personal property in the custody of a levying officer, pursuant to Section 488.355.

**P05** (4) Equipment of a going business, pursuant to Section 488.375.

**P06** (5) Motor vehicles, vessels, mobilehomes, or commercial coaches used as equipment of a going business, pursuant to Section 488.385.

**P07** (6) Farm products or inventory of a going business, pursuant to Section 488.405.

**P08** (7) Personal property used as a dwelling, pursuant to subdivision (a) of Section 700.080.

**P09** (8) Deposit accounts, pursuant to Section 488.455.

**P10** (9) Property in a safe-deposit box, pursuant to Section 488.460.

**P11** (10) Accounts receivable or general intangibles, pursuant to Section 488.470.

**P12** (11) Final money judgments, pursuant to Section 488.480.

**P13** (12) Interest of a defendant in personal property in the estate of a decedent, pursuant to Section 488.485.

**P14** (b) Before levying under the writ of attachment, the registered process server shall cause to be deposited with the levying officer a copy of the writ and the fee, as provided by Section 26721 of the Government Code.

**P15** (c) If a registered process server levies on property pursuant to subdivision (a), the registered process
server shall do both of the following:

**P16** (1) Comply with the applicable levy, posting, and service provisions of Article 2 (commencing with Section 488.300).

**P17** (2) Request any third person served to give a garnishee’s memorandum to the levying officer in compliance with Section 488.610 on a form provided by the registered process server.

**P18** (d) Within five court days after levy under this section, all of the following shall be filed with the levying officer:

**P19** (1) The writ of attachment.

**P20** (2) A proof of service by the registered process server stating the manner of levy performed.

**P21** (3) Proof of service of the copy of the writ and notice
of attachment on other persons, as required by Article 2 (commencing with Section 488.300).

**P22** (4) Instructions in writing, as required by the provisions of Section 488.030.

**P23** (e) If the fee provided by Section 26721 of the Government Code has been paid, the levying officer shall perform all other duties under the writ as if the levying officer had levied under the writ and shall return the writ to the court.

**P24** If the registered process server does not comply with subdivisions (b) and (d), the levy is ineffective and the levying officer shall not be required to perform any duties under the writ, and may issue a release for any property sought to be attached.

**P25** The levying officer is not liable for actions taken in conformance with the provisions of this title in reliance on information provided to the levying officer under subdivision (d), except to the extent that the levying officer has
actual knowledge that the information is incorrect.

**P26** Nothing in this subdivision limits any liability the plaintiff or registered process server may have if the levying officer acts on the basis of incorrect information provided under subdivision (d).

**P27** (f) The fee for services of a registered process server under this section is a recoverable cost pursuant to Section 1033.5.
-/

/-!
## Choices made where the text is open

- P24 "does not comply with subdivisions (b) and (d)": I read it as failing either one makes the levy ineffective. A reading that needs both to fail would make the levy effective with, say, no fee but timely filings. Which is intended?
- "Within five court days after levy": day 5 counts as in time; counting court days (not calendar) is left to the supplied numbers.
- The levy is "ineffective" (0) for property not in the (a) list, since this section only authorises listed types. Another section may let a process server levy on other property.
- P25's levying officer immunity has an actual-knowledge exception and P26 preserves other liability; neither is modelled.
- Header gap: no field for the (c) duties (Article 2 compliance, garnishee memorandum request). They do not affect effectiveness by the text, so they are left out.
- Header gap: "the fee" is taken as paid in full if feeDepositedBeforeLevy is true; the amount is under Government Code 26721.
- P23: "If the fee ... has been paid" could mean paid at any time, not necessarily before levy; I require deposit before levy as P14 says.
- P21: when no service on other persons is required by Article 2, whether a missing proof of service on others makes the levy ineffective is not stated; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P24 says 'does not comply with subdivisions (b) and (d)'. The code makes the levy ineffective if either is unmet. That is the natural reading, because compliance with both is required, but a literal 'failed both' reading exists.
- P21 and P22 require proof of service on other persons, and written instructions, only 'as required by' Article 2 and 488.030. The facts cannot say that none was required in a given levy. The code always demands filing all four items, so a levy where service on others was not required would be marked ineffective if nothing was filed.
-/

namespace CaliforniaLaw.CCP.S488_080

/-- Type of property levied on (P02-P13). -/
inductive PropertyKind where
  /-- Real property, 488.315 (P02). -/
  | realProperty
  /-- Growing crops, timber, minerals, oil and gas, or related accounts receivable, 488.325 (P03). -/
  | cropsTimberMinerals
  /-- Personal property in a levying officer's custody, 488.355 (P04). -/
  | personalPropertyInCustody
  /-- Equipment of a going business, 488.375 (P05). -/
  | equipmentGoingBusiness
  /-- Vehicles, vessels, mobilehomes, commercial coaches used as business equipment, 488.385 (P06). -/
  | vehiclesAsEquipment
  /-- Farm products or inventory of a going business, 488.405 (P07). -/
  | farmProductsInventory
  /-- Personal property used as a dwelling, 700.080(a) (P08). -/
  | dwellingPersonalProperty
  /-- Deposit accounts, 488.455 (P09). -/
  | depositAccounts
  /-- Property in a safe-deposit box, 488.460 (P10). -/
  | safeDepositBox
  /-- Accounts receivable or general intangibles, 488.470 (P11). -/
  | accountsReceivableOrIntangibles
  /-- Final money judgments, 488.480 (P12). -/
  | finalMoneyJudgments
  /-- Defendant's interest in personal property in a decedent's estate, 488.485 (P13). -/
  | decedentEstateInterest
  /-- Any property type not listed in subdivision (a). -/
  | otherProperty
  deriving DecidableEq, Repr

/-- Facts about a levy by a registered process server under a writ of attachment. -/
structure Case where
  /-- Type of property levied on (P01). -/
  property : PropertyKind := PropertyKind.realProperty
  /-- Before levying, a copy of the writ was deposited with the levying officer (P14). -/
  writCopyDepositedBeforeLevy : Bool := false
  /-- Before levying, the Gov. Code 26721 fee was deposited with the levying officer (P14). -/
  feeDepositedBeforeLevy : Bool := false
  /-- Court days after the levy on which the writ of attachment was filed with the levying officer; none if never filed (P19). -/
  writFiledAfterCourtDays : Option Nat := none
  /-- Court days after levy on which the process server's proof of service stating manner of levy was filed; none if never (P20). -/
  proofOfLevyFiledAfterCourtDays : Option Nat := none
  /-- Court days after levy on which proof of service of the writ copy and notice of attachment on other persons (Article 2) was filed; none if never (P21). -/
  proofOfServiceOnOthersFiledAfterCourtDays : Option Nat := none
  /-- Court days after levy on which written instructions required by 488.030 were filed; none if never (P22). -/
  writtenInstructionsFiledAfterCourtDays : Option Nat := none
  deriving DecidableEq, Repr

-- Helper: (a) "A registered process server may levy under a writ of attachment on the following
-- types of property" (the twelve listed kinds). Anything else is not covered by this section.
def listedProperty (p : PropertyKind) : Bool :=
  match p with
  | PropertyKind.otherProperty => false
  | _ => true

-- Helper: (d) "Within five court days after levy under this section, all of the following shall
-- be filed with the levying officer". Day 5 is in time; never filed is not.
def filedInTime (d : Option Nat) : Bool :=
  match d with
  | some n => decide (n ≤ 5)
  | none => false

/-- 1 if the process server's levy is effective, 0 if it is ineffective: the property must be of a listed type (not otherProperty), the writ copy and fee must be deposited before levy (P14), and all four items must be filed within five court days after levy (P18-P22, P24). Does NOT cover the levying officer's liability (P25-P26), or recoverability of the fee (P27). -/
-- "(b) Before levying under the writ of attachment, the registered process server shall cause to
-- be deposited with the levying officer a copy of the writ and the fee ..." "(e) ... If the
-- registered process server does not comply with subdivisions (b) and (d), the levy is
-- ineffective".
-- Reading: failing EITHER (b) or (d) makes the levy ineffective (see the open points above).
def levyIsEffective (c : Case) : Nat :=
  if listedProperty c.property &&
     c.writCopyDepositedBeforeLevy && c.feeDepositedBeforeLevy &&
     filedInTime c.writFiledAfterCourtDays &&
     filedInTime c.proofOfLevyFiledAfterCourtDays &&
     filedInTime c.proofOfServiceOnOthersFiledAfterCourtDays &&
     filedInTime c.writtenInstructionsFiledAfterCourtDays
  then 1 else 0

-- Tests
def okLevy : Case :=
  { property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true,
    feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 5,
    proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 5,
    writtenInstructionsFiledAfterCourtDays := some 5 }

#guard levyIsEffective okLevy == 1
#guard levyIsEffective { okLevy with writFiledAfterCourtDays := some 0 } == 1
#guard levyIsEffective { okLevy with writFiledAfterCourtDays := some 6 } == 0
#guard levyIsEffective { okLevy with proofOfLevyFiledAfterCourtDays := some 6 } == 0
#guard levyIsEffective { okLevy with proofOfServiceOnOthersFiledAfterCourtDays := some 6 } == 0
#guard levyIsEffective { okLevy with writtenInstructionsFiledAfterCourtDays := some 6 } == 0
#guard levyIsEffective { okLevy with writtenInstructionsFiledAfterCourtDays := none } == 0
#guard levyIsEffective { okLevy with property := PropertyKind.otherProperty } == 0
#guard levyIsEffective { okLevy with property := PropertyKind.decedentEstateInterest } == 1
#guard levyIsEffective { okLevy with feeDepositedBeforeLevy := false } == 0
#guard levyIsEffective { okLevy with writCopyDepositedBeforeLevy := false } == 0
#guard levyIsEffective {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all filed on day 5 (P01 P02 P14 P18): within five court days includes day 5
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 5, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 5, writtenInstructionsFiledAfterCourtDays := some 5} == 1)

-- all filed on day 4 (P14 P18): one under the limit
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 4, proofOfLevyFiledAfterCourtDays := some 4, proofOfServiceOnOthersFiledAfterCourtDays := some 4, writtenInstructionsFiledAfterCourtDays := some 4} == 1)

-- all filed on day 0 (P14 P18): same day is within five court days
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 0, proofOfLevyFiledAfterCourtDays := some 0, proofOfServiceOnOthersFiledAfterCourtDays := some 0, writtenInstructionsFiledAfterCourtDays := some 0} == 1)

-- writ filed day 6 (P18 P19 P24): one over the limit, (d) not met
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 6, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 5, writtenInstructionsFiledAfterCourtDays := some 5} == 0)

-- proof of levy filed day 6 (P18 P20 P24): late
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 5, proofOfLevyFiledAfterCourtDays := some 6, proofOfServiceOnOthersFiledAfterCourtDays := some 5, writtenInstructionsFiledAfterCourtDays := some 5} == 0)

-- proof of service on others filed day 6 (P18 P21 P24): late
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 5, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 6, writtenInstructionsFiledAfterCourtDays := some 5} == 0)

-- instructions filed day 6 (P18 P22 P24): late
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 5, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 5, writtenInstructionsFiledAfterCourtDays := some 6} == 0)

-- writ never filed (P19 P24): item missing
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := none, proofOfLevyFiledAfterCourtDays := some 1, proofOfServiceOnOthersFiledAfterCourtDays := some 1, writtenInstructionsFiledAfterCourtDays := some 1} == 0)

-- instructions never filed (P22 P24): item missing
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 1, proofOfLevyFiledAfterCourtDays := some 1, proofOfServiceOnOthersFiledAfterCourtDays := some 1, writtenInstructionsFiledAfterCourtDays := none} == 0)

-- fee not deposited (P14 P24): (b) not complied with
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := false, writFiledAfterCourtDays := some 1, proofOfLevyFiledAfterCourtDays := some 1, proofOfServiceOnOthersFiledAfterCourtDays := some 1, writtenInstructionsFiledAfterCourtDays := some 1} == 0)

-- writ copy not deposited (P14 P24): (b) not complied with
#guard (levyIsEffective {property := PropertyKind.realProperty, writCopyDepositedBeforeLevy := false, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 1, proofOfLevyFiledAfterCourtDays := some 1, proofOfServiceOnOthersFiledAfterCourtDays := some 1, writtenInstructionsFiledAfterCourtDays := some 1} == 0)

-- unlisted property (P01): server may levy only on listed types
#guard (levyIsEffective {property := PropertyKind.otherProperty, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 1, proofOfLevyFiledAfterCourtDays := some 1, proofOfServiceOnOthersFiledAfterCourtDays := some 1, writtenInstructionsFiledAfterCourtDays := some 1} == 0)

-- deposit accounts, compliant (P09 P14 P18): listed type, all timely
#guard (levyIsEffective {property := PropertyKind.depositAccounts, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 5, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 5, writtenInstructionsFiledAfterCourtDays := some 5} == 1)

-- decedent estate, mixed days (P13 P14 P18): all within five court days
#guard (levyIsEffective {property := PropertyKind.decedentEstateInterest, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 0, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 3, writtenInstructionsFiledAfterCourtDays := some 1} == 1)

-- safe deposit box, compliant (P10 P14 P18): listed type, all timely
#guard (levyIsEffective {property := PropertyKind.safeDepositBox, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := true, writFiledAfterCourtDays := some 4, proofOfLevyFiledAfterCourtDays := some 4, proofOfServiceOnOthersFiledAfterCourtDays := some 4, writtenInstructionsFiledAfterCourtDays := some 4} == 1)

-- vehicles, fee missing and writ late (P06 P14 P18 P24): both (b) and (d) fail
#guard (levyIsEffective {property := PropertyKind.vehiclesAsEquipment, writCopyDepositedBeforeLevy := true, feeDepositedBeforeLevy := false, writFiledAfterCourtDays := some 6, proofOfLevyFiledAfterCourtDays := some 2, proofOfServiceOnOthersFiledAfterCourtDays := some 2, writtenInstructionsFiledAfterCourtDays := some 2} == 0)

-- nothing done (P14 P18 P24): no deposit, nothing filed
#guard (levyIsEffective {property := PropertyKind.equipmentGoingBusiness} == 0)

-- farm inventory, all items day 5 but no deposits (P07 P14 P24): (b) not complied with
#guard (levyIsEffective {property := PropertyKind.farmProductsInventory, writFiledAfterCourtDays := some 5, proofOfLevyFiledAfterCourtDays := some 5, proofOfServiceOnOthersFiledAfterCourtDays := some 5, writtenInstructionsFiledAfterCourtDays := some 5} == 0)

end CaliforniaLaw.CCP.S488_080
