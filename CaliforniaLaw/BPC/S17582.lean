/-!
# Business and Professions Code § 17582

Status: **passed**

## The law

Stats. 2002, Ch. 998, Sec. 1 (AB 2474, 2001-02 session). In force from 2003-01-01.

**P01** (a) Any engine coolant or antifreeze sold in this state after January 1, 2004, that is manufactured after July 1, 2003, and that contains more than 10 percent ethylene glycol, shall include denatonium benzoate at a minimum of 30 parts per million as a bittering agent within the product so as to render it unpalatable.

**P02** Another aversive agent may be used if it meets or exceeds the degree of aversion in test subjects obtained by utilizing the formulation of 30 parts per million of denatonium benzoate in antifreeze.

**P03** Any manufacturer
or packager of a product subject to this section shall maintain a record of the trade name, scientific name, and active ingredients of any bittering agent used pursuant to this chapter.

**P04** Information and documentation maintained pursuant to this section shall be furnished to any member of the public upon request.

**P05** (b) (1) A manufacturer, distributor, recycler, or seller of an automotive product that is required to contain an aversive agent under this section is not liable to any person for any personal injury, death, or property damage that results from the inclusion of denatonium benzoate in ethylene glycol antifreeze.

**P06** (2) The limitation on liability provided by this subdivision is only applicable if denatonium benzoate is included in ethylene glycol antifreeze in concentrations mandated by this section.

**P07** (3) The limitation on liability provided by this subdivision does not apply if the personal injury, death, or property damage results from willful or wanton misconduct by the manufacturer, distributor, recycler, or seller of the ethylene glycol antifreeze.

**P08** (c) This section shall not be construed to apply to any of the following:

**P09** (1) The sale of a motor vehicle that contains engine coolant or antifreeze.

**P10** (2) Wholesale containers of antifreeze containing 55 gallons or more of the antifreeze.
-/

/-!
## Choices made where the text is open

- P01: "after January 1, 2004" and "after July 1, 2003" are read as strictly later than those dates (the date itself is not covered). Confirm.
- P10: I read the exemption as a wholesale container holding 55 gallons or more (container size rounded down, so 54.9 is not exempt). Confirm whether "wholesale" has a legal meaning that needs more facts.
- P05: the liability limit is read to require a product that is required to contain an agent (P01 conditions met). Does it also apply to products outside P01 (for example sold before 2004)?
- P06: if another aversive agent is used instead of denatonium benzoate, I treat the limit as unavailable (no denatonium benzoate included). Confirm.
- P05: the limit mentions "ethylene glycol antifreeze"; I did not add a separate ethylene glycol test beyond P01's more-than-10-percent rule.
- P03 record keeping (trade name, scientific name, active ingredients) and P04 public access are not modelled because no signature covers them (the header has a recordKept field but no function for it).
- The header lacks a fact for whether "manufacturer or packager" duties in P03 apply to a packager only; not needed for the three functions.
-/

/-!
## Points a checker marked as unclear or missing

- 'after January 1, 2004' and 'after July 1, 2003' are read as strictly after, so a sale on 2004-01-01 is not covered. That is a fair reading.
- The liability shield (P05-P07) requires a product that is under a duty to contain the agent, including after the (c) exclusions. That matches 'required to contain an aversive agent under this section'.
- Ethylene glycol content is stored in hundredths of a percent, and the rounding rule is not stated. Content such as 10.004% would be stored as 1000 and treated as not covered, although it is more than 10 percent.
- The record-keeping duty (P03) and the duty to furnish records to the public (P04) have fields but no function deciding them.
-/

namespace CaliforniaLaw.BPC.S17582

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2004
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The defendant's role (P05). -/
inductive Role where
  /-- Manufacturer (P05). -/
  | manufacturer
  /-- Distributor (P05). -/
  | distributor
  /-- Recycler (P05). -/
  | recycler
  /-- Seller (P05). -/
  | seller
  /-- A packager that is none of the above (P03, not named in P05). -/
  | packagerOnly
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one engine coolant or antifreeze product. -/
structure Case where
  /-- Date the product was manufactured (P01). -/
  manufactureDate : Date := {}
  /-- Date the product is sold in this state (P01). -/
  saleDate : Date := {}
  /-- Ethylene glycol content in hundredths of a percent (1000 = 10.00%) (P01). -/
  ethyleneGlycolHundredthsPercent : Nat := 0
  /-- Parts per million of denatonium benzoate in the product (P01, P06). 30 or more is the mandated concentration. -/
  denatoniumPpm : Nat := 0
  /-- The product uses another aversive agent that meets or exceeds the aversion of 30 ppm denatonium benzoate in antifreeze (P02). -/
  otherAgentMeetsAversion : Bool := false
  /-- The sale is of a motor vehicle that contains engine coolant or antifreeze (P09). -/
  saleOfMotorVehicle : Bool := false
  /-- The product is in a wholesale container (P10). -/
  wholesaleContainer : Bool := false
  /-- Gallons of antifreeze in the container, rounded down (P10). A wholesale container of 55 gallons or more is exempt. -/
  containerGallons : Nat := 1
  /-- A manufacturer or packager keeps a record of trade name, scientific name and active ingredients of the bittering agent (P03). -/
  recordKept : Bool := false
  /-- The defendant's role in relation to the product (P05). -/
  defendantRole : Role := Role.seller
  /-- The injury, death or property damage results from the inclusion of denatonium benzoate in the antifreeze (P05), as opposed to some other cause such as ethylene glycol toxicity. -/
  harmFromDenatoniumInclusion : Bool := false
  /-- The harm (injury, death, property damage) results from willful or wanton misconduct of the manufacturer, distributor, recycler or seller (P07). -/
  harmFromWillfulMisconduct : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a date as a single comparable number (year, month, day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- 1 if the product must contain a bittering agent under this section (sold after 2004-01-01, manufactured after 2003-07-01, over 10% ethylene glycol, not exempt under (c)), else 0 (P01, P08-P10). Does NOT cover whether it complies. -/
/- P01: "sold in this state after January 1, 2004, that is manufactured after July 1, 2003, and that contains more than 10 percent ethylene glycol"
   "after" is read as strictly later than the named date (so a sale on 2004-01-01 itself is not covered).
   P08-P10: "This section shall not be construed to apply to ... (1) The sale of a motor vehicle that contains engine coolant or antifreeze.
   (2) Wholesale containers of antifreeze containing 55 gallons or more of the antifreeze." -/
def requiresBitteringAgent (c : Case) : Nat :=
  if decide (dateKey c.saleDate > 20040101)
      && decide (dateKey c.manufactureDate > 20030701)
      && decide (c.ethyleneGlycolHundredthsPercent > 1000)
      && !c.saleOfMotorVehicle
      && !(c.wholesaleContainer && decide (c.containerGallons ≥ 55)) then 1 else 0

/-- 1 if the product that must contain an agent does satisfy the requirement (30 ppm denatonium benzoate or an equally aversive agent) (P01-P02), else 1 also if no agent is required. Does NOT cover record keeping. -/
/- P01: "shall include denatonium benzoate at a minimum of 30 parts per million"
   P02: "Another aversive agent may be used if it meets or exceeds the degree of aversion ... of 30 parts per million". -/
def meetsBitteringRequirement (c : Case) : Nat :=
  if requiresBitteringAgent c == 0 then 1
  else if decide (c.denatoniumPpm ≥ 30) || c.otherAgentMeetsAversion then 1 else 0

/-- Helper: the roles named in the liability limit (P05). -/
def isShieldedRole (r : Role) : Bool :=
  r == Role.manufacturer || r == Role.distributor || r == Role.recycler || r == Role.seller

/-- 1 if the defendant (manufacturer, distributor, recycler or seller, of a product required to contain an agent, with denatonium benzoate at the mandated 30 ppm or more, harm from the inclusion of denatonium benzoate, no willful or wanton misconduct) is not liable under P05-P07, else 0. 0 does not mean liable, only that this shield is unavailable. -/
/- P05: "A manufacturer, distributor, recycler, or seller of an automotive product that is required to contain an aversive agent under this section
   is not liable ... for any personal injury, death, or property damage that results from the inclusion of denatonium benzoate"
   P06: "only applicable if denatonium benzoate is included ... in concentrations mandated by this section."
   P07: "does not apply if the ... damage results from willful or wanton misconduct". -/
def liabilityLimitApplies (c : Case) : Nat :=
  if requiresBitteringAgent c == 1
      && isShieldedRole c.defendantRole
      && decide (c.denatoniumPpm ≥ 30)
      && c.harmFromDenatoniumInclusion
      && !c.harmFromWillfulMisconduct then 1 else 0

/-- Test helper: a product that is covered by the section. -/
def coveredProduct : Case :=
  { manufactureDate := { year := 2003, month := 7, day := 2 }
    saleDate := { year := 2004, month := 1, day := 2 }
    ethyleneGlycolHundredthsPercent := 1001 }

#guard requiresBitteringAgent coveredProduct == 1
#guard requiresBitteringAgent { coveredProduct with saleDate := { year := 2004, month := 1, day := 1 } } == 0
#guard requiresBitteringAgent { coveredProduct with manufactureDate := { year := 2003, month := 7, day := 1 } } == 0
#guard requiresBitteringAgent { coveredProduct with ethyleneGlycolHundredthsPercent := 1000 } == 0
#guard requiresBitteringAgent { coveredProduct with saleOfMotorVehicle := true } == 0
#guard requiresBitteringAgent { coveredProduct with wholesaleContainer := true, containerGallons := 55 } == 0
#guard requiresBitteringAgent { coveredProduct with wholesaleContainer := true, containerGallons := 54 } == 1
#guard meetsBitteringRequirement { coveredProduct with denatoniumPpm := 29 } == 0
#guard meetsBitteringRequirement { coveredProduct with denatoniumPpm := 30 } == 1
#guard meetsBitteringRequirement { coveredProduct with otherAgentMeetsAversion := true } == 1
#guard meetsBitteringRequirement ({} : Case) == 1
#guard liabilityLimitApplies { coveredProduct with denatoniumPpm := 30, harmFromDenatoniumInclusion := true } == 1
#guard liabilityLimitApplies { coveredProduct with denatoniumPpm := 29, harmFromDenatoniumInclusion := true } == 0
#guard liabilityLimitApplies { coveredProduct with denatoniumPpm := 30, harmFromDenatoniumInclusion := true, harmFromWillfulMisconduct := true } == 0
#guard liabilityLimitApplies { coveredProduct with denatoniumPpm := 30, harmFromDenatoniumInclusion := true, defendantRole := Role.packagerOnly } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary covered antifreeze requires agent (P01): sold after 2004-01-01, made after 2003-07-01, over 10% EG
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500} == 1)

-- exactly 10.00% ethylene glycol (P01): must contain more than 10 percent
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 1000} == 0)

-- 10.01% ethylene glycol (P01): more than 10 percent
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 1001} == 1)

-- manufactured exactly July 1 2003 (P01): must be manufactured after July 1, 2003
#guard (requiresBitteringAgent {manufactureDate := ⟨2003, 7, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500} == 0)

-- manufactured July 2 2003 (P01): after July 1, 2003
#guard (requiresBitteringAgent {manufactureDate := ⟨2003, 7, 2⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500} == 1)

-- sold Dec 31 2003 (P01): must be sold after January 1, 2004
#guard (requiresBitteringAgent {manufactureDate := ⟨2003, 8, 1⟩, saleDate := ⟨2003, 12, 31⟩, ethyleneGlycolHundredthsPercent := 9500} == 0)

-- sold Jan 2 2004 (P01): after January 1, 2004
#guard (requiresBitteringAgent {manufactureDate := ⟨2003, 8, 1⟩, saleDate := ⟨2004, 1, 2⟩, ethyleneGlycolHundredthsPercent := 9500} == 1)

-- sale of motor vehicle containing antifreeze (P08 P09): (c)(1) exclusion
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, saleOfMotorVehicle := true} == 0)

-- wholesale container exactly 55 gallons (P10): 55 gallons or more excluded
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, wholesaleContainer := true, containerGallons := 55} == 0)

-- wholesale container 54 gallons (P10): under 55 gallons not excluded
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, wholesaleContainer := true, containerGallons := 54} == 1)

-- non-wholesale 100 gallon container (P10): exclusion only for wholesale containers
#guard (requiresBitteringAgent {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, containerGallons := 100} == 1)

-- required, 30 ppm (P01): minimum of 30 ppm met
#guard (meetsBitteringRequirement {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 30} == 1)

-- required, 29 ppm, no other agent (P01): below 30 ppm minimum
#guard (meetsBitteringRequirement {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 29} == 0)

-- required, other equally aversive agent (P02): P02 alternative agent allowed
#guard (meetsBitteringRequirement {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, otherAgentMeetsAversion := true} == 1)

-- not required, no agent (P01): 1 if no agent is required
#guard (meetsBitteringRequirement {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 1000} == 1)

-- seller shielded at 30 ppm (P05 P06): all conditions met
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 30, defendantRole := Role.seller, harmFromDenatoniumInclusion := true} == 1)

-- recycler shielded (P05): recycler is listed
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 40, defendantRole := Role.recycler, harmFromDenatoniumInclusion := true} == 1)

-- 29 ppm, no shield (P06): only at mandated concentration
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 29, defendantRole := Role.manufacturer, harmFromDenatoniumInclusion := true} == 0)

-- other aversive agent, no shield (P05 P06): shield requires denatonium benzoate at mandated concentration
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, otherAgentMeetsAversion := true, defendantRole := Role.manufacturer, harmFromDenatoniumInclusion := true} == 0)

-- willful misconduct (P07): P07 exception
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 30, defendantRole := Role.distributor, harmFromDenatoniumInclusion := true, harmFromWillfulMisconduct := true} == 0)

-- packager only (P05): packager not listed in P05
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 30, defendantRole := Role.packagerOnly, harmFromDenatoniumInclusion := true} == 0)

-- harm not from denatonium (P05): shield only for harm resulting from inclusion of denatonium benzoate
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 9500, denatoniumPpm := 30, defendantRole := Role.seller} == 0)

-- product not required to contain agent (P05): P05 limited to products required to contain an agent
#guard (liabilityLimitApplies {manufactureDate := ⟨2004, 6, 1⟩, saleDate := ⟨2005, 6, 1⟩, ethyleneGlycolHundredthsPercent := 1000, denatoniumPpm := 30, defendantRole := Role.seller, harmFromDenatoniumInclusion := true} == 0)

end CaliforniaLaw.BPC.S17582
