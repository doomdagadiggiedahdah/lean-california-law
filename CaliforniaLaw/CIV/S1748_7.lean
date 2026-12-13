/-!
# Civil Code § 1748.7

Status: **passed**

## The law

Stats. 1989, Ch. 855, Sec. 1 (AB 2162, 1989-90 session). In force from 1990-01-01.

**P01** (a) No person shall process, deposit, negotiate, or obtain payment of a credit card charge through a retailer’s account with a financial institution or through a retailer’s agreement with a financial institution, card issuer, or organization of financial institutions or card issuers if that retailer did not furnish or agree to furnish the goods or services which are the subject of the charge.

**P02** (b) No retailer shall permit any person to process, deposit, negotiate, or obtain payment of a credit card charge through the retailer’s account with a financial institution or
the retailer’s agreement with a financial institution, card issuer, or organization of financial institutions or card issuers if that retailer did not furnish or agree to furnish the goods or services which are the subject of the charge.

**P03** (c) Subdivisions (a) and (b) do not apply to any of the following:

**P04** (1) A person who furnishes goods or services on the business premises of a general merchandise retailer and who processes, deposits, negotiates, or obtains payment of a credit card charge through that general merchandise retailer’s account or agreement.

**P05** (2) A general merchandise retailer who permits a person described in paragraph (1) to process, deposit, negotiate, or obtain payment of a credit card charge through that general merchandise retailer’s account or agreement.

**P06** (3) A franchisee who furnishes the cardholder with goods or services that are provided in whole or in part by the franchisor and who processes, deposits, negotiates, or obtains payment of a credit card charge through that franchisor’s account or agreement.

**P07** (4) A franchisor who permits a franchisee described in paragraph (3) to process, deposit, negotiate, or obtain payment of a credit card charge through that franchisor’s account or agreement.

**P08** (5) The credit card issuer or a financial institution or a parent, subsidiary, or affiliate of the card issuer or a financial institution.

**P09** (6) A person who processes, deposits, negotiates, or obtains payment of less than five hundred dollars ($500) of credit card charges in any one year period through a retailer’s
account or agreement.

**P10** The person shall have the burden of producing evidence that the person transacted less than five hundred dollars ($500) in credit card charges during any one year period.

**P11** (d) Any person injured by a violation of this section may bring an action for the recovery of damages, equitable relief, and reasonable attorney’s fees and costs.

**P12** (e) Any person who violates this section shall be guilty of a misdemeanor.

**P13** Each occurrence in which a person processes, deposits, negotiates, or otherwise seeks to obtain payment of a credit card charge in violation of subdivision (a) constitutes a separate offense.

**P14** (f) The penalties and remedies provided in this section are in addition to any other remedies or penalties provided by law.

**P15** (g) The
exemptions from this title specified in Section 1747.03 do not apply to this section.

**P16** (h) As used in this section:

**P17** (1) “General merchandise retailer” means any person or entity, regardless of the form of organization, that has continuously offered for sale or lease more than 100 different types of goods or services to the public in this state throughout a period which includes the immediately preceding five years.

**P18** (2) “Franchisor” has the same meaning as defined in Section 31007 of the Corporations Code.

**P19** (3) “Franchisee” has the same meaning as defined in Section 31006 of the Corporations Code.
-/

/-!
## Choices made where the text is open

- Exemption (c)(6) ($500): does it also protect a permitting retailer (b)? The text speaks of "a person who processes", so I applied it to the processor role only.
- (c)(6): "less than $500" is strict, so exactly $500 (50000 cents) is not exempt.
- Is the exemption (c)(6) lost when the person does not produce evidence (P10)? I required the evidence flag for the exemption to apply.
- The general merchandise test uses "more than 100" types and continuity over five years; I take the account-holding retailer's facts as input.
- P13 counts offenses only for subdivision (a) violations; a permitting retailer counts as one offense. This follows the header.
- Franchisor and franchisee meanings come from the Corporations Code, which is not in this section; I use the input flag.
- Processor under $500 who has not produced evidence: P10 puts a burden of producing evidence, but whether the exemption fails without it is not stated.
- Permitting retailer where the person processed under $500: (c)(6) exempts "a person who processes", not the retailer who permits.
- Number of misdemeanors for a permitting retailer with several occurrences: P13 makes each occurrence a separate offense only for subdivision (a).
-/

/-!
## Points a checker marked as unclear or missing

- Exemption (6), P09, is applied only to the processor role. P03 exempts 'a person who processes ... less than $500'. A retailer that permits such a person is not itself that person, so leaving the retailer outside the exemption is a fair reading.
- P13 makes each occurrence a separate offense only for violations of subdivision (a). Counting a violation of (b) as a single misdemeanor is a fair reading of P12/P13.
- P09 says 'less than $500 ... in any one year period'. The code reads this as the largest total in any one-year period being under $500. That is a fair reading.
- If a processor is in violation but occurrences := 0, misdemeanorCount returns 0, while P12 says any violator is guilty of a misdemeanor. These facts contradict each other, because a violation needs at least one occurrence, so this is not treated as a counterexample.
- The franchisee and franchisor exemptions (P06, P07) depend on the definitions in Corporations Code 31006/31007 (P18, P19). Those definitions are not modeled; a single boolean flag stands in for them.
-/

namespace CaliforniaLaw.CIV.S1748_7

/-- Which prohibition is at issue (P01, P02). -/
inductive Role where
  /-- A person who processes, deposits, negotiates, or obtains payment of a charge (subdivision (a)). -/
  | processor
  /-- A retailer who permits another to do so through its account or agreement (subdivision (b)). -/
  | permittingRetailer
  deriving DecidableEq, Repr

/-- Facts about one person's credit card charge processing (Civ. Code 1748.7). Money in cents. -/
structure Case where
  /-- Whether the person is the processor or the permitting retailer (P01, P02). -/
  role : Role := Role.processor
  /-- The retailer whose account/agreement was used furnished or agreed to furnish the goods or services of the charge (P01). -/
  retailerFurnishedOrAgreed : Bool := false
  /-- The person furnishes goods or services on the business premises of a general merchandise retailer and processes through its account (for the permitting retailer: permits such a person) (P04, P05). -/
  onPremisesOfGeneralMerchandiseRetailer : Bool := false
  /-- Number of different types of goods or services the account-holding retailer has offered to the public in California (P17). -/
  typesOffered : Nat := 0
  /-- That retailer offered them continuously throughout a period including the preceding five years (P17). -/
  offeredContinuouslyFiveYears : Bool := false
  /-- The person is a franchisee furnishing goods/services provided in whole or part by the franchisor, processing through the franchisor's account (for the permitting retailer: the franchisor permits such a franchisee) (P06, P07). -/
  franchiseeViaFranchisor : Bool := false
  /-- The person is the card issuer, a financial institution, or a parent, subsidiary, or affiliate of either (P08). -/
  issuerOrFinancialInstitutionOrAffiliate : Bool := false
  /-- Largest total of credit card charges, in cents, the person processed through the retailer's account or agreement in any one year period (P09). -/
  maxCentsInAnyOneYear : Nat := 0
  /-- The person produced evidence that the charges were under $500 in any one year period (P10). -/
  producedEvidenceUnder500 : Bool := false
  /-- Number of separate occurrences of processing, depositing, negotiating or seeking payment in violation (P13). -/
  occurrences : Nat := 1
  deriving DecidableEq, Repr

/-- Whether the person violates Civ. Code 1748.7 (a) or (b), after considering the exemptions in subdivision (c) (P01-P10, P17). Does not cover remedies. -/
/- P01/P02: "No person shall process, deposit, negotiate, or obtain payment of a credit card charge through a retailer's account ... if that retailer did not furnish or agree to furnish the goods or services which are the subject of the charge." (b) the same for a retailer who permits it.
   P03: "Subdivisions (a) and (b) do not apply to any of the following": (1)/(2) on-premises of a general merchandise retailer; (3)/(4) franchisee/franchisor; (5) issuer, financial institution or affiliate; (6) "A person who processes ... less than five hundred dollars ($500) ... in any one year period", who "shall have the burden of producing evidence".
   P17: general merchandise retailer: "more than 100 different types of goods or services ... continuously ... throughout a period which includes the immediately preceding five years."
   Plainest reading: exemption (6) is for the processing person only (the processor role), since it speaks of a person who processes. -/
def isViolation (c : Case) : Bool :=
  let generalMerchandise : Bool := decide (c.typesOffered > 100) && c.offeredContinuouslyFiveYears
  let underFiveHundred : Bool :=
    c.role == Role.processor && decide (c.maxCentsInAnyOneYear < 50000) && c.producedEvidenceUnder500
  let exempt : Bool :=
    (c.onPremisesOfGeneralMerchandiseRetailer && generalMerchandise)
    || c.franchiseeViaFranchisor
    || c.issuerOrFinancialInstitutionOrAffiliate
    || underFiveHundred
  !c.retailerFurnishedOrAgreed && !exempt

/-- Number of separate misdemeanor offenses (P12, P13): for a processor in violation, one per occurrence; for a permitting retailer in violation, 1; 0 if no violation. -/
/- P12: "Any person who violates this section shall be guilty of a misdemeanor."
   P13: "Each occurrence in which a person processes, deposits, negotiates, or otherwise seeks to obtain payment of a credit card charge in violation of subdivision (a) constitutes a separate offense." -/
def misdemeanorCount (c : Case) : Nat :=
  if isViolation c then
    match c.role with
    | Role.processor => c.occurrences
    | Role.permittingRetailer => 1
  else 0

#guard isViolation ({} : Case) == true
#guard isViolation ({ retailerFurnishedOrAgreed := true } : Case) == false
#guard isViolation ({ role := Role.permittingRetailer } : Case) == true
#guard isViolation ({ issuerOrFinancialInstitutionOrAffiliate := true } : Case) == false
#guard isViolation ({ franchiseeViaFranchisor := true } : Case) == false
#guard isViolation ({ onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 101, offeredContinuouslyFiveYears := true } : Case) == false
#guard isViolation ({ onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 100, offeredContinuouslyFiveYears := true } : Case) == true
#guard isViolation ({ onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 101 } : Case) == true
#guard isViolation ({ maxCentsInAnyOneYear := 49999, producedEvidenceUnder500 := true } : Case) == false
#guard isViolation ({ maxCentsInAnyOneYear := 50000, producedEvidenceUnder500 := true } : Case) == true
#guard isViolation ({ maxCentsInAnyOneYear := 49999 } : Case) == true
#guard misdemeanorCount ({ occurrences := 3 } : Case) == 3
#guard misdemeanorCount ({ role := Role.permittingRetailer, occurrences := 3 } : Case) == 1
#guard misdemeanorCount ({ retailerFurnishedOrAgreed := true, occurrences := 3 } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- processor, retailer did not furnish (P01): subdivision (a) violation, no exemption
#guard (isViolation {} == true)

-- retailer furnished goods (P01): prohibition only where retailer did not furnish
#guard (isViolation {retailerFurnishedOrAgreed := true} == false)

-- permitting retailer violation (P02): subdivision (b)
#guard (isViolation {role := Role.permittingRetailer} == true)

-- permitting retailer that furnished (P02): no violation
#guard (isViolation {role := Role.permittingRetailer, retailerFurnishedOrAgreed := true} == false)

-- on premises of GMR, 101 types, 5 years (P04 P17): exemption (c)(1); more than 100 types
#guard (isViolation {onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 101, offeredContinuouslyFiveYears := true} == false)

-- on premises, exactly 100 types (P04 P17): must be more than 100 types
#guard (isViolation {onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 100, offeredContinuouslyFiveYears := true} == true)

-- on premises, 101 types, not five years (P04 P17): must be continuous throughout preceding five years
#guard (isViolation {onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 101, offeredContinuouslyFiveYears := false} == true)

-- GMR but not on its premises (P04): exemption requires furnishing on GMR premises
#guard (isViolation {typesOffered := 500, offeredContinuouslyFiveYears := true} == true)

-- GMR permitting on-premises person (P05 P17): exemption (c)(2)
#guard (isViolation {role := Role.permittingRetailer, onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 101, offeredContinuouslyFiveYears := true} == false)

-- permitting retailer with 100 types (P05 P17): not a general merchandise retailer
#guard (isViolation {role := Role.permittingRetailer, onPremisesOfGeneralMerchandiseRetailer := true, typesOffered := 100, offeredContinuouslyFiveYears := true} == true)

-- franchisee (P06): exemption (c)(3)
#guard (isViolation {franchiseeViaFranchisor := true} == false)

-- franchisor permitting franchisee (P07): exemption (c)(4)
#guard (isViolation {role := Role.permittingRetailer, franchiseeViaFranchisor := true} == false)

-- card issuer or financial institution (P08): exemption (c)(5)
#guard (isViolation {issuerOrFinancialInstitutionOrAffiliate := true} == false)

-- under $500 with evidence (P09 P10): less than $500 in any one year period
#guard (isViolation {maxCentsInAnyOneYear := 49999, producedEvidenceUnder500 := true} == false)

-- exactly $500 (P09): must be less than $500
#guard (isViolation {maxCentsInAnyOneYear := 50000, producedEvidenceUnder500 := true} == true)

-- over $500 (P09): not less than $500
#guard (isViolation {maxCentsInAnyOneYear := 50001} == true)

-- processor 3 occurrences (P12 P13): each occurrence a separate offense
#guard (misdemeanorCount {occurrences := 3} == 3)

-- processor 1 occurrence (P12 P13): one offense
#guard (misdemeanorCount {occurrences := 1} == 1)

-- no violation, no offense (P12): no violation
#guard (misdemeanorCount {retailerFurnishedOrAgreed := true, occurrences := 3} == 0)

-- exempt franchisee, no offense (P06 P12): exempt
#guard (misdemeanorCount {franchiseeViaFranchisor := true, occurrences := 4} == 0)

end CaliforniaLaw.CIV.S1748_7
