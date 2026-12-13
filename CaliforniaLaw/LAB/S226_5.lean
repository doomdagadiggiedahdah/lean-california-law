/-!
# Labor Code § 226.5

Status: **passed**

## The law

Stats. 1988, Ch. 96, Sec. 4. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) If a person desires to contest a citation or the proposed assessment of a civil penalty therefor, he or she shall within 15 business days after service of the citation notify the office of the Labor Commissioner which appears on the citation of his or her request for an informal hearing.

**P02** The Labor Commissioner or his or her deputy or agent shall, within 30 days, hold a hearing at the conclusion of which the citation or proposed assessment of a civil penalty shall be affirmed, modified, or dismissed.

**P03** The decision of the Labor Commissioner shall consist of a notice of findings, findings, and order which shall be served on all parties to the hearing within 15 days after the hearing by regular first-class mail at the last known address of the party on file with the Labor Commissioner.

**P04** Service shall be completed pursuant to Section 1013 of the Code of Civil Procedure.

**P05** Any amount found due by the Labor Commissioner as a result of a hearing shall become due and payable 45 days after notice of the findings and written findings and order have been mailed to the party assessed.

**P06** A writ of mandate may be taken from this finding to the appropriate superior court, as long as the party agrees to pay any judgment and costs ultimately rendered by the court against the party for the assessment.

**P07** The writ shall be taken within 45 days of service of the notice of findings, findings, and order thereon.

**P08** (b) A person to whom a citation has been issued shall, in lieu of contesting a citation pursuant to this section, transmit to the office of the Labor Commissioner designated on the citation the amount specified for the violation within 15 business days after issuance of the citation.

**P09** (c) When no petition objecting to a citation or the proposed assessment of a civil penalty is filed, a certified copy of the citation or proposed civil penalty may be filed by the Labor Commissioner in the office of the clerk or the superior court in any county in which the person assessed has or had a place of business.

**P10** The clerk, immediately upon the filing, shall enter judgment for the state against the person assessed in the amount shown on the citation or proposed assessment of a civil penalty.

**P11** (d) When findings and the order thereon are made affirming or modifying a citation or proposed assessment of a civil penalty after hearing, a certified copy of these findings and the order entered thereon may be entered by the Labor Commissioner in the office of the clerk of the superior court in any county in which the person assessed has property or in which the person assessed has or had a place of business.

**P12** The clerk, immediately upon the filing, shall enter judgment for the state against the person assessed in the amount shown on the certified order.

**P13** (e) A judgment entered pursuant to this section shall bear the same rate of interest and shall have the same effect as other judgments and be given the same preference allowed by the law on other judgments rendered for claims for taxes.

**P14** The clerk shall make no charge for the service provided by this section to be performed by him or her.
-/

/-!
## Choices made where the text is open

- P01/P08: "within 15 business days" is taken to include day 15 itself; what counts as a business day is decided outside this section (the count is given as an input).
- P09 vs P01: "no petition objecting" is not defined; it is unclear whether a hearing request is the same as a petition. I use the separate petitionFiled fact.
- P09/P11: if a writ of mandate is pending, may the clerk still enter judgment? Not stated; I ignore the writ.
- P09: (c) says "clerk or the superior court" (likely a typo for "clerk of the superior court"); I read it as clerk of the superior court.
- P09/P11: the text says the Commissioner "may" file, but the clerk "shall" enter judgment on the filing; I model the clerk's duty only when a copy was filed.
- P11: judgment after a hearing is modelled when the order affirms or modifies, and the case may also have had a petition; I did not require petitionFiled to be false there.
- P06/P07: "within 45 days of service" is taken to include day 45; whether a writ is also possible when the order dismisses the citation is not addressed.
- P02, P03, P05: the Commissioner's 30-day and 15-day deadlines and the 45-day due date have no fields in the header, so they are not modelled; the header may be missing facts (hearing date, decision date, mailing date).
- P04: "Service shall be completed pursuant to Section 1013 of the Code of Civil Procedure" depends on another section and is not modelled.
- Whether a hearing request or payment on business day 0 (same day as service/issuance) counts as "within 15 business days after"; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P09 refers to a 'petition objecting', while P01 refers to a 'request for an informal hearing'. The code keeps them as separate facts. That is a fair reading.
- 'Within 15 business days' and 'within 45 days' are coded as inclusive (≤). That is a fair reading.
- P02 (hearing within 30 days), P03 (decision served within 15 days), P05 (amount due 45 days after mailing), P13 and P14 are not modelled. No function answers those questions.
- Under P09 the Labor Commissioner 'may' file and judgment follows the filing. The code treats certifiedCopyFiled as given and does not check whether the amount was paid in lieu under P08.
-/

namespace CaliforniaLaw.LAB.S226_5

/-- Facts about one Labor Commissioner citation (P01-P14). -/
structure Case where
  /-- Business days from service of the citation until the person notified the Labor Commissioner's office on the citation of a request for an informal hearing; none if no request was made (P01). -/
  hearingRequestBusinessDays : Option Nat := none
  /-- Business days from issuance of the citation until the person transmitted the amount specified for the violation, in lieu of contesting; none if not paid (P08). -/
  payInLieuBusinessDays : Option Nat := none
  /-- The Labor Commissioner issued a decision (notice of findings, findings and order) after a hearing (P03). -/
  hearingDecisionIssued : Bool := false
  /-- Days from service of the notice of findings, findings and order until a writ of mandate was taken to the superior court; none if none taken (P07). -/
  writDaysAfterService : Option Nat := none
  /-- The party agrees to pay any judgment and costs ultimately rendered by the court against the party for the assessment (P06). -/
  agreesToPayJudgmentAndCosts : Bool := false
  /-- A petition objecting to the citation or proposed civil penalty was filed (P09). -/
  petitionFiled : Bool := false
  /-- The Labor Commissioner filed a certified copy (of the citation/proposed penalty, or after a hearing of the findings and order) with the clerk of the superior court (P09, P11). -/
  certifiedCopyFiled : Bool := false
  /-- The county of the court has a place where the person assessed has or had a place of business (P09, P11). -/
  countyHasPlaceOfBusiness : Bool := false
  /-- The county of the court is one in which the person assessed has property (P11). -/
  countyHasProperty : Bool := false
  /-- A hearing was held and the findings and order affirm or modify the citation or penalty (P11). -/
  orderAffirmsOrModifies : Bool := false
  deriving DecidableEq, Repr

/-- Whether the request for an informal hearing was timely: made within 15 business days after service of the citation (P01). false if no request was made. -/
-- (a) "he or she shall within 15 business days after service of the citation notify the office
-- of the Labor Commissioner ... of his or her request for an informal hearing."
-- Reading: exactly 15 business days is still within.
def hearingRequestTimely (c : Case) : Bool :=
  match c.hearingRequestBusinessDays with
  | some n => decide (n ≤ 15)
  | none => false

/-- Whether payment in lieu of contesting was timely: transmitted within 15 business days after issuance of the citation (P08). false if not paid. -/
-- (b) "shall, in lieu of contesting a citation pursuant to this section, transmit ... the amount
-- specified for the violation within 15 business days after issuance of the citation."
def payInLieuTimely (c : Case) : Bool :=
  match c.payInLieuBusinessDays with
  | some n => decide (n ≤ 15)
  | none => false

/-- Whether a writ of mandate to the superior court may be taken: a hearing decision was issued, the writ was taken within 45 days of service of the findings and order, and the party agrees to pay any judgment and costs (P06, P07). -/
-- (a) "A writ of mandate may be taken from this finding to the appropriate superior court, as
-- long as the party agrees to pay any judgment and costs ultimately rendered by the court
-- against the party for the assessment. The writ shall be taken within 45 days of service of
-- the notice of findings, findings, and order thereon."
def writAllowed (c : Case) : Bool :=
  c.hearingDecisionIssued && c.agreesToPayJudgmentAndCosts &&
    (match c.writDaysAfterService with
     | some n => decide (n ≤ 45)
     | none => false)

/-- Whether the clerk must enter judgment for the state: with no petition filed, a certified copy was filed in a county where the person has or had a place of business (P09, P10); or, after a hearing affirming or modifying, a certified copy of the findings and order was filed in a county where the person has property or has or had a place of business (P11, P12). -/
-- (c) "When no petition objecting to a citation ... is filed, a certified copy ... may be filed
-- ... in any county in which the person assessed has or had a place of business. The clerk,
-- immediately upon the filing, shall enter judgment for the state"
-- (d) "When findings and the order thereon are made affirming or modifying a citation ... after
-- hearing, a certified copy ... may be entered ... in any county in which the person assessed
-- has property or in which the person assessed has or had a place of business. The clerk,
-- immediately upon the filing, shall enter judgment for the state"
def clerkMustEnterJudgment (c : Case) : Bool :=
  (!c.petitionFiled && c.certifiedCopyFiled && c.countyHasPlaceOfBusiness) ||
  (c.orderAffirmsOrModifies && c.certifiedCopyFiled && (c.countyHasProperty || c.countyHasPlaceOfBusiness))

-- Tests
#guard hearingRequestTimely ({ hearingRequestBusinessDays := some 15 } : Case) = true
#guard hearingRequestTimely ({ hearingRequestBusinessDays := some 16 } : Case) = false
#guard hearingRequestTimely ({ hearingRequestBusinessDays := some 14 } : Case) = true
#guard hearingRequestTimely ({ hearingRequestBusinessDays := some 0 } : Case) = true
#guard hearingRequestTimely ({} : Case) = false
#guard payInLieuTimely ({ payInLieuBusinessDays := some 15 } : Case) = true
#guard payInLieuTimely ({ payInLieuBusinessDays := some 16 } : Case) = false
#guard payInLieuTimely ({} : Case) = false
#guard writAllowed ({ hearingDecisionIssued := true, agreesToPayJudgmentAndCosts := true, writDaysAfterService := some 45 } : Case) = true
#guard writAllowed ({ hearingDecisionIssued := true, agreesToPayJudgmentAndCosts := true, writDaysAfterService := some 46 } : Case) = false
#guard writAllowed ({ hearingDecisionIssued := true, agreesToPayJudgmentAndCosts := false, writDaysAfterService := some 10 } : Case) = false
#guard writAllowed ({ hearingDecisionIssued := false, agreesToPayJudgmentAndCosts := true, writDaysAfterService := some 10 } : Case) = false
#guard writAllowed ({ hearingDecisionIssued := true, agreesToPayJudgmentAndCosts := true } : Case) = false
#guard clerkMustEnterJudgment ({ certifiedCopyFiled := true, countyHasPlaceOfBusiness := true } : Case) = true
#guard clerkMustEnterJudgment ({ certifiedCopyFiled := true, countyHasPlaceOfBusiness := true, petitionFiled := true } : Case) = false
#guard clerkMustEnterJudgment ({ certifiedCopyFiled := true, countyHasProperty := true } : Case) = false
#guard clerkMustEnterJudgment ({ certifiedCopyFiled := true, countyHasProperty := true, orderAffirmsOrModifies := true, petitionFiled := true } : Case) = true
#guard clerkMustEnterJudgment ({ certifiedCopyFiled := false, countyHasPlaceOfBusiness := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- hearing request day 15 (P01): within 15 business days
#guard (hearingRequestTimely {hearingRequestBusinessDays := some 15} == true)

-- hearing request day 14 (P01): under limit
#guard (hearingRequestTimely {hearingRequestBusinessDays := some 14} == true)

-- hearing request day 16 (P01): over 15 business days
#guard (hearingRequestTimely {hearingRequestBusinessDays := some 16} == false)

-- no hearing request (P01): no request made
#guard (hearingRequestTimely {hearingRequestBusinessDays := none} == false)

-- pay in lieu day 15 (P08): within 15 business days after issuance
#guard (payInLieuTimely {payInLieuBusinessDays := some 15} == true)

-- pay in lieu day 14 (P08): under limit
#guard (payInLieuTimely {payInLieuBusinessDays := some 14} == true)

-- pay in lieu day 16 (P08): late
#guard (payInLieuTimely {payInLieuBusinessDays := some 16} == false)

-- not paid (P08): not paid
#guard (payInLieuTimely {} == false)

-- writ at day 45 with agreement (P06 P07): within 45 days and agrees to pay
#guard (writAllowed {hearingDecisionIssued := true, writDaysAfterService := some 45, agreesToPayJudgmentAndCosts := true} == true)

-- writ at day 44 (P07): under limit
#guard (writAllowed {hearingDecisionIssued := true, writDaysAfterService := some 44, agreesToPayJudgmentAndCosts := true} == true)

-- writ at day 46 (P07): over 45 days
#guard (writAllowed {hearingDecisionIssued := true, writDaysAfterService := some 46, agreesToPayJudgmentAndCosts := true} == false)

-- writ without agreement to pay (P06): must agree to pay judgment and costs
#guard (writAllowed {hearingDecisionIssued := true, writDaysAfterService := some 10, agreesToPayJudgmentAndCosts := false} == false)

-- writ without decision (P06): writ is taken from the finding
#guard (writAllowed {hearingDecisionIssued := false, writDaysAfterService := some 10, agreesToPayJudgmentAndCosts := true} == false)

-- no writ taken (P07): none taken
#guard (writAllowed {hearingDecisionIssued := true, agreesToPayJudgmentAndCosts := true} == false)

-- no petition, filed in place-of-business county (P09 P10): clerk shall enter judgment
#guard (clerkMustEnterJudgment {petitionFiled := false, certifiedCopyFiled := true, countyHasPlaceOfBusiness := true} == true)

-- no petition, not filed (P09 P10): judgment entered upon the filing
#guard (clerkMustEnterJudgment {petitionFiled := false, certifiedCopyFiled := false, countyHasPlaceOfBusiness := true} == false)

-- no petition, property-only county, no hearing order (P09 P11): (c) only allows a county with a place of business
#guard (clerkMustEnterJudgment {petitionFiled := false, certifiedCopyFiled := true, countyHasProperty := true} == false)

-- after hearing affirming, property county (P11 P12): (d) allows county where person has property
#guard (clerkMustEnterJudgment {petitionFiled := true, orderAffirmsOrModifies := true, certifiedCopyFiled := true, countyHasProperty := true} == true)

-- after hearing affirming, place-of-business county (P11 P12): (d) allows place of business county
#guard (clerkMustEnterJudgment {petitionFiled := true, orderAffirmsOrModifies := true, certifiedCopyFiled := true, countyHasPlaceOfBusiness := true} == true)

-- after hearing affirming, wrong county (P11): county has neither property nor place of business
#guard (clerkMustEnterJudgment {petitionFiled := true, orderAffirmsOrModifies := true, certifiedCopyFiled := true} == false)

-- petition filed, citation dismissed (P09 P11): neither (c) nor (d) applies
#guard (clerkMustEnterJudgment {petitionFiled := true, orderAffirmsOrModifies := false, certifiedCopyFiled := true, countyHasPlaceOfBusiness := true, countyHasProperty := true} == false)

end CaliforniaLaw.LAB.S226_5
