/-!
# Code of Civil Procedure § 369

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 12 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) The following persons may sue without joining as parties the persons for whose benefit the action is prosecuted:

**P02** (1) A personal representative, as defined in subdivision (a) of Section 58 of the Probate Code.

**P03** (2) A trustee of an express trust.

**P04** (3) Except for a person upon whom a power of sale has been conferred pursuant to a deed of trust or
mortgage, a person with whom, or in whose name, a contract is made for the benefit of another.

**P05** (4) Any other person expressly authorized by statute.

**P06** (b) Notwithstanding subdivision (a), a trustee upon whom a power of sale has been conferred pursuant to a deed of trust or mortgage may sue to exercise the trustee’s powers and duties pursuant to Chapter 2 (commencing with Section 2920) of Title 14 of Part 4 of Division 3 of the Civil Code.
-/

/-!
## Choices made where the text is open

- The exception in paragraph (3) is read as applying only to paragraph (3). A power-of-sale trustee who is also a trustee of an express trust (paragraph (2)) or a personal representative still qualifies under that paragraph. Confirm.
- Subdivision (b) is read as letting a power-of-sale trustee sue without joinder only to exercise the Chapter 2 powers and duties (flag suitIsToExerciseTrusteePowersUnderCh2), not for other suits.
- The "power of sale" exception in (a)(3) is read as turning on the plaintiff's power of sale (header flag hasPowerOfSaleUnderDeedOfTrustOrMortgage), not only on being a trustee.
- A trustee of an express trust (or personal representative) who also holds a power of sale under a deed of trust or mortgage, suing other than under Ch 2: whether the (a)(3) power-of-sale exception, or the fact that (b) specially governs deed-of-trust trustees, takes them out of (a)(1)/(a)(2).
-/

/-!
## Points a checker marked as unclear or missing

- P06 says the power-of-sale trustee 'may sue' to exercise its Chapter 2 powers; it does not literally say 'without joining beneficiaries'. The code merges (b) into the same output as (a). A fair reading, since (b) is framed as 'notwithstanding subdivision (a)'.
- the power of sale appears in two fields (hasPowerOfSaleUnderDeedOfTrustOrMortgage for the P04 exception, isTrusteeWithPowerOfSale for P06). Inconsistent inputs (trustee with power of sale but hasPowerOfSale=false) could give odd results, but that is a mismatch in the inputs, not in the rule.
-/

namespace CaliforniaLaw.CCP.S369

/-- Facts about a plaintiff suing for the benefit of others. -/
structure Case where
  /-- The plaintiff is a personal representative as defined in Probate Code 58(a) (P02). -/
  isPersonalRepresentative : Bool := false
  /-- The plaintiff is a trustee of an express trust (P03). -/
  isTrusteeOfExpressTrust : Bool := false
  /-- The plaintiff is a person with whom, or in whose name, a contract is made for the benefit of another (P04). -/
  hasContractForBenefitOfAnother : Bool := false
  /-- The plaintiff has a power of sale conferred under a deed of trust or mortgage (P04, P06). -/
  hasPowerOfSaleUnderDeedOfTrustOrMortgage : Bool := false
  /-- The plaintiff is expressly authorized by statute to sue (P05). -/
  expresslyAuthorizedByStatute : Bool := false
  /-- The suit is to exercise the trustee's powers and duties under Civil Code Title 14 Part 4 Division 3 Chapter 2 (Section 2920 etc.) (P06). -/
  suitIsToExerciseTrusteePowersUnderCh2 : Bool := false
  /-- The plaintiff is a trustee under a deed of trust or mortgage with the power of sale (P06). -/
  isTrusteeWithPowerOfSale : Bool := false
  deriving DecidableEq, Repr

/-- Whether the plaintiff may sue without joining as parties the persons for whose benefit the action is prosecuted, including the trustee case of P06 (P01 to P06). Does not cover other rules of standing. -/
-- (a)(1) "A personal representative"; (2) "A trustee of an express trust";
-- (3) "Except for a person upon whom a power of sale has been conferred pursuant to a deed of
--     trust or mortgage, a person with whom, or in whose name, a contract is made for the benefit of another";
-- (4) "Any other person expressly authorized by statute."
-- (b) "Notwithstanding subdivision (a), a trustee upon whom a power of sale has been conferred
--     ... may sue to exercise the trustee's powers and duties pursuant to Chapter 2 ..."
-- The "Except" attaches only to paragraph (3). Paragraphs (1), (2), (4) are unaffected.
def maySueWithoutJoining (c : Case) : Bool :=
  c.isPersonalRepresentative ||
  c.isTrusteeOfExpressTrust ||
  (c.hasContractForBenefitOfAnother && !c.hasPowerOfSaleUnderDeedOfTrustOrMortgage) ||
  c.expresslyAuthorizedByStatute ||
  (c.isTrusteeWithPowerOfSale && c.suitIsToExerciseTrusteePowersUnderCh2)

#guard maySueWithoutJoining ({} : Case) == false
#guard maySueWithoutJoining ({ isPersonalRepresentative := true } : Case) == true
#guard maySueWithoutJoining ({ isTrusteeOfExpressTrust := true } : Case) == true
#guard maySueWithoutJoining ({ hasContractForBenefitOfAnother := true } : Case) == true
#guard maySueWithoutJoining ({ hasContractForBenefitOfAnother := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true } : Case) == false
#guard maySueWithoutJoining ({ expresslyAuthorizedByStatute := true } : Case) == true
#guard maySueWithoutJoining ({ isTrusteeWithPowerOfSale := true, suitIsToExerciseTrusteePowersUnderCh2 := true } : Case) == true
#guard maySueWithoutJoining ({ isTrusteeWithPowerOfSale := true } : Case) == false
#guard maySueWithoutJoining ({ suitIsToExerciseTrusteePowersUnderCh2 := true } : Case) == false
#guard maySueWithoutJoining ({ hasContractForBenefitOfAnother := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true, isTrusteeWithPowerOfSale := true, suitIsToExerciseTrusteePowersUnderCh2 := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nobody listed (P01): no category of (a) or (b)
#guard (maySueWithoutJoining {} == false)

-- personal representative (P01 P02): (a)(1)
#guard (maySueWithoutJoining {isPersonalRepresentative := true} == true)

-- trustee of express trust (P01 P03): (a)(2)
#guard (maySueWithoutJoining {isTrusteeOfExpressTrust := true} == true)

-- contract for benefit of another (P01 P04): (a)(3)
#guard (maySueWithoutJoining {hasContractForBenefitOfAnother := true} == true)

-- contract but power of sale holder (P04): (a)(3) excepts a person with a power of sale under deed of trust or mortgage
#guard (maySueWithoutJoining {hasContractForBenefitOfAnother := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true} == false)

-- expressly authorized by statute (P01 P05): (a)(4)
#guard (maySueWithoutJoining {expresslyAuthorizedByStatute := true} == true)

-- statute plus power of sale and contract (P04 P05): the power-of-sale exception is only in (a)(3); (a)(4) still applies
#guard (maySueWithoutJoining {expresslyAuthorizedByStatute := true, hasContractForBenefitOfAnother := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true} == true)

-- trustee with power of sale suing under Ch 2 (P06): (b)
#guard (maySueWithoutJoining {isTrusteeWithPowerOfSale := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true, suitIsToExerciseTrusteePowersUnderCh2 := true} == true)

-- trustee with power of sale, suit not under Ch 2 (P04 P06): (b) only for suits to exercise Ch 2 powers
#guard (maySueWithoutJoining {isTrusteeWithPowerOfSale := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true, suitIsToExerciseTrusteePowersUnderCh2 := false} == false)

-- Ch 2 suit but not such a trustee (P06): (b) only for trustee with power of sale
#guard (maySueWithoutJoining {suitIsToExerciseTrusteePowersUnderCh2 := true} == false)

-- contract, power of sale, trustee, Ch 2 suit (P04 P06): (b) applies notwithstanding (a)
#guard (maySueWithoutJoining {hasContractForBenefitOfAnother := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true, isTrusteeWithPowerOfSale := true, suitIsToExerciseTrusteePowersUnderCh2 := true} == true)

-- contract, power of sale, trustee, no Ch 2 suit (P04 P06): (a)(3) excepted and (b) not met
#guard (maySueWithoutJoining {hasContractForBenefitOfAnother := true, hasPowerOfSaleUnderDeedOfTrustOrMortgage := true, isTrusteeWithPowerOfSale := true} == false)

end CaliforniaLaw.CCP.S369
