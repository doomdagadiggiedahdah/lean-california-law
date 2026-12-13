/-!
# Business and Professions Code § 17537.6

Status: **passed with doubts**

## The law

Stats. 1987, Ch. 974, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) It is unlawful for any person to make any untrue or misleading statements in any manner in connection with the offering or performance of a homestead filing service.

**P02** For the purpose of this section, an “untrue or misleading statement” means and includes any representation that any of the following is true:

**P03** (1) The preparation or recordation of a homestead declaration will in any manner prevent the forced sale of a judgment debtor’s dwelling.

**P04** (2) The preparation
or recordation of a homestead declaration will prevent the foreclosure of a mortgage, deed of trust, or mechanic’s lien.

**P05** (3) Any of the provisions relating to the homestead exemption set forth in Article 4 (commencing with Section 704.710) of Chapter 4 of Division 2 of Title 9 of Part 2 of the Code of Civil Procedure are available only to persons who prepare or record a homestead declaration.

**P06** (4) A homestead declaration is in any way related to the obtaining of any applicable homeowner’s exemption to real property taxes.

**P07** (5) The preparation or recordation of a homestead declaration is required by law in any manner.

**P08** (6) The offeror of the homestead filing service has a file or record covering a person to whom a solicitation is made.

**P09** (7) The offeror of the homestead filing service is, or is affiliated with, any charitable or public service entity unless the offeror is, or is affiliated with, a charitable organization which has qualified for a tax exemption under Section 501(c)(3) of the Internal Revenue Code.

**P10** (8) The offeror of the homestead filing service is, or is affiliated with, any governmental entity.

**P11** A violation of this paragraph includes, but is not limited to, the following:

**P12** (A) The misleading use of any governmental seal, emblem, or other similar symbol.

**P13** (B) The use of a business name including the word “homestead” and the word “agency,” “bureau,” “department,” “division,” “federal,” “state,” “county,” “city,” “municipal,” “California,” or “United States,” or the name of any
city, county, city and county, or any governmental entity.

**P14** (C) The use of an envelope that simulates an envelope containing a government check, tax bill, or government notice or an envelope which otherwise has the capacity to be confused with, or mistaken for, an envelope sent by a governmental entity.

**P15** (b) (1) It is unlawful to offer to perform a homestead filing service without making the following disclosure:

**P16** THIS HOMESTEAD FILING SERVICE IS NOT ASSOCIATED WITH ANY GOVERNMENT AGENCY.

**P17** YOU DO NOT HAVE TO RECORD A HOMESTEAD DECLARATION.

**P18** RECORDING A HOMESTEAD DECLARATION DOES NOT PROTECT YOUR HOME AGAINST FORCED SALE BY A CREDITOR.

**P19** YOU MAY WISH TO CONSULT A LAWYER ABOUT THE BENEFITS OF RECORDING A HOMESTEAD DECLARATION.

**P20** IF YOU WANT TO RECORD A HOMESTEAD, YOU CAN FILL OUT A HOMESTEAD DECLARATION FORM BY YOURSELF, HAVE YOUR SIGNATURE NOTARIZED, AND HAVE THE FORM RECORDED BY THE COUNTY RECORDER.

**P21** (2) The disclosure specified in paragraph (1) shall be placed at the top of each page of every advertisement or promotional material disseminated by an offeror of a homestead filing service and shall be printed in 12-point boldface type enclosed in a box formed by a heavy line.

**P22** (3) The disclosure specified in paragraph (1) shall be recited at the beginning of every oral solicitation and every broadcast advertisement and shall be delivered in printed form as prescribed by paragraph (2) before the time each person who responds to the oral solicitation or broadcast advertisement is obligated to pay for any service.

**P23** (c) In addition to any other service, every offeror of a homestead filing service shall deliver each notarized homestead declaration to the appropriate county recorder for recordation as soon as needed or required by a homestead declarant, but no later than 10 days after the homestead declaration is notarized.

**P24** The offeror of the homestead filing service shall pay all fees charged in connection with the notarization and recordation of the homestead declaration.

**P25** (d) No offeror of a homestead filing service shall charge, demand, or collect any money until after the homestead declaration is recorded.

**P26** The total amount charged, demanded, or collected by an offeror of a homestead filing service, including all fees for notarization and recordation, shall not exceed twenty-five dollars ($25).

**P27** (e) For the purposes of this section,
the following definitions apply:

**P28** (1) “Homestead filing service” means any service performed or offered to be performed for compensation in connection with the preparation or completion of a homestead declaration or in connection with the assistance in any manner of another person to prepare or complete a homestead declaration. “Homestead filing service” does not include any service performed by an attorney at law authorized to practice in this state for a client who has retained that attorney or an employee of that attorney acting under the attorney’s direction and supervision.

**P29** (2) A “homestead declaration” has the meaning described in Article 5 (commencing with Section 704.910) of Chapter 4 of Division 2 of Title 9 of Part 2 of the Code of Civil Procedure.
-/

/-!
## Doubts

- P01 bans ANY untrue or misleading statement, and the P02 list only 'means and includes'. RepKind.other has no field saying whether the statement was untrue or misleading, so a false statement outside the list can't be recorded as unlawful (or would make every 'other' statement unlawful). For example: A homestead filing service falsely tells prospects that its fee is refundable, or that it is 'licensed by the county recorder' in a way that doesn't fit the governmental-affiliation category. Under P01 that is an untrue statement and unlawful. The facts can only record kind=other, with no way to mark it untrue.
-/

/-!
## Choices made where the text is open

- P22: Is the printed copy required when nobody responds to an oral or broadcast solicitation? Modelled as required (flag must be true).
- P03-P09: A listed representation is treated as untrue or misleading whatever the facts ("any representation that ... is true"). A court may read it as only false statements.
- P11-P14: The government-look examples (seal, business name, envelope) are folded into one kind, so "misleading use" of a seal is not tested separately. The header has no flag for it.
- P23: "As soon as needed" depends on the declarant's earlier need; modelled with the header's number of days. Days are whole days.
- P25: "Until after the declaration is recorded" is read from the header's moneyTakenBeforeRecording flag only.
- P09: Does "affiliated with a charitable organization" also cover a public service entity that is not a 501(c)(3)? Modelled as only 501(c)(3) saves the statement.
- P26: The $25 cap is per declarant ("shall not exceed"), exactly 2500 cents is allowed.
- The in-force date is unknown (1987-1989), so which version applies is not checked.
- Whether a printed communication that also is oral/broadcast-like content needs both sets of P21 and P22 requirements is left out; each communication is tested only on its own medium's rules.
- Whether a declarant's "needed" date of 0 days (same-day need) makes any delivery after notarization late is left out.
- Whether a "listed kind" representation that happens to be literally true in some situation (other than the 501(c)(3) exception) still counts is left out; the header treats them as untrue by definition.
-/

/-!
## Points a checker marked as unclear or missing

- P12-P14 examples are folded into governmentAffiliation and treated as per se untrue; this matches 'a violation of this paragraph includes'.
- P22 requires printed delivery only 'before the time each person who responds ... is obligated to pay'. There is no fact for whether anyone responded or became obligated to pay, so an oral or broadcast solicitation that was properly recited but drew no response (no printed copy owed) is still counted as a violation when printedCopyBeforeObligationToPay is false.
- P24 requires the offeror to pay fees 'charged'. When no notarization or recordation fee has been charged yet, the default offerorPaidAllFees := false counts a violation; the facts can't express 'no fees charged yet' apart from setting the flag true.
-/

namespace CaliforniaLaw.BPC.S17537_6

/-- Kind of representation made (P03-P14). -/
inductive RepKind where
  /-- Recording a homestead declaration will prevent forced sale of a judgment debtor's dwelling (P03). -/
  | preventsForcedSale
  /-- It will prevent foreclosure of mortgage, deed of trust or mechanic's lien (P04). -/
  | preventsForeclosure
  /-- Homestead exemption provisions are available only to those who prepare/record a declaration (P05). -/
  | exemptionOnlyForFilers
  /-- A declaration relates to the homeowner's property tax exemption (P06). -/
  | relatedToPropertyTaxExemption
  /-- Preparation or recordation is required by law (P07). -/
  | requiredByLaw
  /-- Offeror has a file or record on the solicited person (P08). -/
  | hasFileOnPerson
  /-- Offeror is or is affiliated with a charitable or public service entity (P09). -/
  | charitableOrPublicServiceAffiliation
  /-- Offeror is or is affiliated with a governmental entity, including misleading seals, government-like business names, or government-like envelopes (P10-P14). -/
  | governmentAffiliation
  /-- Any other representation. -/
  | other
  deriving DecidableEq, Repr

/-- One representation made in connection with offering or performing the service. -/
structure Representation where
  /-- Kind of representation. -/
  kind : RepKind := RepKind.other
  /-- P09: for charitable/public-service affiliation, the offeror really is, or is affiliated with, a charitable organization qualified under IRC 501(c)(3). -/
  offerorIs501c3 : Bool := false
  /-- For kind other only: the statement is in fact untrue or misleading (P01, which bans any such statement). Ignored for the listed kinds, which are untrue or misleading by definition (P02). -/
  otherIsUntrueOrMisleading : Bool := false
  deriving DecidableEq, Repr

/-- Medium of one advertisement or solicitation (P21-P22). -/
inductive Medium where
  /-- Printed advertisement or promotional material. -/
  | printed
  /-- Oral solicitation. -/
  | oral
  /-- Broadcast advertisement. -/
  | broadcast
  deriving DecidableEq, Repr

/-- One advertisement, promotion or solicitation. -/
structure Communication where
  /-- Medium. -/
  medium : Medium := Medium.printed
  /-- P16-P20: the full required five-sentence disclosure is given with the exact wording. -/
  hasFullDisclosure : Bool := false
  /-- P21: (printed) the disclosure is at the top of each page. -/
  atTopOfEveryPage : Bool := false
  /-- P21: (printed) disclosure is in 12-point boldface type enclosed in a box formed by a heavy line. -/
  twelvePointBoldBoxed : Bool := false
  /-- P22: (oral/broadcast) disclosure was recited at the beginning. -/
  recitedAtBeginning : Bool := false
  /-- P22: (oral/broadcast) the disclosure was delivered in printed form per P21 before each responding person was obligated to pay. -/
  printedCopyBeforeObligationToPay : Bool := false
  deriving DecidableEq, Repr

/-- One notarized homestead declaration handled for one declarant. -/
structure Declaration where
  /-- P23: days from notarization until delivered to the county recorder; none if not delivered. -/
  deliveredAfterDays : Option Nat := none
  /-- P23: whole days since notarization, used when not yet delivered. -/
  daysSinceNotarized : Nat := 0
  /-- P23: if the declarant needed or required recordation sooner, the number of days after notarization by which delivery was needed; none if no earlier need. The deadline is the earlier of this and 10 days. -/
  declarantNeededWithinDays : Option Nat := none
  /-- P24: the offeror paid all notarization and recordation fees. -/
  offerorPaidAllFees : Bool := false
  /-- P25: the declaration has been recorded. -/
  recorded : Bool := false
  /-- P25: the offeror charged, demanded or collected any money from this declarant before recording. -/
  moneyTakenBeforeRecording : Bool := false
  /-- P26: total cents charged, demanded or collected from this one declarant, including notarization and recording fees. -/
  totalChargedCents : Nat := 0
  deriving DecidableEq, Repr

/-- One offeror of a possible homestead filing service. -/
structure Case where
  /-- P28: the service is performed or offered for compensation in connection with preparing/completing or assisting with a homestead declaration. -/
  forCompensation : Bool := true
  /-- P28: the service is performed by an attorney licensed in California for a retained client, or the attorney's supervised employee (excluded). -/
  byRetainedAttorneyOrEmployee : Bool := false
  /-- P01-P14: representations made. -/
  representations : List Representation := []
  /-- P15-P22: advertisements, promotions and solicitations made. -/
  communications : List Communication := []
  /-- P23-P26: one entry per declarant's declaration. -/
  declarations : List Declaration := []
  deriving DecidableEq, Repr

-- "'Homestead filing service' means any service performed or offered to be performed for
--  compensation ... does not include any service performed by an attorney at law ..."
def isService (c : Case) : Bool := c.forCompensation && !c.byRetainedAttorneyOrEmployee

-- "an 'untrue or misleading statement' means and includes any representation that any of
--  the following is true: ..." The listed kinds are untrue by definition. P09: charitable
--  affiliation is misleading "unless the offeror is, or is affiliated with, a charitable
--  organization which has qualified for a tax exemption under Section 501(c)(3)".
def isUntrue (r : Representation) : Bool :=
  match r.kind with
  | RepKind.preventsForcedSale => true
  | RepKind.preventsForeclosure => true
  | RepKind.exemptionOnlyForFilers => true
  | RepKind.relatedToPropertyTaxExemption => true
  | RepKind.requiredByLaw => true
  | RepKind.hasFileOnPerson => true
  | RepKind.charitableOrPublicServiceAffiliation => !r.offerorIs501c3
  | RepKind.governmentAffiliation => true
  | RepKind.other => r.otherIsUntrueOrMisleading

/-- Number of representations that are untrue or misleading under (a). 0 if the offeror is not a homestead filing service. -/
-- "(a) It is unlawful for any person to make any untrue or misleading statements in any
--  manner in connection with the offering or performance of a homestead filing service."
def unlawfulStatementCount (c : Case) : Nat :=
  if isService c then (c.representations.filter isUntrue).length else 0

-- "(b)(1) ... without making the following disclosure" (all five sentences);
-- "(2) ... placed at the top of each page ... 12-point boldface type enclosed in a box formed by a heavy line";
-- "(3) ... recited at the beginning of every oral solicitation and every broadcast
--  advertisement and shall be delivered in printed form ... before the time each person
--  who responds ... is obligated to pay".
def disclosureViolates (m : Communication) : Bool :=
  !m.hasFullDisclosure ||
    (match m.medium with
     | Medium.printed => !(m.atTopOfEveryPage && m.twelvePointBoldBoxed)
     | Medium.oral => !(m.recitedAtBeginning && m.printedCopyBeforeObligationToPay)
     | Medium.broadcast => !(m.recitedAtBeginning && m.printedCopyBeforeObligationToPay))

/-- Number of communications that lack the required disclosure or its required form/placement/delivery under (b). 0 if not a homestead filing service. -/
def disclosureViolationCount (c : Case) : Nat :=
  if isService c then (c.communications.filter disclosureViolates).length else 0

-- "as soon as needed or required by a homestead declarant, but no later than 10 days
--  after the homestead declaration is notarized": deadline is the earlier of the two.
def deadlineDays (d : Declaration) : Nat :=
  match d.declarantNeededWithinDays with
  | none => 10
  | some n => Nat.min n 10

def lateDelivery (d : Declaration) : Bool :=
  match d.deliveredAfterDays with
  | some k => decide (deadlineDays d < k)
  | none => decide (deadlineDays d < d.daysSinceNotarized)

-- (c) late delivery; "shall pay all fees charged in connection with the notarization and
--  recordation"; (d) "No offeror ... shall charge, demand, or collect any money until after
--  the homestead declaration is recorded"; "shall not exceed twenty-five dollars ($25)".
def declarationViolates (d : Declaration) : Bool :=
  lateDelivery d || !d.offerorPaidAllFees || d.moneyTakenBeforeRecording
    || decide (2500 < d.totalChargedCents)

/-- Number of declarations for which the offeror broke (c) or (d): late delivery (over 10 days after notarization, or over the declarant's earlier needed number of days), fees unpaid, money taken before recording, or total over $25 (2500 cents). 0 if not a homestead filing service. -/
def declarationViolationCount (c : Case) : Nat :=
  if isService c then (c.declarations.filter declarationViolates).length else 0

def okDecl : Declaration := { deliveredAfterDays := some 0, offerorPaidAllFees := true, recorded := true }
def withDecl (d : Declaration) : Case := { declarations := [d] }
def okComm : Communication :=
  { hasFullDisclosure := true, atTopOfEveryPage := true, twelvePointBoldBoxed := true }

#guard unlawfulStatementCount { representations := [{ kind := RepKind.preventsForcedSale }] } == 1
#guard unlawfulStatementCount { representations := [{ kind := RepKind.charitableOrPublicServiceAffiliation, offerorIs501c3 := true }] } == 0
#guard unlawfulStatementCount { representations := [{ kind := RepKind.charitableOrPublicServiceAffiliation }] } == 1
#guard unlawfulStatementCount { representations := [{ kind := RepKind.governmentAffiliation, offerorIs501c3 := true }] } == 1
#guard unlawfulStatementCount { representations := [{}] } == 0
#guard unlawfulStatementCount { representations := [{ otherIsUntrueOrMisleading := true }] } == 1
#guard unlawfulStatementCount { byRetainedAttorneyOrEmployee := true, representations := [{ kind := RepKind.requiredByLaw }] } == 0
#guard unlawfulStatementCount { forCompensation := false, representations := [{ kind := RepKind.requiredByLaw }] } == 0
#guard disclosureViolationCount { communications := [okComm] } == 0
#guard disclosureViolationCount { communications := [{ okComm with twelvePointBoldBoxed := false }] } == 1
#guard disclosureViolationCount { communications := [{ okComm with hasFullDisclosure := false }] } == 1
#guard disclosureViolationCount { communications := [{ medium := Medium.oral, hasFullDisclosure := true, recitedAtBeginning := true, printedCopyBeforeObligationToPay := true }] } == 0
#guard disclosureViolationCount { communications := [{ medium := Medium.broadcast, hasFullDisclosure := true, recitedAtBeginning := true }] } == 1
#guard declarationViolationCount (withDecl okDecl) == 0
#guard declarationViolationCount (withDecl { okDecl with deliveredAfterDays := some 10 }) == 0
#guard declarationViolationCount (withDecl { okDecl with deliveredAfterDays := some 11 }) == 1
#guard declarationViolationCount (withDecl { okDecl with declarantNeededWithinDays := some 5, deliveredAfterDays := some 5 }) == 0
#guard declarationViolationCount (withDecl { okDecl with declarantNeededWithinDays := some 5, deliveredAfterDays := some 6 }) == 1
#guard declarationViolationCount (withDecl { okDecl with declarantNeededWithinDays := some 15, deliveredAfterDays := some 11 }) == 1
#guard declarationViolationCount (withDecl { okDecl with deliveredAfterDays := none, daysSinceNotarized := 10 }) == 0
#guard declarationViolationCount (withDecl { okDecl with deliveredAfterDays := none, daysSinceNotarized := 11 }) == 1
#guard declarationViolationCount (withDecl { okDecl with totalChargedCents := 2500 }) == 0
#guard declarationViolationCount (withDecl { okDecl with totalChargedCents := 2501 }) == 1
#guard declarationViolationCount (withDecl { okDecl with offerorPaidAllFees := false }) == 1
#guard declarationViolationCount (withDecl { okDecl with moneyTakenBeforeRecording := true }) == 1
#guard declarationViolationCount { byRetainedAttorneyOrEmployee := true, declarations := [{}] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- forced-sale claim (P01 P02 P03): claiming recording prevents forced sale is untrue by definition
#guard (unlawfulStatementCount { representations := [{ kind := RepKind.preventsForcedSale }] } == 1)

-- all eight listed claims (P02 P03 P04 P05 P06 P07 P08 P09 P10): each listed representation counts once; offeror is not a 501(c)(3)
#guard (unlawfulStatementCount { representations := [{ kind := RepKind.preventsForcedSale }, { kind := RepKind.preventsForeclosure }, { kind := RepKind.exemptionOnlyForFilers }, { kind := RepKind.relatedToPropertyTaxExemption }, { kind := RepKind.requiredByLaw }, { kind := RepKind.hasFileOnPerson }, { kind := RepKind.charitableOrPublicServiceAffiliation }, { kind := RepKind.governmentAffiliation }] } == 8)

-- charitable claim with and without 501(c)(3) (P09): the unless-clause takes out real 501(c)(3) affiliation only
#guard (unlawfulStatementCount { representations := [{ kind := RepKind.charitableOrPublicServiceAffiliation, offerorIs501c3 := true }] } == 0 && unlawfulStatementCount { representations := [{ kind := RepKind.charitableOrPublicServiceAffiliation, offerorIs501c3 := false }] } == 1)

-- government claim, offeror is 501(c)(3) (P09 P10): the 501(c)(3) exception is only in paragraph (7), not (8)
#guard (unlawfulStatementCount { representations := [{ kind := RepKind.governmentAffiliation, offerorIs501c3 := true }] } == 1)

-- other statement true or untrue (P01): (a) bans any untrue or misleading statement; a true one is not banned
#guard (unlawfulStatementCount { representations := [{ kind := RepKind.other, otherIsUntrueOrMisleading := true }] } == 1 && unlawfulStatementCount { representations := [{ kind := RepKind.other, otherIsUntrueOrMisleading := false }] } == 0)

-- retained attorney makes listed claims (P28): attorney work for a retained client is not a homestead filing service
#guard (unlawfulStatementCount { byRetainedAttorneyOrEmployee := true, representations := [{ kind := RepKind.preventsForcedSale }, { kind := RepKind.requiredByLaw }] } == 0)

-- no compensation (P28): service must be for compensation to be a homestead filing service
#guard (unlawfulStatementCount { forCompensation := false, representations := [{ kind := RepKind.preventsForcedSale }] } == 0)

-- printed ad fully compliant (P15 P21): disclosure present, at top of each page, 12-point bold boxed
#guard (disclosureViolationCount { communications := [{ medium := Medium.printed, hasFullDisclosure := true, atTopOfEveryPage := true, twelvePointBoldBoxed := true }] } == 0)

-- printed ad wrong format or placement (P21): both top-of-page and 12-point boxed are required
#guard (disclosureViolationCount { communications := [{ medium := Medium.printed, hasFullDisclosure := true, atTopOfEveryPage := true, twelvePointBoldBoxed := false }] } == 1 && disclosureViolationCount { communications := [{ medium := Medium.printed, hasFullDisclosure := true, atTopOfEveryPage := false, twelvePointBoldBoxed := true }] } == 1)

-- printed ad without disclosure (P15): offering without the disclosure is unlawful
#guard (disclosureViolationCount { communications := [{ medium := Medium.printed, hasFullDisclosure := false, atTopOfEveryPage := true, twelvePointBoldBoxed := true }] } == 1)

-- oral solicitation compliant (P15 P22): recited at beginning and printed copy given before obligation to pay
#guard (disclosureViolationCount { communications := [{ medium := Medium.oral, hasFullDisclosure := true, recitedAtBeginning := true, printedCopyBeforeObligationToPay := true }] } == 0)

-- broadcast without printed copy (P22): printed form must be delivered before payment obligation
#guard (disclosureViolationCount { communications := [{ medium := Medium.broadcast, hasFullDisclosure := true, recitedAtBeginning := true, printedCopyBeforeObligationToPay := false }] } == 1)

-- oral not recited at beginning (P22): disclosure must be recited at beginning
#guard (disclosureViolationCount { communications := [{ medium := Medium.oral, hasFullDisclosure := true, recitedAtBeginning := false, printedCopyBeforeObligationToPay := true }] } == 1)

-- mixed communications (P15 P21 P22): oral without printed copy and printed without disclosure fail; other two comply
#guard (disclosureViolationCount { communications := [{ medium := Medium.printed, hasFullDisclosure := true, atTopOfEveryPage := true, twelvePointBoldBoxed := true }, { medium := Medium.oral, hasFullDisclosure := true, recitedAtBeginning := true }, { medium := Medium.broadcast, hasFullDisclosure := true, recitedAtBeginning := true, printedCopyBeforeObligationToPay := true }, { medium := Medium.printed, atTopOfEveryPage := true, twelvePointBoldBoxed := true }] } == 2)

-- attorney communications (P15 P28): not a homestead filing service
#guard (disclosureViolationCount { byRetainedAttorneyOrEmployee := true, communications := [{ medium := Medium.printed }, { medium := Medium.oral }] } == 0)

-- delivered on day 10 (P23 P24 P25 P26): no later than 10 days; exactly $25 is not over
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 10, offerorPaidAllFees := true, recorded := true, totalChargedCents := 2500 }] } == 0)

-- delivered on day 11 (P23): later than 10 days after notarization
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 11, offerorPaidAllFees := true, recorded := true, totalChargedCents := 2000 }] } == 1)

-- declarant needed within 5 days (P23): as soon as needed by declarant, if earlier than 10 days
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 5, declarantNeededWithinDays := some 5, offerorPaidAllFees := true, recorded := true }] } == 0 && declarationViolationCount { declarations := [{ deliveredAfterDays := some 6, declarantNeededWithinDays := some 5, offerorPaidAllFees := true, recorded := true }] } == 1)

-- declarant need later than 10 days (P23): 10-day outer limit still applies
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 11, declarantNeededWithinDays := some 15, offerorPaidAllFees := true, recorded := true }] } == 1)

-- not yet delivered, day 10 and day 11 (P23): undelivered past 10 days is late
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := none, daysSinceNotarized := 10, offerorPaidAllFees := true }] } == 0 && declarationViolationCount { declarations := [{ deliveredAfterDays := none, daysSinceNotarized := 11, offerorPaidAllFees := true }] } == 1)

-- total charged 2501 cents (P26): total may not exceed $25
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 3, offerorPaidAllFees := true, recorded := true, totalChargedCents := 2501 }] } == 1)

-- money before recording / fees unpaid (P24 P25): no money before recording; offeror must pay all fees
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 3, offerorPaidAllFees := true, recorded := true, moneyTakenBeforeRecording := true, totalChargedCents := 1000 }] } == 1 && declarationViolationCount { declarations := [{ deliveredAfterDays := some 3, offerorPaidAllFees := false, recorded := true, totalChargedCents := 1000 }] } == 1)

-- several declarations, one with many faults (P23 P24 P25 P26): counted per declaration, not per fault
#guard (declarationViolationCount { declarations := [{ deliveredAfterDays := some 3, offerorPaidAllFees := true, recorded := true, totalChargedCents := 2500 }, { deliveredAfterDays := some 12, offerorPaidAllFees := false, recorded := true, moneyTakenBeforeRecording := true, totalChargedCents := 5000 }, { deliveredAfterDays := some 2, offerorPaidAllFees := false, recorded := true }] } == 2)

-- attorney declarations (P28): not a homestead filing service
#guard (declarationViolationCount { byRetainedAttorneyOrEmployee := true, declarations := [{ deliveredAfterDays := some 30, totalChargedCents := 10000 }] } == 0)

end CaliforniaLaw.BPC.S17537_6
