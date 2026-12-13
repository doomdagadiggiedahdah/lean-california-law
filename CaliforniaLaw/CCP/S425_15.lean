/-!
# Code of Civil Procedure § 425.15

Status: **passed**

## The law

Stats. 2007, Ch. 568, Sec. 16 (AB 14, 2007-08 session). In force from 2008-01-01.

**P01** (a) No cause of action against a person serving without compensation as a director or officer of a nonprofit corporation described in this section, on account of any negligent act or omission by that person within the scope of that person’s duties as a director acting in the capacity of a board member, or as an officer acting in the capacity of, and within the scope of the duties of, an officer, shall be included in a complaint or other pleading unless the court enters an order allowing the pleading that includes that claim to be filed
after the court determines that the party seeking to file the pleading has established evidence that substantiates the claim.

**P02** The court may allow the filing of a pleading that includes that claim following the filing of a verified petition therefor accompanied by the proposed pleading and supporting affidavits stating the facts upon which the liability is based.

**P03** The court shall order service of the petition upon the party against whom the action is proposed to be filed and permit that party to submit opposing affidavits prior to making its determination.

**P04** The filing of the petition, proposed pleading, and accompanying affidavits shall toll the running of any applicable statute of limitations until the final determination of the matter, which ruling, if favorable to the petitioning party, shall permit the proposed pleading to be filed.

**P05** (b) Nothing in this section shall affect the right of the plaintiff to discover evidence on the issue of
damages.

**P06** (c) Nothing in this section shall be construed to affect any action against a nonprofit corporation for any negligent action or omission of a volunteer director or officer occurring within the scope of the person’s duties.

**P07** (d) For the purposes of this section, “compensation” means remuneration whether by way of salary, fee, or other consideration for services rendered.

**P08** However, the payment of per diem, mileage, or other reimbursement expenses to a director or officer shall not constitute compensation.

**P09** (e) (1) This section applies only to officers and directors of nonprofit corporations that are subject to Part 2 (commencing with Section 5110), Part 3 (commencing with Section 7110), or Part 4 (commencing with Section 9110) of Division 2 of Title 1 of the Corporations Code that are
organized to provide charitable, educational, scientific, social, or other forms of public service and that are exempt from federal income taxation under Section 501(c)(1), except any credit union, or Section 501(c)(4), 501(c)(5), 501(c)(7), or 501(c)(19) of the Internal Revenue Code.

**P10** (2) This section does not apply to any corporation that unlawfully restricts membership, services, or benefits conferred on the basis of political affiliation, age, or any characteristic listed or defined in subdivision (b) or (e) of Section 51 of the Civil Code.
-/

/-!
## Choices made where the text is open

- "Except any credit union" is read as attaching only to 501(c)(1), not to the other listed subsections.
- Tolling: I treat the statute as tolled from petition filing until the final determination, and only when the section applies. The text does not say whether tolling continues through an appeal. I used the header fact finalDeterminationMade.
- mayIncludeClaimInPleading: when the section applies, I allow inclusion only if a court order has been entered. When the section does not apply, no order is needed. The text does not say what happens after an unfavourable ruling; I assume no order then.
- (c) says the section does not affect actions against the corporation for a volunteer director's or officer's negligence. I modelled only claims against the director or officer, so I did not model it.
- Whether a claim of gross negligence or intentional acts is covered is not stated. Only "negligent act or omission" is used, via the header fact.
- Whether a petition filed in a case outside the section (e.g., compensated director or excluded corporation) tolls limitations.
- Whether `courtOrderRequired` should still report 1 once the order has already been entered.
-/

/-!
## Points a checker marked as unclear or missing

- P09 'except any credit union' attached to 501(c)(1) only; the text places it there.
- P09's Corporations Code part and public-service purpose are folded into one flag isQualifyingNonprofitOrganization.
- P03 service/opposing-affidavit procedure and P05/P06 savings clauses are not modeled.
-/

namespace CaliforniaLaw.CCP.S425_15

/-- Federal tax exemption status of the nonprofit corporation (P09). -/
inductive TaxStatus where
  /-- Exempt under IRC 501(c)(1) and is a credit union (excluded). -/
  | c1CreditUnion
  /-- Exempt under IRC 501(c)(1), not a credit union. -/
  | c1Other
  /-- Exempt under 501(c)(4). -/
  | c4
  /-- Exempt under 501(c)(5). -/
  | c5
  /-- Exempt under 501(c)(7). -/
  | c7
  /-- Exempt under 501(c)(19). -/
  | c19
  /-- Any other or no exemption. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed claim against a nonprofit director or officer (CCP 425.15). -/
structure Case where
  /-- The proposed claim is against a director or officer of the nonprofit (P01). -/
  defendantIsDirectorOrOfficer : Bool := false
  /-- The person receives compensation: salary, fee or other consideration for services. Per diem, mileage and expense reimbursement do NOT count (P07, P08). -/
  receivesCompensation : Bool := false
  /-- The claim is for a negligent act or omission within the scope of duties as a director acting as board member, or officer acting as officer (P01). -/
  negligenceWithinScopeOfDuties : Bool := false
  /-- The corporation is subject to Corporations Code Part 2, 3 or 4 of Division 2 of Title 1 and is organized for charitable, educational, scientific, social or other public service (P09). -/
  isQualifyingNonprofitOrganization : Bool := false
  /-- Federal tax exemption status of the corporation (P09). -/
  taxStatus : TaxStatus := .other
  /-- The corporation unlawfully restricts membership, services or benefits on the basis of political affiliation, age or a characteristic in Civil Code 51(b) or (e) (P10). -/
  unlawfullyRestrictsMembership : Bool := false
  /-- The court has entered an order allowing the pleading with the claim to be filed (P01). -/
  courtOrderAllowingPleading : Bool := false
  /-- A verified petition with proposed pleading and affidavits has been filed (P02, P04). -/
  petitionFiled : Bool := false
  /-- The court has made its final determination on the petition (P04). -/
  finalDeterminationMade : Bool := false
  deriving DecidableEq, Repr

/-- The tax status is one of those listed in (e)(1). -/
/- "exempt from federal income taxation under Section 501(c)(1), except any credit union, or Section
   501(c)(4), 501(c)(5), 501(c)(7), or 501(c)(19)". The "except any credit union" attaches to 501(c)(1). -/
def taxStatusCovered (t : TaxStatus) : Bool :=
  match t with
  | .c1CreditUnion => false
  | .c1Other => true
  | .c4 => true
  | .c5 => true
  | .c7 => true
  | .c19 => true
  | .other => false

/-- The section applies to this claim. -/
/- "No cause of action against a person serving without compensation as a director or officer of a nonprofit
   corporation described in this section, on account of any negligent act or omission ... within the scope of
   that person's duties ..." "(e)(1) This section applies only to officers and directors of nonprofit
   corporations that are subject to Part 2 ... Part 3 ... or Part 4 ... that are organized to provide
   charitable, educational, scientific, social, or other forms of public service and that are exempt ...
   (2) This section does not apply to any corporation that unlawfully restricts membership ..."
   "the payment of per diem, mileage, or other reimbursement expenses ... shall not constitute compensation." -/
def sectionApplies (c : Case) : Bool :=
  c.defendantIsDirectorOrOfficer && !c.receivesCompensation && c.negligenceWithinScopeOfDuties
    && c.isQualifyingNonprofitOrganization && taxStatusCovered c.taxStatus
    && !c.unlawfullyRestrictsMembership

/-- Whether the section applies and a court order is required before the pleading may include the claim (P01, P09, P10). 1 = order required, 0 = not required. Does not cover whether the order should be granted. -/
def courtOrderRequired (c : Case) : Nat :=
  if sectionApplies c then 1 else 0

/-- Whether the claim could be included in a pleading right now: 1 = yes, 0 = no. -/
/- "shall be included in a complaint or other pleading unless the court enters an order allowing the
   pleading that includes that claim to be filed". -/
def mayIncludeClaimInPleading (c : Case) : Nat :=
  if sectionApplies c then (if c.courtOrderAllowingPleading then 1 else 0) else 1

/-- Whether the statute of limitations is currently tolled by the petition (P04). 1 = tolled, 0 = not. -/
/- "The filing of the petition, proposed pleading, and accompanying affidavits shall toll the running of any
   applicable statute of limitations until the final determination of the matter". -/
def limitationsTolled (c : Case) : Nat :=
  if sectionApplies c && c.petitionFiled && !c.finalDeterminationMade then 1 else 0

def applying : Case :=
  { defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true,
    isQualifyingNonprofitOrganization := true, taxStatus := .c4 }

#guard courtOrderRequired applying == 1
#guard courtOrderRequired { applying with receivesCompensation := true } == 0
#guard courtOrderRequired { applying with defendantIsDirectorOrOfficer := false } == 0
#guard courtOrderRequired { applying with negligenceWithinScopeOfDuties := false } == 0
#guard courtOrderRequired { applying with isQualifyingNonprofitOrganization := false } == 0
#guard courtOrderRequired { applying with unlawfullyRestrictsMembership := true } == 0
#guard courtOrderRequired { applying with taxStatus := .c1CreditUnion } == 0
#guard courtOrderRequired { applying with taxStatus := .c1Other } == 1
#guard courtOrderRequired { applying with taxStatus := .c5 } == 1
#guard courtOrderRequired { applying with taxStatus := .c7 } == 1
#guard courtOrderRequired { applying with taxStatus := .c19 } == 1
#guard courtOrderRequired { applying with taxStatus := .other } == 0
#guard mayIncludeClaimInPleading applying == 0
#guard mayIncludeClaimInPleading { applying with courtOrderAllowingPleading := true } == 1
#guard mayIncludeClaimInPleading { applying with taxStatus := .other } == 1
#guard limitationsTolled { applying with petitionFiled := true } == 1
#guard limitationsTolled { applying with petitionFiled := true, finalDeterminationMade := true } == 0
#guard limitationsTolled applying == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- volunteer director, 501(c)(4) (P01 P09): section applies
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4} == 1)

-- compensated director (P01 P07): only persons serving without compensation
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, receivesCompensation := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4} == 0)

-- not negligence within scope (P01): only negligent acts within scope
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := false, isQualifyingNonprofitOrganization := true, taxStatus := .c4} == 0)

-- not director or officer (P01): only directors and officers
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := false, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4} == 0)

-- not qualifying organization (P09): applies only to listed nonprofits
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := false, taxStatus := .c4} == 0)

-- 501(c)(1) credit union (P09): except any credit union
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c1CreditUnion} == 0)

-- 501(c)(1) other (P09): 501(c)(1) listed
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c1Other} == 1)

-- 501(c)(5) (P09): listed
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c5} == 1)

-- 501(c)(7) (P09): listed
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c7} == 1)

-- 501(c)(19) (P09): listed
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c19} == 1)

-- other tax status (P09): not a listed exemption
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .other} == 0)

-- unlawfully restricts membership (P10): (e)(2) exclusion
#guard (courtOrderRequired {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4, unlawfullyRestrictsMembership := true} == 0)

-- may not include without order (P01): order required first
#guard (mayIncludeClaimInPleading {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4} == 0)

-- may include with order (P01 P04): court entered order
#guard (mayIncludeClaimInPleading {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4, courtOrderAllowingPleading := true} == 1)

-- petition filed but no order (P01 P02): petition alone is not an order
#guard (mayIncludeClaimInPleading {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4, petitionFiled := true} == 0)

-- compensated, may include without order (P01): section does not apply
#guard (mayIncludeClaimInPleading {defendantIsDirectorOrOfficer := true, receivesCompensation := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4} == 1)

-- credit union, may include without order (P09): section does not apply
#guard (mayIncludeClaimInPleading {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c1CreditUnion} == 1)

-- tolled while petition pending (P04): tolled until final determination
#guard (limitationsTolled {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4, petitionFiled := true, finalDeterminationMade := false} == 1)

-- not tolled after final determination (P04): tolling ends at final determination
#guard (limitationsTolled {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4, petitionFiled := true, finalDeterminationMade := true} == 0)

-- not tolled without petition (P04): filing of petition tolls
#guard (limitationsTolled {defendantIsDirectorOrOfficer := true, negligenceWithinScopeOfDuties := true, isQualifyingNonprofitOrganization := true, taxStatus := .c4, petitionFiled := false} == 0)

end CaliforniaLaw.CCP.S425_15
