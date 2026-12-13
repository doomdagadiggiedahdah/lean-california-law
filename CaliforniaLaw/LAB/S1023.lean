/-!
# Labor Code § 1023

Status: **passed**

## The law

Stats. 1988, Ch. 96, Sec. 5. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) If a person desires to contest a citation or the proposed assessment of a civil penalty therefor, he or she shall within 15 business days after service of the citation notify the office of the Labor Commissioner which appears on the citation of his or her request for an informal hearing.

**P02** The Labor Commissioner or his or her deputy or agent shall, within 30 days, hold a hearing at the conclusion of which the citation or proposed assessment of a civil penalty shall be affirmed, modified, or dismissed.

**P03** The decision of the Labor Commissioner shall consist of a notice of findings, findings, and order which shall be served on all parties to the hearing within 15 days after the hearing by regular first-class mail at the last known address of the party on file with the Labor Commissioner.

**P04** Service shall be completed pursuant to Section 1013 of the Code of Civil Procedure.

**P05** Any amount found due by the Labor Commissioner as a result of a hearing shall become due and payable 45 days after notice of the findings and written findings and order have been mailed to the party assessed.

**P06** A writ of mandate may be taken from that finding to the appropriate superior court, as long as the party agrees to pay any judgment and costs ultimately rendered by the court against the party for the assessment.

**P07** The writ shall be taken within 45 days of service of the notice of findings, findings, and order thereon.

**P08** (b) A person to whom a citation has been issued, shall, in lieu of contesting a citation pursuant to this section, transmit to the office of the Labor Commissioner designated on the citation the amount specified for the violation within 15 business days after issuance of the citation.

**P09** (c) When no petition objecting to a citation or the proposed assessment of a civil penalty is filed, a certified copy of the citation or proposed civil penalty may be filed by the Labor Commissioner in the office of the clerk of the superior court in any county in which the person assessed has property or in which the person assessed has or had a place of business.

**P10** The clerk, immediately upon the filing, shall enter judgment for the state against the person assessed in the amount shown on the citation or proposed assessment of a civil penalty.

**P11** (d) When findings and the order thereon are made affirming or modifying a citation or proposed assessment of a civil penalty after hearing, a certified copy of the findings and the order entered thereon may be entered by the Labor Commissioner in the office of the clerk of the superior court in any county in which the person assessed has property or in which the person assessed has or had a place of business.

**P12** The clerk, immediately upon the filing, shall enter judgment for the state against the person assessed in the amount shown on the certified order.

**P13** (e) A judgment entered pursuant to this section shall bear the same rate of interest and shall have the same effect as other judgments and be given the same preference allowed by law on other judgments rendered for claims for taxes.

**P14** The clerk shall make no charge for the service provided by this section to be performed by him or her.
-/

/-!
## Choices made where the text is open

- "Business days" is not defined here; I take the header counts as already in business days. Day 15 counts as timely.
- P02: the 30 days for the hearing has no stated start (request? service?) and no consequence for a missed deadline; not modelled.
- P05 says amounts are due 45 days after mailing; header has daysSinceMailing but no function for it, so I did not model it.
- P06/P07: the writ is judged only on the 45-day and agreement conditions, not on whether a hearing outcome exists.
- P09/P11: a hearing that dismissed the citation yields no judgment even if petitionFiled is false; the header description reads literally as "no petition filed OR affirmed/modified". Please confirm. With no hearing and a petition filed, I give no judgment.
- Whether "may be filed" with the clerk lets the Commissioner file at any time (no deadline in the text) is left as is.
- Possibly missing header fact: whether the request for hearing counts as the "petition" in P09.
- Request or payment on day 0 (the same day as service/issuance): "within 15 business days after" could be read as excluding the day itself.
- writAllowed when no writ has been taken (daysToWrit = none): whether a writ "may be taken" is undecided by the timing fact.
- writAllowed when there was no hearing outcome or the citation was dismissed: P06 refers to "that finding" of an amount due, so a writ may need an adverse finding.
- judgmentEntered when no petition was filed but the person paid in lieu (P08), or requested a hearing untimely: the section does not say how these interact.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats petitionFiled as separate from a request for an informal hearing (businessDaysToRequest). If the P01 hearing request is the 'petition objecting' in P09, then a timely request with petitionFiled=false and no outcome still yields judgment under P09 in the code. Because the text does not say whether the two are the same, this is a fair reading.
- When petitionFiled=false and outcome=dismissed, the code returns no judgment. A literal reading of P09 would allow filing the citation whenever no petition was filed, but a dismissal after a hearing makes that combination of facts inconsistent, so treating dismissal as controlling is reasonable.
- writAllowed does not check that a hearing finding exists (P06 'from that finding'). daysToWrit is measured from service of the findings, which implies they exist.
- P09/P11 say 'may' for the Commissioner's filing and 'shall' for the clerk. The code depends on certifiedCopyFiled, which is consistent with that.
- P05 (amount due and payable 45 days after mailing) has a field, daysSinceMailing, but no function uses it, so the code cannot say when an amount becomes due.
- P02 (hearing within 30 days), P03 (decision served within 15 days by first-class mail), P04 (CCP 1013 service), P13 (interest, effect and tax-claim preference) and P14 (no clerk charge) are not modeled.
- P10/P12 judgment amount (the citation amount vs. the amount in the certified order, which may be modified) is not modeled. judgmentEntered only says whether judgment is entered.
-/

namespace CaliforniaLaw.LAB.S1023

/-- Result of the informal hearing (P02). -/
inductive Outcome where
  | affirmed
  | modified
  | dismissed
  deriving DecidableEq, Repr

/-- Facts about one Labor Commissioner citation. -/
structure Case where
  /-- Business days from service of the citation until the person requested an informal hearing; none if never requested (P01). -/
  businessDaysToRequest : Option Nat := none
  /-- Business days from issuance of the citation until the person paid the specified amount; none if not paid (P08). -/
  businessDaysToPayment : Option Nat := none
  /-- Result of the hearing; none if no hearing was held (P02). -/
  outcome : Option Outcome := none
  /-- Days from service of the notice of findings, findings and order until a writ of mandate was taken; none if none taken (P07). -/
  daysToWrit : Option Nat := none
  /-- The party agrees to pay any judgment and costs ultimately rendered by the court on the assessment (P06). -/
  agreesToPayJudgment : Bool := false
  /-- A petition objecting to the citation or proposed assessment was filed (P09). -/
  petitionFiled : Bool := false
  /-- The person assessed has property in the county of the court (P09, P11). -/
  hasPropertyInCounty : Bool := false
  /-- The person assessed has or had a place of business in the county of the court (P09, P11). -/
  hasBusinessInCounty : Bool := false
  /-- The Labor Commissioner filed the certified copy of the citation/assessment, or of the findings and order, with the superior court clerk (P09, P11). -/
  certifiedCopyFiled : Bool := false
  /-- Days since notice of findings and written findings and order were mailed to the party assessed (P05). -/
  daysSinceMailing : Nat := 0
  deriving DecidableEq, Repr

/-- True if the request for an informal hearing was made within 15 business days after service (P01). Does not cover payment in lieu of contest. -/
-- "he or she shall within 15 business days after service of the citation notify the office of
-- the Labor Commissioner ... of his or her request for an informal hearing."
-- Exactly 15 is timely; 16 is late.
def requestTimely (c : Case) : Bool :=
  match c.businessDaysToRequest with
  | some n => decide (n ≤ 15)
  | none => false

/-- True if the person paid in lieu of contesting within 15 business days after issuance (P08). -/
-- "transmit to the office of the Labor Commissioner designated on the citation the amount
-- specified for the violation within 15 business days after issuance of the citation."
def paymentInLieuTimely (c : Case) : Bool :=
  match c.businessDaysToPayment with
  | some n => decide (n ≤ 15)
  | none => false

/-- True if a writ of mandate may be taken: within 45 days of service of the findings and order and the party agrees to pay any judgment and costs (P06, P07). -/
-- P06: "A writ of mandate may be taken ... as long as the party agrees to pay any judgment and
-- costs ultimately rendered by the court against the party for the assessment."
-- P07: "The writ shall be taken within 45 days of service of the notice of findings, findings,
-- and order thereon." Both conditions are required.
def writAllowed (c : Case) : Bool :=
  match c.daysToWrit with
  | some n => decide (n ≤ 45) && c.agreesToPayJudgment
  | none => false

/-- True if the clerk must enter judgment for the state: either no petition was filed, or a hearing affirmed or modified the citation; in both cases the certified copy is filed in a county where the person has property or a place of business (P09-P12). Does not cover amount or interest. -/
-- P09: "When no petition objecting ... is filed, a certified copy ... may be filed ... in any
-- county in which the person assessed has property or in which the person assessed has or had a
-- place of business. P10: The clerk, immediately upon the filing, shall enter judgment"
-- P11: "When findings and the order thereon are made affirming or modifying a citation ..."
-- Reading: a dismissed hearing outcome never yields judgment, even if no petition was filed.
def judgmentEntered (c : Case) : Bool :=
  let placeOk := c.hasPropertyInCounty || c.hasBusinessInCounty
  let basisOk :=
    match c.outcome with
    | some Outcome.affirmed => true
    | some Outcome.modified => true
    | some Outcome.dismissed => false
    | none => !c.petitionFiled
  c.certifiedCopyFiled && placeOk && basisOk

#guard requestTimely { businessDaysToRequest := some 15 } = true
#guard requestTimely { businessDaysToRequest := some 16 } = false
#guard requestTimely { businessDaysToRequest := some 14 } = true
#guard requestTimely {} = false
#guard paymentInLieuTimely { businessDaysToPayment := some 15 } = true
#guard paymentInLieuTimely { businessDaysToPayment := some 16 } = false
#guard paymentInLieuTimely {} = false
#guard writAllowed { daysToWrit := some 45, agreesToPayJudgment := true } = true
#guard writAllowed { daysToWrit := some 46, agreesToPayJudgment := true } = false
#guard writAllowed { daysToWrit := some 44, agreesToPayJudgment := true } = true
#guard writAllowed { daysToWrit := some 45, agreesToPayJudgment := false } = false
#guard writAllowed { agreesToPayJudgment := true } = false
#guard judgmentEntered { certifiedCopyFiled := true, hasPropertyInCounty := true } = true
#guard judgmentEntered { certifiedCopyFiled := true, hasBusinessInCounty := true } = true
#guard judgmentEntered { certifiedCopyFiled := true } = false
#guard judgmentEntered { hasPropertyInCounty := true } = false
#guard judgmentEntered { certifiedCopyFiled := true, hasPropertyInCounty := true, petitionFiled := true } = false
#guard judgmentEntered { certifiedCopyFiled := true, hasPropertyInCounty := true, petitionFiled := true, outcome := some Outcome.affirmed } = true
#guard judgmentEntered { certifiedCopyFiled := true, hasPropertyInCounty := true, petitionFiled := true, outcome := some Outcome.modified } = true
#guard judgmentEntered { certifiedCopyFiled := true, hasPropertyInCounty := true, petitionFiled := true, outcome := some Outcome.dismissed } = false
#guard judgmentEntered { certifiedCopyFiled := true, hasPropertyInCounty := true, outcome := some Outcome.dismissed } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- request at 15 business days (P01): within 15 business days, at the limit
#guard (requestTimely {businessDaysToRequest := some 15} == true)

-- request at 14 business days (P01): one under the limit
#guard (requestTimely {businessDaysToRequest := some 14} == true)

-- request at 16 business days (P01): one over the limit
#guard (requestTimely {businessDaysToRequest := some 16} == false)

-- no request (P01): never requested
#guard (requestTimely {businessDaysToRequest := none} == false)

-- payment at 15 business days (P08): within 15 business days, at the limit
#guard (paymentInLieuTimely {businessDaysToPayment := some 15} == true)

-- payment at 14 business days (P08): one under
#guard (paymentInLieuTimely {businessDaysToPayment := some 14} == true)

-- payment at 16 business days (P08): one over
#guard (paymentInLieuTimely {businessDaysToPayment := some 16} == false)

-- no payment (P08): not paid; a hearing request is not payment
#guard (paymentInLieuTimely {businessDaysToPayment := none, businessDaysToRequest := some 3} == false)

-- writ at 45 days with agreement (P06 P07): within 45 days, at the limit, party agrees to pay
#guard (writAllowed {outcome := some Outcome.affirmed, daysToWrit := some 45, agreesToPayJudgment := true} == true)

-- writ at 44 days with agreement (P06 P07): one under
#guard (writAllowed {outcome := some Outcome.affirmed, daysToWrit := some 44, agreesToPayJudgment := true} == true)

-- writ at 46 days with agreement (P06 P07): one over 45 days
#guard (writAllowed {outcome := some Outcome.affirmed, daysToWrit := some 46, agreesToPayJudgment := true} == false)

-- writ in time without agreement (P06): party must agree to pay judgment and costs
#guard (writAllowed {outcome := some Outcome.modified, daysToWrit := some 10, agreesToPayJudgment := false} == false)

-- writ late and no agreement (P06 P07): both conditions fail
#guard (writAllowed {outcome := some Outcome.affirmed, daysToWrit := some 46, agreesToPayJudgment := false} == false)

-- no petition, property in county, filed (P09 P10): no petition, certified copy filed where person has property
#guard (judgmentEntered {petitionFiled := false, certifiedCopyFiled := true, hasPropertyInCounty := true} == true)

-- no petition, business in county, filed (P09 P10): county where person has or had place of business
#guard (judgmentEntered {petitionFiled := false, certifiedCopyFiled := true, hasBusinessInCounty := true} == true)

-- no petition, no county tie (P09): county must be one with property or place of business
#guard (judgmentEntered {petitionFiled := false, certifiedCopyFiled := true} == false)

-- no petition, not filed (P09 P10): clerk enters judgment upon the filing
#guard (judgmentEntered {petitionFiled := false, certifiedCopyFiled := false, hasPropertyInCounty := true} == false)

-- petition, affirmed, filed, property (P11 P12): findings affirming citation, filed in proper county
#guard (judgmentEntered {petitionFiled := true, outcome := some Outcome.affirmed, certifiedCopyFiled := true, hasPropertyInCounty := true} == true)

-- petition, modified, filed, business (P11 P12): findings modifying citation, filed in proper county
#guard (judgmentEntered {petitionFiled := true, outcome := some Outcome.modified, certifiedCopyFiled := true, hasBusinessInCounty := true} == true)

-- petition, dismissed (P11): only affirming or modifying findings lead to judgment
#guard (judgmentEntered {petitionFiled := true, outcome := some Outcome.dismissed, certifiedCopyFiled := true, hasPropertyInCounty := true} == false)

-- petition, no hearing outcome (P09 P11): petition filed so P09 unavailable, and no findings for P11
#guard (judgmentEntered {petitionFiled := true, outcome := none, certifiedCopyFiled := true, hasPropertyInCounty := true} == false)

-- petition, affirmed, no county tie (P11): county must be one with property or place of business
#guard (judgmentEntered {petitionFiled := true, outcome := some Outcome.affirmed, certifiedCopyFiled := true} == false)

-- petition, affirmed, not filed (P11 P12): judgment is entered upon the filing
#guard (judgmentEntered {petitionFiled := true, outcome := some Outcome.affirmed, certifiedCopyFiled := false, hasPropertyInCounty := true, hasBusinessInCounty := true} == false)

end CaliforniaLaw.LAB.S1023
