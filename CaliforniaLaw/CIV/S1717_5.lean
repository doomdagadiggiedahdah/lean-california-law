/-!
# Civil Code § 1717.5

Status: **passed**

## The law

Stats. 2025, Ch. 28, Sec. 1 (AB 78, 2025-26 session). In force from 2026-01-01.

**P01** (a) (1) Except as otherwise provided by law or where waived by the parties to an agreement, in any action on a contract based on a book account, as defined in Section 337a of the Code of Civil Procedure, entered into on or after January 1, 1987, which does not provide for attorney’s fees and costs, as provided in Section 1717, the party who is determined to be the party prevailing on the contract shall be entitled to reasonable attorney’s fees, as provided below, in addition to other costs.

**P02** The prevailing party on the contract shall be the party who recovered a greater relief in the action on the contract.

**P03** The court may determine that there is no party prevailing on the contract for purposes of this
section.

**P04** (2) Reasonable attorney’s fees awarded pursuant to this section for the prevailing party bringing the action on the book account shall be fixed by the court in an amount that shall not exceed the lesser of: (1) one thousand two hundred dollars ($1,200)
for book accounts based upon an obligation owing by a natural person for goods, moneys, or services which were primarily for personal, family, or household purposes; and one thousand six hundred dollars ($1,600) for all other book accounts to which this section applies; or (2) 25 percent of the principal obligation owing under the contract.

**P05** (3) For the party against whom the obligation on the book account was asserted in the action subject to this section, if that party is found to have no obligation owing on a book account, the court shall award that prevailing party reasonable attorney’s fees not to exceed one thousand two hundred dollars ($1,200) for book accounts based upon an obligation owing by a natural person for goods, moneys, or services which were primarily for personal, family, or household purposes, and one thousand
six hundred dollars
($1,600) for all other book accounts to which this section applies.

**P06** These attorney’s fees shall be an element of the costs of the suit.

**P07** (4) If there is a written agreement between the parties signed by the person to be charged, the fees provided by this section may not be imposed unless that agreement contains a statement that the prevailing party in any action between the parties is entitled to the fees provided by this section.

**P08** (b) The attorney’s fees allowed pursuant to this section shall be
the lesser of either the maximum amount allowed by this section, the amount provided by any default attorney’s fee schedule adopted by the court applicable to the suit, or an amount as otherwise provided by the court.

**P09** Any claim for attorney’s fees pursuant to this section in excess of the amounts set forth in the default attorney’s fee schedule shall be reasonable attorney’s fees, as proved by the party, as actual and necessary for the claim that is subject to this section.

**P10** (c) (1) This section does not apply to any action in which an insurance company is a party nor shall an insurance company, surety, or guarantor be liable under this section, in the absence of a specific contractual provision, for the attorney’s fees and costs awarded a prevailing party against its insured.

**P11** (2) This section does not apply to any action in which a bank, a savings association, a federal association, a state or federal credit union, or a subsidiary, affiliate, or holding company of any of those entities, or an authorized industrial loan company, a licensed consumer finance lender, or a licensed commercial finance lender, is a party.
-/

/-!
## Choices made where the text is open

- P10: the second half (an insurer, surety or guarantor is not liable for fees awarded against its insured unless the contract says so) is not modelled; the header has no field for who would pay. I only apply the first half (no fee when an insurance company is a party).
- P08/P09: "lesser of ... an amount as otherwise provided by the court" and the later rule that a claim above the schedule is allowed "as proved" seem to pull in different directions. I return the lesser of the statutory cap, the schedule, and the court's amount, and do not model the proof route in P09.
- P04: 25 percent of principal is rounded down to whole cents.
- P05: if the party against whom the claim was made did not defeat the claim entirely (owes something but claimant did not recover greater relief), I return 0. The text does not say who prevails then.
- P02/P05: if both claimantRecoveredGreaterRelief and obligorFoundNoObligation are set, I use the obligor rule. That combination should not occur.
- P07: if there is no signed written agreement, the fee statement is not needed.
- P01: "otherwise provided by law" and "waived by the parties" are used as plain yes/no flags. The header has no way to say a waiver was partial.
- P04 "lesser of (1) ... or (2)": the $1,200/$1,600 limits are used as the first limb and 25 percent of principal as the second. The clause "and one thousand six hundred dollars" is read as part of the same first limb.
- Obligor prevails (claimant did not recover greater relief) but is not found to owe nothing: whether any fee is available.
- Rounding of 25 percent of a principal not divisible by 4 cents.
- Both claimantRecoveredGreaterRelief and obligorFoundNoObligation true (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- Suppose the court finds no prevailing party (P03) while also finding that the obligor owes nothing (P05 'shall award that prevailing party'). The code gives 0. P05 refers to 'that prevailing party', so letting P03's finding control is a fair reading.
- Take a defendant who recovered greater relief (P02) but was not found to owe nothing. Neither P04 (the party bringing the action) nor P05 (no obligation owing) sets a cap for them, and the code gives 0. The section's words do not clearly fix their award.
- P10's second clause says an insurer, surety, or guarantor is not liable for fees awarded against its insured unless a specific contract provision says so. This is about who pays, and no field models it. It does not change the maximum fee.
-/

namespace CaliforniaLaw.CIV.S1717_5

/-- A calendar date. -/
structure CalDate where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- An action on a book account (CIV 1717.5). -/
structure Case where
  /-- P01: the action is on a contract based on a book account (CCP 337a). -/
  isBookAccountAction : Bool := false
  /-- P01: date the contract was entered into. -/
  contractDate : CalDate := {}
  /-- P01: the contract itself provides for attorney's fees and costs (as in Section 1717). -/
  contractProvidesFees : Bool := false
  /-- P01: the parties waived this section's fees. -/
  waivedByParties : Bool := false
  /-- P01: otherwise provided by law (one yes/no field) that displaces this section. -/
  otherwiseProvidedByLaw : Bool := false
  /-- P02, P03: the court determined there is no party prevailing on the contract. -/
  courtFindsNoPrevailingParty : Bool := false
  /-- P02: the party bringing the action on the book account recovered greater relief on the contract. -/
  claimantRecoveredGreaterRelief : Bool := false
  /-- P05: the party against whom the obligation was asserted was found to have no obligation owing. -/
  obligorFoundNoObligation : Bool := false
  /-- P04: the obligation is owed by a natural person for goods, moneys or services primarily for personal, family, or household purposes. -/
  personalFamilyHousehold : Bool := false
  /-- P04: principal obligation owing under the contract, in cents. -/
  principalObligationCents : Nat := 0
  /-- P07: there is a written agreement between the parties signed by the person to be charged. -/
  hasSignedWrittenAgreement : Bool := false
  /-- P07: that agreement contains a statement that the prevailing party in any action is entitled to the fees provided by this section. -/
  agreementHasFeeStatement : Bool := false
  /-- P10: an insurance company is a party to the action. -/
  insuranceCompanyIsParty : Bool := false
  /-- P11: a bank, savings association, federal association, credit union, their subsidiary/affiliate/holding company, or a licensed industrial loan company or consumer or commercial finance lender is a party. -/
  financialInstitutionIsParty : Bool := false
  /-- P08: amount in cents provided by a default attorney's fee schedule adopted by the court, if any. -/
  defaultScheduleCents : Option Nat := none
  /-- P08: another amount in cents the court provides, if any. -/
  courtOtherAmountCents : Option Nat := none
  deriving DecidableEq, Repr

/-- Maximum attorney's fee in cents that may be awarded to the prevailing party under this section (P04, P05, P08), including to the claimant (lesser of dollar cap and 25% of principal) or to the obligor found to owe nothing. 0 if no fee is available under this section. Does not cover costs or fees claimed beyond a default schedule on proof (P09). -/
-- P01: "in any action on a contract based on a book account ... entered into on or after January 1, 1987, which does not provide for attorney's fees and costs ..., the party who is determined to be the party prevailing on the contract shall be entitled to reasonable attorney's fees ..." "The court may determine that there is no party prevailing on the contract."
-- P04: "shall not exceed the lesser of: (1) one thousand two hundred dollars ($1,200) for book accounts based upon an obligation owing by a natural person for ... personal, family, or household purposes; and one thousand six hundred dollars ($1,600) for all other book accounts ...; or (2) 25 percent of the principal obligation owing under the contract."
-- P05: "if that party is found to have no obligation owing on a book account, the court shall award that prevailing party reasonable attorney's fees not to exceed [$1,200 / $1,600]" (no 25 percent limit).
-- P07: "If there is a written agreement between the parties signed by the person to be charged, the fees ... may not be imposed unless that agreement contains a statement that the prevailing party ... is entitled to the fees ..."
-- P08: "The attorney's fees allowed ... shall be the lesser of either the maximum amount allowed by this section, the amount provided by any default attorney's fee schedule ..., or an amount as otherwise provided by the court."
-- P10: "This section does not apply to any action in which an insurance company is a party ..."
-- P11: "This section does not apply to any action in which a bank, a savings association, ... is a party."
-- Plain readings: 25 percent is rounded down to a whole cent; if neither side prevails as P02/P05 describe, the cap is 0.
def maxFeeCents (c : Case) : Nat :=
  let applies := c.isBookAccountAction && decide (c.contractDate.year ≥ 1987)
    && !c.contractProvidesFees && !c.waivedByParties && !c.otherwiseProvidedByLaw
    && !c.insuranceCompanyIsParty && !c.financialInstitutionIsParty
    && (!c.hasSignedWrittenAgreement || c.agreementHasFeeStatement)
    && !c.courtFindsNoPrevailingParty
  let dollarCap : Nat := if c.personalFamilyHousehold then 120000 else 160000
  let base : Nat :=
    if c.obligorFoundNoObligation then dollarCap
    else if c.claimantRecoveredGreaterRelief then min dollarCap (c.principalObligationCents / 4)
    else 0
  let s1 : Nat := match c.defaultScheduleCents with
    | some x => min base x
    | none => base
  let s2 : Nat := match c.courtOtherAmountCents with
    | some x => min s1 x
    | none => s1
  if applies then s2 else 0

def tBase : Case :=
  { isBookAccountAction := true, contractDate := { year := 1987, month := 1, day := 1 },
    claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 1000000 }

-- 25 percent of principal is more than the cap: cap wins
#guard maxFeeCents tBase = 120000
-- 25 percent exactly equals the cap
#guard maxFeeCents { tBase with principalObligationCents := 480000 } = 120000
-- one cent under the point where 25 percent equals the cap
#guard maxFeeCents { tBase with principalObligationCents := 479999 } = 119999
-- small principal: 25 percent wins
#guard maxFeeCents { tBase with principalObligationCents := 100000 } = 25000
-- other book accounts use 1600
#guard maxFeeCents { tBase with personalFamilyHousehold := false } = 160000
-- contract date one day before 1987
#guard maxFeeCents { tBase with contractDate := { year := 1986, month := 12, day := 31 } } = 0
-- obligor found no obligation: dollar cap, no 25 percent limit
#guard maxFeeCents { tBase with claimantRecoveredGreaterRelief := false, obligorFoundNoObligation := true, principalObligationCents := 0 } = 120000
-- neither side prevailed
#guard maxFeeCents { tBase with claimantRecoveredGreaterRelief := false } = 0
#guard maxFeeCents { tBase with courtFindsNoPrevailingParty := true } = 0
#guard maxFeeCents { tBase with contractProvidesFees := true } = 0
#guard maxFeeCents { tBase with insuranceCompanyIsParty := true } = 0
#guard maxFeeCents { tBase with financialInstitutionIsParty := true } = 0
-- written agreement without the statement
#guard maxFeeCents { tBase with hasSignedWrittenAgreement := true } = 0
#guard maxFeeCents { tBase with hasSignedWrittenAgreement := true, agreementHasFeeStatement := true } = 120000
-- schedule and court amounts: lesser wins
#guard maxFeeCents { tBase with defaultScheduleCents := some 50000 } = 50000
#guard maxFeeCents { tBase with defaultScheduleCents := some 200000 } = 120000
#guard maxFeeCents { tBase with defaultScheduleCents := some 50000, courtOtherAmountCents := some 40000 } = 40000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consumer, 25% below cap (P01 P04): 25% of $4,000 = $1,000 < $1,200
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 100000)

-- consumer, 25% equals cap (P04): 25% of $4,800 = $1,200
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 480000} == 120000)

-- consumer, 25% just over cap (P04): 25% = $1,200.01, capped at $1,200
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 480004} == 120000)

-- consumer, 25% just under cap (P04): 25% = $1,199.99
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 479996} == 119999)

-- consumer, large principal (P04): $1,200 cap
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 800000} == 120000)

-- business, large principal (P04): $1,600 cap
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := false, principalObligationCents := 800000} == 160000)

-- business, 25% below cap (P04): 25% of $6,000 = $1,500
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := false, principalObligationCents := 600000} == 150000)

-- business, 25% equals cap (P04): 25% of $6,400 = $1,600
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := false, principalObligationCents := 640000} == 160000)

-- business, 25% just under cap (P04): 25% = $1,599.99
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := false, principalObligationCents := 639996} == 159999)

-- obligor owes nothing, consumer (P05): $1,200 cap, no 25% limit for obligor
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, obligorFoundNoObligation := true, personalFamilyHousehold := true, principalObligationCents := 40000} == 120000)

-- obligor owes nothing, business (P05): $1,600 cap
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, obligorFoundNoObligation := true, personalFamilyHousehold := false, principalObligationCents := 40000} == 160000)

-- no prevailing party (P03): court found no prevailing party
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, courtFindsNoPrevailingParty := true, personalFamilyHousehold := true, principalObligationCents := 800000} == 0)

-- contract Dec 31 1986 (P01): before January 1, 1987
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 1986, month := 12, day := 31}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 0)

-- contract Jan 1 1987 (P01): on or after January 1, 1987
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 1987, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 100000)

-- contract provides fees (P01): section covers contracts without fee provision
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, contractProvidesFees := true, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 0)

-- waived (P01): waived by parties
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, waivedByParties := true, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 0)

-- not a book account action (P01): book accounts only
#guard (maxFeeCents {isBookAccountAction := false, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 0)

-- insurance company party (P10): does not apply
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, insuranceCompanyIsParty := true, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 0)

-- bank party (P11): does not apply
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, financialInstitutionIsParty := true, obligorFoundNoObligation := true, personalFamilyHousehold := false, principalObligationCents := 400000} == 0)

-- signed agreement without fee statement (P07): fees may not be imposed
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, hasSignedWrittenAgreement := true, agreementHasFeeStatement := false, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 0)

-- signed agreement with fee statement (P07): statement present
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, hasSignedWrittenAgreement := true, agreementHasFeeStatement := true, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 400000} == 100000)

-- default schedule lower (P08): lesser of max and schedule
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 800000, defaultScheduleCents := some 50000} == 50000)

-- default schedule higher (P08): statutory max lower
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, claimantRecoveredGreaterRelief := true, personalFamilyHousehold := true, principalObligationCents := 800000, defaultScheduleCents := some 200000} == 120000)

-- court amount lowest (P08): lesser of the three
#guard (maxFeeCents {isBookAccountAction := true, contractDate := {year := 2000, month := 1, day := 1}, obligorFoundNoObligation := true, personalFamilyHousehold := false, principalObligationCents := 800000, defaultScheduleCents := some 50000, courtOtherAmountCents := some 30000} == 30000)

end CaliforniaLaw.CIV.S1717_5
