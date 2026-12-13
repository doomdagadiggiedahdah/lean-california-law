/-!
# Labor Code § 226.8

Status: **passed**

## The law

Stats. 2025, Ch. 67, Sec. 133 (AB 1170, 2025-26 session). In force from 2026-01-01.

**P01** (a) It is unlawful for any person or employer to engage in any of the following activities:

**P02** (1) Willful misclassification of an individual as an independent contractor.

**P03** (2) Charging an individual who has been willfully misclassified as an independent contractor a fee, or making any deductions from compensation, for any purpose, including for goods, materials, space rental, services, government licenses, repairs, equipment maintenance, or fines arising from the individual’s employment where any of the acts described in this paragraph would have violated the law if the individual had not been misclassified.

**P04** (b) If the Labor and Workforce
Development Agency or a court issues a determination that a person or employer has engaged in any of the enumerated violations of subdivision (a), the person or employer shall be subject to a civil penalty of not less than five thousand dollars ($5,000) and not more than fifteen thousand dollars ($15,000) for each violation, in addition to any other penalties or fines permitted by law.

**P05** (c) If the Labor and Workforce Development Agency or a court issues a determination that a person or employer has engaged in any of the enumerated violations of subdivision (a) and the person or employer has engaged in or is engaging in a pattern or practice of these violations, the person or employer shall be subject to a civil penalty of not less than ten thousand dollars ($10,000) and not more than twenty-five thousand dollars ($25,000) for each violation, in addition to any other penalties or fines permitted by law.

**P06** (d) (1) If the Labor and Workforce Development Agency or a court issues a determination that a person or employer that is a licensed contractor pursuant to the Contractors State License Law has violated subdivision (a), the agency, in addition to any other remedy that has been ordered, shall transmit a certified copy of the order to the Contractors State License Board.

**P07** (2) The registrar of the Contractors State License Board shall initiate disciplinary action against a licensee within 30 days of receiving a certified copy of an agency or court order that resulted in disbarment pursuant to paragraph (1).

**P08** (e) If the Labor and Workforce Development Agency or a court issues a determination that a person or employer has violated subdivision (a), the agency or court, in addition to any other remedy that has
been ordered, shall order the person or employer to display prominently on its internet website, in an area which is accessible to all employees and the general public, or, if the person or employer does not have an internet website, to display prominently in an area that is accessible to all employees and the general public at each location where a violation of subdivision (a) occurred, a notice that sets forth all of the following:

**P09** (1) That the Labor and Workforce Development Agency or a court, as applicable, has found that the person or employer has committed a serious violation of the law by engaging in the willful misclassification of employees.

**P10** (2) That the person or employer has changed its business practices in order to avoid committing further violations of this section.

**P11** (3) That any employee who believes
that they are being misclassified as an independent contractor may contact the Labor and Workforce Development Agency.

**P12** The notice shall include the mailing address, email address, and telephone number of the agency.

**P13** (4) That the notice is being posted pursuant to a state order.

**P14** (f) In addition to including the information specified in subdivision (e), a person or employer also shall satisfy the following requirements in preparing the notice:

**P15** (1) An officer shall sign the notice.

**P16** (2) It shall post the notice for one year commencing with the date of the final decision and order.

**P17** (g) (1) In accordance with the procedures set forth in Sections 98, 98.1, 98.2, 98.3, 98.7,
98.74, or 1197.1, the Labor Commissioner may enforce this section and issue a determination that a person or employer has violated subdivision (a).

**P18** This enforcement of this section may include investigating an alleged violation of subdivision (a), ordering appropriate temporary relief to mitigate the violation or to maintain the status quo pending the completion of an investigation or hearing, issuance of a citation against an employer who violates subdivision (a), and filing a civil action.

**P19** If a citation is issued, the procedures for issuing, contesting, and enforcing judgments for citations and civil penalties issued by the Labor Commissioner shall be the same as those set out in Section 98.74 or 1197.1, as appropriate.

**P20** A public prosecutor, as defined in subdivision (a) of Section 181, may also enforce this section by seeking the damages described in paragraph (2).

**P21** (2) In any enforcement pursuant to this subdivision, for each employee subject
to Sections 98 to 98.2, inclusive, the Labor Commissioner under Section 98.3, 98.7, 98.74, or 1197.1, or a public prosecutor, as defined in subdivision (a) of Section 181, may alternatively recover the penalties set forth in subdivisions (b) and (c) as damages payable to the employee.

**P22** An employee is entitled to either recover the damages as provided for in this section or to enforce a civil penalty, as set forth in subdivision (a) of Section 2699, but not both, for the same violation.

**P23** Except as specified in this section, the remedy provided by this section is cumulative and does not limit the availability of any other remedy available to the employee.

**P24** (h) Any administrative or civil penalty, damages, or disciplinary action pursuant to this section shall remain in effect against any successor corporation, owner, or business entity that satisfies both of the following:

**P25** (1) Has one
or more of the same principals or officers as the person or employer subject to the penalty or action.

**P26** (2) Is engaged in the same or a similar business as the person or employer subject to the penalty or action.

**P27** (i) For purposes of this section, the following definitions apply:

**P28** (1) “Determination” means an order, decision, award, or citation issued by an agency or a court of competent jurisdiction for which the time to appeal has expired and for which no appeal is pending.

**P29** (2) “Labor and Workforce Development Agency” means the Labor and Workforce Development Agency or any of its departments, divisions, commissions, boards, or agencies.

**P30** (3) “Officer” means the chief executive officer,
president, any vice president in charge of a principal business unit, division, or function, or any other officer of the corporation who performs a policymaking function.

**P31** If the employer is a partnership, “officer” means a partner.

**P32** If the employer is a sole proprietor, “officer” means the owner.

**P33** (4) “Willful misclassification” means avoiding employee status for an individual by voluntarily and knowingly misclassifying that individual as an independent contractor.

**P34** (j) Nothing in this section is intended to limit any rights or remedies otherwise available at law.
-/

/-!
## Choices made where the text is open

- When there is a pattern or practice, does the (c) penalty ($10,000 to $25,000) replace the (b) penalty or add to it? Both say "in addition to any other penalties". I used replace.
- Is the penalty owed only after a final "determination" (no appeal pending and time to appeal expired), or is the penalty set when first issued? I used the P28 definition, as the header says.
- Does the successor rule in P24 bind a successor to the whole penalty, or only where the successor is in the same business? I followed the header: both conditions are needed.
- P07 says the registrar acts on an order "that resulted in disbarment"; the text is odd (disbarment is not a term for contractor licences). Not modelled.
- The header has no fact for whether a violation is willful; I assume violationCount already counts only willful violations.
-/

/-!
## Points a checker marked as unclear or missing

- for a pattern or practice, the code uses the (c) range ($10k–$25k per violation) instead of (b), rather than adding the two. This is a fair reading.
- willfulness (P33: voluntary and knowing) is folded into violationCount, so there is no separate fact for it.
- P06–P16 (CSLB transmittal, notice posting and contents, officer signature, one-year posting) and P20–P23 (damages instead of penalties; employee gets damages or PAGA penalty, not both) are not modeled.
-/

namespace CaliforniaLaw.LAB.S226_8

/-- One employer or person and a determination of misclassification violations. Money in cents. -/
structure Case where
  /-- The Labor and Workforce Development Agency or a court issued an order, decision, award or citation finding the person or employer violated subdivision (a) (P04, P28). -/
  determinationIssued : Bool := false
  /-- The time to appeal that determination has expired (P28). -/
  appealTimeExpired : Bool := false
  /-- An appeal is pending (P28). -/
  appealPending : Bool := false
  /-- Number of violations of subdivision (a) found (willful misclassification, or charging fees or deductions to a willfully misclassified individual) (P02, P03, P04). -/
  violationCount : Nat := 0
  /-- The person or employer has engaged in or is engaging in a pattern or practice of these violations (P05). -/
  patternOrPractice : Bool := false
  /-- The person or entity being asked about is a successor corporation, owner or business entity of the one subject to the penalty (P24). -/
  isSuccessor : Bool := false
  /-- The successor has one or more of the same principals or officers (P25). -/
  successorSharesPrincipalOrOfficer : Bool := false
  /-- The successor is engaged in the same or a similar business (P26). -/
  successorSameOrSimilarBusiness : Bool := false
  deriving DecidableEq, Repr

-- Helper: "Determination" (P28) means time to appeal has expired and no appeal is pending.
def isFinalDetermination (c : Case) : Bool :=
  c.determinationIssued && c.appealTimeExpired && !c.appealPending

/-- Minimum total civil penalty in cents under (b) or (c): violationCount times $5,000, or times $10,000 if a pattern or practice; 0 if there is no final determination (determination issued, appeal time expired, no appeal pending) (P04, P05, P28). -/
-- (b) "... a civil penalty of not less than five thousand dollars ($5,000) and not more than fifteen thousand
-- dollars ($15,000) for each violation ..."
-- (c) "... pattern or practice ... not less than ten thousand dollars ($10,000) and not more than twenty-five
-- thousand dollars ($25,000) for each violation ..."
-- Plainest reading: (c) replaces (b) for pattern cases (not added to it). Listed in the open points above.
def minPenaltyCents (c : Case) : Nat :=
  if isFinalDetermination c then
    c.violationCount * (if c.patternOrPractice then 1000000 else 500000)
  else 0

/-- Maximum total civil penalty in cents: violationCount times $15,000, or times $25,000 if a pattern or practice; 0 if no final determination (P04, P05, P28). Does NOT cover other penalties permitted by law. -/
-- Same quotation as above: "not more than fifteen thousand dollars ($15,000)" / "not more than twenty-five thousand dollars ($25,000) for each violation".
def maxPenaltyCents (c : Case) : Nat :=
  if isFinalDetermination c then
    c.violationCount * (if c.patternOrPractice then 2500000 else 1500000)
  else 0

/-- Whether the penalty, damages or disciplinary action remains in effect against the successor in question: true only if isSuccessor and both successor conditions hold (P24-P26). -/
-- "... shall remain in effect against any successor corporation, owner, or business entity that satisfies both of
-- the following: (1) Has one or more of the same principals or officers ... (2) Is engaged in the same or a similar business ..."
def penaltyBindsSuccessor (c : Case) : Bool :=
  c.isSuccessor && c.successorSharesPrincipalOrOfficer && c.successorSameOrSimilarBusiness

#guard minPenaltyCents {} = 0
#guard minPenaltyCents { determinationIssued := true, appealTimeExpired := true, violationCount := 1 } = 500000
#guard maxPenaltyCents { determinationIssued := true, appealTimeExpired := true, violationCount := 1 } = 1500000
#guard minPenaltyCents { determinationIssued := true, appealTimeExpired := true, violationCount := 3, patternOrPractice := true } = 3000000
#guard maxPenaltyCents { determinationIssued := true, appealTimeExpired := true, violationCount := 3, patternOrPractice := true } = 7500000
#guard maxPenaltyCents { determinationIssued := true, appealTimeExpired := true, violationCount := 3 } = 4500000
#guard minPenaltyCents { determinationIssued := true, appealTimeExpired := true, appealPending := true, violationCount := 2 } = 0
#guard maxPenaltyCents { determinationIssued := true, appealTimeExpired := false, violationCount := 2 } = 0
#guard maxPenaltyCents { determinationIssued := false, appealTimeExpired := true, violationCount := 2 } = 0
#guard maxPenaltyCents { determinationIssued := true, appealTimeExpired := true, violationCount := 0 } = 0
#guard penaltyBindsSuccessor { isSuccessor := true, successorSharesPrincipalOrOfficer := true, successorSameOrSimilarBusiness := true } = true
#guard penaltyBindsSuccessor { isSuccessor := true, successorSharesPrincipalOrOfficer := true } = false
#guard penaltyBindsSuccessor { isSuccessor := true, successorSameOrSimilarBusiness := true } = false
#guard penaltyBindsSuccessor { successorSharesPrincipalOrOfficer := true, successorSameOrSimilarBusiness := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one violation min (P04 P28): not less than $5,000 per violation
#guard (minPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 1} == 500000)

-- one violation max (P04 P28): not more than $15,000 per violation
#guard (maxPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 1} == 1500000)

-- two violations min (P04): 2 x $5,000
#guard (minPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 2} == 1000000)

-- two violations max (P04): 2 x $15,000
#guard (maxPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 2} == 3000000)

-- pattern one violation min (P05): $10,000 per violation
#guard (minPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 1, patternOrPractice := true} == 1000000)

-- pattern three violations min (P05): 3 x $10,000
#guard (minPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 3, patternOrPractice := true} == 3000000)

-- pattern three violations max (P05): 3 x $25,000
#guard (maxPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 3, patternOrPractice := true} == 7500000)

-- appeal time not expired (P28): not a determination until time to appeal expires
#guard (minPenaltyCents {determinationIssued := true, appealTimeExpired := false, violationCount := 2} == 0 && maxPenaltyCents {determinationIssued := true, appealTimeExpired := false, violationCount := 2} == 0)

-- appeal pending (P28): no determination while appeal pending
#guard (maxPenaltyCents {determinationIssued := true, appealTimeExpired := true, appealPending := true, violationCount := 2, patternOrPractice := true} == 0)

-- no determination issued (P04): penalty only upon a determination
#guard (minPenaltyCents {determinationIssued := false, appealTimeExpired := true, violationCount := 2} == 0)

-- zero violations (P04): per violation
#guard (maxPenaltyCents {determinationIssued := true, appealTimeExpired := true, violationCount := 0} == 0)

-- successor with both conditions (P24 P25 P26): both conditions satisfied
#guard (penaltyBindsSuccessor {isSuccessor := true, successorSharesPrincipalOrOfficer := true, successorSameOrSimilarBusiness := true} == true)

-- successor without shared officer (P25): needs both
#guard (penaltyBindsSuccessor {isSuccessor := true, successorSharesPrincipalOrOfficer := false, successorSameOrSimilarBusiness := true} == false)

-- successor in different business (P26): needs both
#guard (penaltyBindsSuccessor {isSuccessor := true, successorSharesPrincipalOrOfficer := true, successorSameOrSimilarBusiness := false} == false)

-- not a successor (P24): applies only to successors
#guard (penaltyBindsSuccessor {isSuccessor := false, successorSharesPrincipalOrOfficer := true, successorSameOrSimilarBusiness := true} == false)

end CaliforniaLaw.LAB.S226_8
