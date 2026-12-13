/-!
# Labor Code § 1021.5

Status: **passed**

## The law

Stats. 2003, Ch. 329, Sec. 7 (AB 276, 2003-04 session). In force from 2004-01-01.

**P01** Any person who holds a valid state contractor’s license issued pursuant to Chapter 9 (commencing with Section 7000) of Division 3 of the Business and Professions Code, and who willingly and knowingly enters into a contract with any person to perform services for which a license is required as an independent contractor, and that person does not meet the burden of proof of independent contractor status pursuant to Section 2750.5 or hold a valid state contractor’s license, shall be subject to a civil penalty in the amount of two hundred dollars ($200) per person so contracted with for each day of the contract.

**P02** The civil penalties provided for by this section are in addition to any other penalty provided by law.
-/

/-!
## Choices made where the text is open

- "does not meet the burden of proof ... or hold a valid state contractor's license" could mean the person fails either test, or fails both. I read it as failing both (a person who meets the burden or holds a license is not penalised).
- Does "each day of the contract" count the contract's full length in days, or only the days the other person actually worked? I used the header's days field.
- Whether the burden of proof under Section 2750.5 is met is taken as a given fact. That section is not in this text.
-/

/-!
## Points a checker marked as unclear or missing

- 'does not meet the burden of proof ... or hold a valid state contractor's license' is read as 'neither', so the penalty applies only if the person fails both. This is the natural reading, and the code follows it.
- 'days of the contract' is taken as a plain count supplied by the user. How to count contract days (calendar days or days worked) can't be expressed.
-/

namespace CaliforniaLaw.LAB.S1021_5

/-- One contract the licensed contractor entered into with a person (LAB 1021.5 P01). -/
structure Contract where
  /-- The contract is to perform services for which a license is required, as an independent contractor (P01). -/
  licensedServicesAsIndependentContractor : Bool := false
  /-- The licensee entered into it willingly and knowingly (P01). -/
  willingAndKnowing : Bool := false
  /-- The other person meets the burden of proof of independent contractor status under Section 2750.5 (P01). -/
  meetsIndependentContractorBurden : Bool := false
  /-- The other person holds a valid state contractor's license (P01). -/
  otherHoldsValidLicense : Bool := false
  /-- Number of persons so contracted with under this contract (P01). -/
  persons : Nat := 0
  /-- Number of days of the contract (P01). -/
  days : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about the contracting party. -/
structure Case where
  /-- The party holds a valid state contractor's license under Bus. & Prof. Code Division 3, Chapter 9 (P01). -/
  holdsValidContractorLicense : Bool := false
  /-- The contracts entered into by that party (P01). -/
  contracts : List Contract := []
  deriving DecidableEq, Repr

/- P01: "...who willingly and knowingly enters into a contract with any person to perform services for which a license is required as an independent contractor, and that person does not meet the burden of proof of independent contractor status pursuant to Section 2750.5 or hold a valid state contractor's license, shall be subject to a civil penalty in the amount of two hundred dollars ($200) per person so contracted with for each day of the contract."
   Reading chosen: "does not meet the burden ... or hold a license" means the person does neither (not (A or B)). -/
/-- Helper: penalty in cents for one qualifying contract (20000 per person per day). -/
def contractPenaltyCents (k : Contract) : Nat :=
  if k.licensedServicesAsIndependentContractor && k.willingAndKnowing
      && !k.meetsIndependentContractorBurden && !k.otherHoldsValidLicense
  then 20000 * k.persons * k.days else 0

/-- Total civil penalty under this section, in cents: $200 (20000 cents) per person per day of each qualifying contract, summed over contracts. Does NOT include other penalties provided by law (P02). -/
def civilPenaltyCents (c : Case) : Nat :=
  if c.holdsValidContractorLicense then
    c.contracts.foldl (fun acc k => acc + contractPenaltyCents k) 0
  else 0

def testQualifying : Contract :=
  { licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 2, days := 3 }

#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [testQualifying] } == 120000
#guard civilPenaltyCents { holdsValidContractorLicense := false, contracts := [testQualifying] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [{ testQualifying with willingAndKnowing := false }] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [{ testQualifying with meetsIndependentContractorBurden := true }] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [{ testQualifying with otherHoldsValidLicense := true }] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [{ testQualifying with licensedServicesAsIndependentContractor := false }] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [{ testQualifying with persons := 1, days := 1 }] } == 20000
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [{ testQualifying with days := 0 }] } == 0
#guard civilPenaltyCents { holdsValidContractorLicense := true, contracts := [testQualifying, { testQualifying with persons := 1, days := 1 }] } == 140000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one person one day (P01): $200 x 1 x 1
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 1, days := 1}]} == 20000)

-- 3 persons 5 days (P01): $200 x 3 x 5 = $3000
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 3, days := 5}]} == 300000)

-- unlicensed party (P01): applies only to holders of a valid license
#guard (civilPenaltyCents {holdsValidContractorLicense := false, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 3, days := 5}]} == 0)

-- not willing and knowing (P01): must be willingly and knowingly
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := false, persons := 3, days := 5}]} == 0)

-- not licensed services (P01): must be services requiring a license as IC
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := false, willingAndKnowing := true, persons := 3, days := 5}]} == 0)

-- other meets IC burden (P01): penalty only if the person neither meets burden nor holds license
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, meetsIndependentContractorBurden := true, persons := 3, days := 5}]} == 0)

-- other holds license (P01): penalty only if the person neither meets burden nor holds license
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, otherHoldsValidLicense := true, persons := 3, days := 5}]} == 0)

-- two qualifying contracts (P01): 200x2x3=1200 plus 200x1x10=2000 = $3200
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 2, days := 3}, {licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 1, days := 10}]} == 320000)

-- one qualifying, one not (P01): only first counts: $1200
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 2, days := 3}, {licensedServicesAsIndependentContractor := true, willingAndKnowing := true, otherHoldsValidLicense := true, persons := 1, days := 10}]} == 120000)

-- zero days (P01): per day; no days
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 2, days := 0}]} == 0)

-- zero persons (P01): per person; none
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 0, days := 7}]} == 0)

-- no contracts (P01): nothing to penalize
#guard (civilPenaltyCents {holdsValidContractorLicense := true} == 0)

-- 1 person 30 days (P01): $200 x 30 = $6000
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, persons := 1, days := 30}]} == 600000)

-- other both meets burden and licensed (P01): not a qualifying contract
#guard (civilPenaltyCents {holdsValidContractorLicense := true, contracts := [{licensedServicesAsIndependentContractor := true, willingAndKnowing := true, meetsIndependentContractorBurden := true, otherHoldsValidLicense := true, persons := 1, days := 1}]} == 0)

end CaliforniaLaw.LAB.S1021_5
