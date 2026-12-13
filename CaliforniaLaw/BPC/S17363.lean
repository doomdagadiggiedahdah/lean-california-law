/-!
# Business and Professions Code § 17363

Status: **passed**

## The law

Stats. 1984, Ch. 544, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Notwithstanding any other provision of this chapter, Sections 17361 and 17362 do not apply to any of the following:

**P02** (a) Institutional advertising directed to a general audience rather than to individual purchasers of telephone equipment.

**P03** (b) Advertising, point-of-sale advertising, catalogs for, and sales of, telephone equipment not intended for direct connection to a telephone corporation’s central switching office through the telephone corporation lines.

**P04** (c) Catalogs and equipment packages for telephone equipment which are in print or in physical production on or before November 1, 1983.

**P05** (d) Advertising by radio or television if the advertising includes a toll-free number by which a potential buyer may speak personally with a trained sales representative who orally provides the potential buyer with a disclosure statement containing both of the items required by Section 17361.

**P06** The advertiser shall file the text of this disclosure statement with the Director of Consumer Affairs and shall amend the filed statement, as needed, to conform to any changes made in the disclosure statement used by the advertiser.
-/

/-!
## Choices made where the text is open

- The last sentence says the advertiser "shall file" and "shall amend" the disclosure statement. I treated this as a condition of exemption (d), so a radio or TV ad that skips filing, or lets the filing go stale, is not exempt. It could instead be a separate duty that does not affect the exemption. Please decide.
- Exemption (b) covers "advertising, point-of-sale advertising, catalogs for, and sales of" equipment not intended for direct connection. I read "not intended for direct connection" as applying to all four items. Please confirm.
- Whether an ad is "institutional advertising directed to a general audience" is a judgment. I took it as given in the input.
- Radio/TV ad meeting (d) where the advertiser did not file the disclosure text, or did not keep the filing current: P06 imposes a duty but does not say whether failing it removes the (d) exemption.
-/

/-!
## Points a checker marked as unclear or missing

- P06 - someone could argue that filing is implicitly part of exemption (d). On the words, the condition is the 'if' clause in P05 and filing is a standalone 'shall' duty, so this is reported as a counterexample.
- P06 (filing the disclosure text with the Director and keeping it current) is treated as a separate duty, not a condition of the (d) exemption. The 'if' clause in P05 holds the conditions, so this is a fair reading.
- Exemption (a) is a single fact. The code cannot check separately that the advertising is 'institutional' and that it is aimed at a general audience.
-/

namespace CaliforniaLaw.BPC.S17363

/-- Facts about one advertisement, catalog or sale of telephone equipment. -/
structure Case where
  /-- Institutional advertising directed to a general audience rather than to individual purchasers of telephone equipment (P02). -/
  institutionalGeneralAudience : Bool := false
  /-- Item is advertising, point-of-sale advertising, a catalog, or a sale of telephone equipment (P03). -/
  isAdOrCatalogOrSaleOfEquipment : Bool := false
  /-- The telephone equipment is intended for direct connection to a telephone corporation's central switching office through its lines (P03). -/
  intendedForDirectConnection : Bool := false
  /-- Item is a catalog or equipment package for telephone equipment (P04). -/
  isCatalogOrEquipmentPackage : Bool := false
  /-- That catalog or package was in print or in physical production on or before November 1, 1983 (P04). -/
  inPrintOrProductionByNov1983 : Bool := false
  /-- Advertising is by radio or television (P05). -/
  isRadioOrTv : Bool := false
  /-- The ad includes a toll-free number to speak personally with a trained sales representative (P05). -/
  tollFreeNumberToTrainedRep : Bool := false
  /-- The representative orally provides a disclosure statement containing both items required by Section 17361 (P05). -/
  repOrallyGivesFullDisclosure : Bool := false
  /-- Advertiser filed the text of the disclosure statement with the Director of Consumer Affairs (P06). -/
  textFiledWithDirector : Bool := false
  /-- Advertiser amended the filed statement as needed to match changes in the statement in use (P06). -/
  filingKeptCurrent : Bool := true
  deriving DecidableEq, Repr

/-- True if Sections 17361 and 17362 do not apply to this item because one of exemptions (a)-(d) is met. Does NOT cover what those sections require. -/
-- "Notwithstanding any other provision of this chapter, Sections 17361 and 17362 do not apply to
-- any of the following:" -- the four exemptions are alternatives (or).
-- (a) "Institutional advertising directed to a general audience rather than to individual purchasers"
-- (b) "Advertising, point-of-sale advertising, catalogs for, and sales of, telephone equipment not
--      intended for direct connection to a telephone corporation's central switching office"
-- (c) "Catalogs and equipment packages ... in print or in physical production on or before November 1, 1983"
-- (d) "Advertising by radio or television if the advertising includes a toll-free number ... who
--      orally provides ... a disclosure statement containing both of the items required by Section 17361."
-- The "if" clause of (d) holds the conditions. "The advertiser shall file ... and shall amend the filed
-- statement" is a separate duty, not a condition, so filing facts are not tested here.
def exemptFrom17361And17362 (c : Case) : Bool :=
  c.institutionalGeneralAudience
  || (c.isAdOrCatalogOrSaleOfEquipment && !c.intendedForDirectConnection)
  || (c.isCatalogOrEquipmentPackage && c.inPrintOrProductionByNov1983)
  || (c.isRadioOrTv && c.tollFreeNumberToTrainedRep && c.repOrallyGivesFullDisclosure)

#guard exemptFrom17361And17362 {} == false
#guard exemptFrom17361And17362 { institutionalGeneralAudience := true } == true
#guard exemptFrom17361And17362 { isAdOrCatalogOrSaleOfEquipment := true } == true
#guard exemptFrom17361And17362 { isAdOrCatalogOrSaleOfEquipment := true, intendedForDirectConnection := true } == false
#guard exemptFrom17361And17362 { intendedForDirectConnection := false } == false
#guard exemptFrom17361And17362 { isCatalogOrEquipmentPackage := true, inPrintOrProductionByNov1983 := true } == true
#guard exemptFrom17361And17362 { isCatalogOrEquipmentPackage := true, inPrintOrProductionByNov1983 := false } == false
#guard exemptFrom17361And17362 { isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true } == true
#guard exemptFrom17361And17362 { isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := false } == true
#guard exemptFrom17361And17362 { isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true, filingKeptCurrent := false } == true
#guard exemptFrom17361And17362 { isRadioOrTv := false, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true } == false
#guard exemptFrom17361And17362 { isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := false, textFiledWithDirector := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exemption facts (P01): none of (a)-(d)
#guard (exemptFrom17361And17362 {} == false)

-- institutional general audience (P02): exemption (a)
#guard (exemptFrom17361And17362 {institutionalGeneralAudience := true} == true)

-- equipment not for direct connection (P03): exemption (b)
#guard (exemptFrom17361And17362 {isAdOrCatalogOrSaleOfEquipment := true, intendedForDirectConnection := false} == true)

-- equipment for direct connection (P03): (b) requires not intended for direct connection
#guard (exemptFrom17361And17362 {isAdOrCatalogOrSaleOfEquipment := true, intendedForDirectConnection := true} == false)

-- direct connection only (P03): no exemption
#guard (exemptFrom17361And17362 {intendedForDirectConnection := true} == false)

-- catalog in print by Nov 1 1983 (P04): exemption (c), on or before
#guard (exemptFrom17361And17362 {isCatalogOrEquipmentPackage := true, inPrintOrProductionByNov1983 := true} == true)

-- catalog after Nov 1 1983 (P04): (c) requires on or before Nov 1 1983
#guard (exemptFrom17361And17362 {isCatalogOrEquipmentPackage := true, inPrintOrProductionByNov1983 := false} == false)

-- old date but not a catalog (P04): (c) covers catalogs and equipment packages only
#guard (exemptFrom17361And17362 {inPrintOrProductionByNov1983 := true} == false)

-- old catalog for direct-connection equipment (P03 P04): (c) applies even though (b) fails
#guard (exemptFrom17361And17362 {isAdOrCatalogOrSaleOfEquipment := true, intendedForDirectConnection := true, isCatalogOrEquipmentPackage := true, inPrintOrProductionByNov1983 := true} == true)

-- institutional ad for direct-connection equipment (P02 P03): (a) applies even though (b) fails
#guard (exemptFrom17361And17362 {institutionalGeneralAudience := true, isAdOrCatalogOrSaleOfEquipment := true, intendedForDirectConnection := true} == true)

-- radio with toll-free rep and full oral disclosure (P05 P06): exemption (d)
#guard (exemptFrom17361And17362 {isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true, filingKeptCurrent := true} == true)

-- radio, rep gives incomplete disclosure (P05): must contain both items
#guard (exemptFrom17361And17362 {isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := false, textFiledWithDirector := true} == false)

-- radio, no toll-free number (P05): toll-free number required
#guard (exemptFrom17361And17362 {isRadioOrTv := true, tollFreeNumberToTrainedRep := false, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true} == false)

-- not radio or TV (P05): (d) only for radio or television
#guard (exemptFrom17361And17362 {isRadioOrTv := false, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true} == false)

-- audit 1 case 0 (whole section): The 'if' clause in (d) sets out the conditions for the exemption, and all of them are met here. The filing sentence ('The advertiser shall file...') is a separate duty with no conditional wording, so failing to file breaks that duty but does not remove the exemption.
#guard (exemptFrom17361And17362 { isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := false } == true)

-- audit 1 case 1 (whole section): The 'if' clause in (d) is met in full. The duty to 'amend the filed statement, as needed' is a separate 'shall' obligation and not one of the conditions in the 'if' clause, so not keeping the filing current does not cancel the exemption.
#guard (exemptFrom17361And17362 { isRadioOrTv := true, tollFreeNumberToTrainedRep := true, repOrallyGivesFullDisclosure := true, textFiledWithDirector := true, filingKeptCurrent := false } == true)

end CaliforniaLaw.BPC.S17363
