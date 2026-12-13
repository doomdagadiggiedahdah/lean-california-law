/-!
# Business and Professions Code § 17539.4

Status: **passed**

## The law

Stats. 1992, Ch. 864, Sec. 2 (AB 2639, 1991-92 session). In force from 1993-01-01.

**P01** No person shall place an advertisement disseminated primarily in this state for a loan which utilizes real property as collateral unless there is disclosed within the printed text of that advertisement, or the oral text in the case of a radio or television advertisement, the license under which the loan would be made or arranged, the state regulatory entity supervising that type of loan transaction or, in the case of unlicensed lending activity, a statement that the loan is being made or arranged by an unlicensed party who is not operating under the regulatory
supervision of a state agency.

**P02** This section shall not apply to any bank or bank holding company, or to any savings association or federal association as defined by Section 5102 of the Financial Code, or to any industrial loan company or credit union, or to any subsidiary or affiliate of these entities if the subsidiary or affiliate is not separately licensed.
-/

/-!
## Choices made where the text is open

- Reading of the disclosure list: for a licensed lender both the license and the supervising regulator must be disclosed; for unlicensed lending only the "unlicensed party" statement is required (the regulator is not also required). Please confirm.
- "Disseminated primarily in this state" is taken as a given yes/no fact.
- Whether an unlicensed lender that is also required to name a regulator (none exists) is covered is not addressed; the plain reading above is used.
- Licensed lender disclosing only the license or only the regulator: the list "the license ..., the state regulatory entity ... or ... a statement" could require both items or accept either.
- Unlicensed lender who discloses a license/regulator but not the unlicensed-party statement.
-/

/-!
## Points a checker marked as unclear or missing

- P01 lists 'the license ..., the state regulatory entity ... or, in the case of unlicensed lending activity, a statement'. The code requires license AND regulator for licensed lenders; reading either item alone as sufficient is also arguable. The code's reading is fair.
- the disclosure fields already assume the correct medium (printed vs oral for radio/TV); isRadioOrTelevision has no effect, so a disclosure in the wrong medium cannot be expressed separately.
-/

namespace CaliforniaLaw.BPC.S17539_4

/-- The kind of entity placing the advertisement (P02). -/
inductive EntityKind where
  /-- A bank. -/
  | bank
  /-- A bank holding company. -/
  | bankHoldingCompany
  /-- A savings association or federal association as defined by Financial Code 5102. -/
  | savingsOrFederalAssociation
  /-- An industrial loan company. -/
  | industrialLoanCompany
  /-- A credit union. -/
  | creditUnion
  /-- A subsidiary or affiliate of one of the above that is not separately licensed. -/
  | unlicensedSubsidiaryOrAffiliate
  /-- A subsidiary or affiliate of one of the above that is separately licensed. -/
  | separatelyLicensedSubsidiaryOrAffiliate
  /-- Any other person. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one advertisement for a loan. -/
structure Case where
  /-- The kind of entity placing the advertisement (P02). -/
  entity : EntityKind := EntityKind.other
  /-- The ad is disseminated primarily in this state (P01). -/
  disseminatedPrimarilyInState : Bool := true
  /-- The ad is for a loan that uses real property as collateral (P01). -/
  loanUsesRealPropertyCollateral : Bool := true
  /-- The loan would be made or arranged by a licensed party (false means unlicensed lending activity) (P01). -/
  lenderIsLicensed : Bool := true
  /-- The ad is a radio or television ad, so the oral text is what counts; otherwise the printed text counts (P01). -/
  isRadioOrTelevision : Bool := false
  /-- The relevant text (printed, or oral for radio/TV) discloses the license under which the loan would be made or arranged (P01). -/
  disclosesLicense : Bool := false
  /-- The relevant text discloses the state regulatory entity supervising that type of loan transaction (P01). -/
  disclosesRegulator : Bool := false
  /-- For unlicensed lending, the relevant text states that the loan is made or arranged by an unlicensed party not under state agency supervision (P01). -/
  disclosesUnlicensedStatement : Bool := false
  deriving DecidableEq, Repr

/- P02: "This section shall not apply to any bank or bank holding company, or to any savings association or
   federal association ..., or to any industrial loan company or credit union, or to any subsidiary or
   affiliate of these entities if the subsidiary or affiliate is not separately licensed." -/
def isExempt (c : Case) : Bool :=
  match c.entity with
  | EntityKind.bank => true
  | EntityKind.bankHoldingCompany => true
  | EntityKind.savingsOrFederalAssociation => true
  | EntityKind.industrialLoanCompany => true
  | EntityKind.creditUnion => true
  | EntityKind.unlicensedSubsidiaryOrAffiliate => true
  | EntityKind.separatelyLicensedSubsidiaryOrAffiliate => false
  | EntityKind.other => false

/- P01: "No person shall place an advertisement disseminated primarily in this state for a loan which
   utilizes real property as collateral ..." -/
def isCovered (c : Case) : Bool :=
  c.disseminatedPrimarilyInState && c.loanUsesRealPropertyCollateral

/- P01: "... unless there is disclosed within the printed text of that advertisement, or the oral text in the
   case of a radio or television advertisement, the license under which the loan would be made or arranged,
   the state regulatory entity supervising that type of loan transaction or, in the case of unlicensed
   lending activity, a statement that the loan is being made or arranged by an unlicensed party ..."
   Reading: licensed lending needs the license AND the regulator; unlicensed lending needs the statement.
   The header already says which text (printed or oral) the disclosure fields refer to. -/
def hasRequiredDisclosure (c : Case) : Bool :=
  if c.lenderIsLicensed then c.disclosesLicense && c.disclosesRegulator
  else c.disclosesUnlicensedStatement

/-- 1 if placing this advertisement violates the section (it is covered, not exempt, and lacks the required disclosure), else 0. Does not cover penalties. -/
/- "No person shall place an advertisement ... unless there is disclosed ..." -/
def adViolates (c : Case) : Nat :=
  if isCovered c && !isExempt c && !hasRequiredDisclosure c then 1 else 0

#guard adViolates {} == 1
#guard adViolates { disclosesLicense := true, disclosesRegulator := true } == 0
#guard adViolates { disclosesLicense := true } == 1
#guard adViolates { disclosesRegulator := true } == 1
#guard adViolates { lenderIsLicensed := false, disclosesUnlicensedStatement := true } == 0
#guard adViolates { lenderIsLicensed := false } == 1
#guard adViolates { disclosesUnlicensedStatement := true } == 1
#guard adViolates { entity := EntityKind.bank } == 0
#guard adViolates { entity := EntityKind.creditUnion } == 0
#guard adViolates { entity := EntityKind.unlicensedSubsidiaryOrAffiliate } == 0
#guard adViolates { entity := EntityKind.separatelyLicensedSubsidiaryOrAffiliate } == 1
#guard adViolates { disseminatedPrimarilyInState := false } == 0
#guard adViolates { loanUsesRealPropertyCollateral := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- licensed, no disclosure (P01): covered ad with nothing disclosed
#guard (adViolates {} == 1)

-- licensed, license and regulator disclosed (P01): full disclosure
#guard (adViolates {disclosesLicense := true, disclosesRegulator := true} == 0)

-- unlicensed, statement made (P01): unlicensed statement disclosed
#guard (adViolates {lenderIsLicensed := false, disclosesUnlicensedStatement := true} == 0)

-- unlicensed, nothing disclosed (P01): no required statement
#guard (adViolates {lenderIsLicensed := false} == 1)

-- radio, licensed, full oral disclosure (P01): oral text discloses
#guard (adViolates {isRadioOrTelevision := true, disclosesLicense := true, disclosesRegulator := true} == 0)

-- television, nothing disclosed (P01): oral text lacks disclosure
#guard (adViolates {isRadioOrTelevision := true} == 1)

-- not primarily in state (P01): only ads disseminated primarily in this state
#guard (adViolates {disseminatedPrimarilyInState := false} == 0)

-- no real property collateral (P01): only real-property-secured loans
#guard (adViolates {loanUsesRealPropertyCollateral := false} == 0)

-- bank exempt (P02): banks exempt
#guard (adViolates {entity := EntityKind.bank} == 0)

-- bank holding company exempt (P02): exempt
#guard (adViolates {entity := EntityKind.bankHoldingCompany} == 0)

-- savings association exempt (P02): exempt
#guard (adViolates {entity := EntityKind.savingsOrFederalAssociation} == 0)

-- industrial loan company exempt (P02): exempt
#guard (adViolates {entity := EntityKind.industrialLoanCompany} == 0)

-- credit union exempt (P02): exempt
#guard (adViolates {entity := EntityKind.creditUnion} == 0)

-- unlicensed subsidiary exempt (P02): affiliate not separately licensed exempt
#guard (adViolates {entity := EntityKind.unlicensedSubsidiaryOrAffiliate} == 0)

-- separately licensed subsidiary covered (P01 P02): separately licensed affiliate not exempt; no disclosure
#guard (adViolates {entity := EntityKind.separatelyLicensedSubsidiaryOrAffiliate} == 1)

-- separately licensed subsidiary disclosing (P01 P02): covered but disclosed
#guard (adViolates {entity := EntityKind.separatelyLicensedSubsidiaryOrAffiliate, disclosesLicense := true, disclosesRegulator := true} == 0)

-- bank, unlicensed, nothing (P02): exemption applies regardless
#guard (adViolates {entity := EntityKind.bank, lenderIsLicensed := false} == 0)

end CaliforniaLaw.BPC.S17539_4
