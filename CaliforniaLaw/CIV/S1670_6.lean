/-!
# Civil Code § 1670.6

Status: **passed**

## The law

Stats. 2003, Ch. 77, Sec. 1 (AB 88, 2003-04 session). In force from 2004-01-01.

**P01** A contract with a consumer located in California for the purchase of a good or service that is made in connection with a telephone solicitation made in or from outside of California and is primarily for personal, family, or household use, is unlawful if, with respect to that telephone solicitation, the telemarketer is in violation of Section 310.4(a)(6)(i) of, or has not complied with Section 310.5(a)(5) of, the Federal Trade Commission’s Telemarketing Sales Rule (16 C.F.R.

**P02** Part 310), as published in the Federal Register, Volume 68, Number 19, on January 29,
2003.

**P03** This section shall apply only to those entities subject to, and does not apply to any transaction exempted under Section 310.6 of, the Telemarketing Sales Rule (16 C.F.R.

**P04** Part 310), as published in the Federal Register, Volume 68, Number 19, on January 29, 2003.
-/

/-!
## Choices made where the text is open

- "Made in or from outside of California" could mean made from outside California only, or made in California or from outside it; I used the single header fact solicitationFromOutsideCalifornia.
- Whether the content of 16 C.F.R. 310.4(a)(6)(i), 310.5(a)(5) and 310.6 is as of the 2003 publication or as later amended is not in this section; I take the violation and exemption facts as given.
- solicitationFromOutsideCalifornia = false: "made in or from outside of California" can be read as "made in California, or from outside California" (covering everywhere) or as "made in or from a place outside California", so whether this fact matters is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'telephone solicitation made in or from outside of California' can be read as 'made in California or from outside California', which covers any origin and makes it no condition at all. It can also be read as requiring an origin outside California. The code requires solicitationFromOutsideCalifornia=true (default true), and the field's doc copies the statutory wording. Under the first reading, a call made inside California with the flag set false would wrongly give false. The field's meaning follows the text, so this is not a clear counterexample.
- Effective date (in force from 2004-01-01) is not modeled. A contract made before 2004 would still be called unlawful.
- Whether an entity is 'subject to' the TSR, and what 310.6 exempts, come from the external federal rule (as published 68 FR 19, Jan 29 2003). They are taken as given Bools.
-/

namespace CaliforniaLaw.CIV.S1670_6

/-- Facts about a contract made in connection with a telephone solicitation. -/
structure Case where
  /-- The consumer is located in California (P01). -/
  consumerInCalifornia : Bool := true
  /-- The contract is for purchase of a good or service (P01). -/
  isPurchaseOfGoodOrService : Bool := true
  /-- The contract was made in connection with a telephone solicitation (P01). -/
  madeInConnectionWithSolicitation : Bool := true
  /-- The solicitation was made in or from outside California (P01). -/
  solicitationFromOutsideCalifornia : Bool := true
  /-- The contract is primarily for personal, family, or household use (P01). -/
  primarilyPersonalUse : Bool := true
  /-- The telemarketer violated 16 C.F.R. 310.4(a)(6)(i) with respect to the solicitation (P01). -/
  violated310_4_a_6_i : Bool := false
  /-- The telemarketer did not comply with 16 C.F.R. 310.5(a)(5) with respect to the solicitation (P01). -/
  notComplied310_5_a_5 : Bool := false
  /-- The telemarketer is an entity subject to the Telemarketing Sales Rule (P03). -/
  subjectToTelemarketingRule : Bool := true
  /-- The transaction is exempted under 16 C.F.R. 310.6 (P03). -/
  exemptUnder310_6 : Bool := false
  deriving DecidableEq, Repr

/-- True if the contract is unlawful under this section (P01, P03). Does not cover remedies. -/
-- P01: "A contract with a consumer located in California for the purchase of a good or service
-- that is made in connection with a telephone solicitation made in or from outside of California
-- and is primarily for personal, family, or household use, is unlawful if, with respect to that
-- telephone solicitation, the telemarketer is in violation of Section 310.4(a)(6)(i) of, or has
-- not complied with Section 310.5(a)(5) of, the ... Telemarketing Sales Rule"
-- P03: "This section shall apply only to those entities subject to, and does not apply to any
-- transaction exempted under Section 310.6 of, the Telemarketing Sales Rule"
-- The "or" joins the two violations only; all the contract conditions are "and".
def contractUnlawful (c : Case) : Bool :=
  c.consumerInCalifornia && c.isPurchaseOfGoodOrService && c.madeInConnectionWithSolicitation
    && c.solicitationFromOutsideCalifornia && c.primarilyPersonalUse
    && (c.violated310_4_a_6_i || c.notComplied310_5_a_5)
    && c.subjectToTelemarketingRule && !c.exemptUnder310_6

#guard contractUnlawful { violated310_4_a_6_i := true } = true
#guard contractUnlawful { notComplied310_5_a_5 := true } = true
#guard contractUnlawful { violated310_4_a_6_i := true, notComplied310_5_a_5 := true } = true
#guard contractUnlawful {} = false
#guard contractUnlawful { violated310_4_a_6_i := true, consumerInCalifornia := false } = false
#guard contractUnlawful { violated310_4_a_6_i := true, isPurchaseOfGoodOrService := false } = false
#guard contractUnlawful { violated310_4_a_6_i := true, madeInConnectionWithSolicitation := false } = false
#guard contractUnlawful { violated310_4_a_6_i := true, solicitationFromOutsideCalifornia := false } = false
#guard contractUnlawful { violated310_4_a_6_i := true, primarilyPersonalUse := false } = false
#guard contractUnlawful { violated310_4_a_6_i := true, subjectToTelemarketingRule := false } = false
#guard contractUnlawful { notComplied310_5_a_5 := true, exemptUnder310_6 := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violation (P01): telemarketer neither violated 310.4(a)(6)(i) nor failed 310.5(a)(5)
#guard (contractUnlawful {} == false)

-- violated 310.4(a)(6)(i) (P01 P02): all elements met
#guard (contractUnlawful {violated310_4_a_6_i := true} == true)

-- not complied 310.5(a)(5) (P01 P02): either breach suffices
#guard (contractUnlawful {notComplied310_5_a_5 := true} == true)

-- both breaches (P01): either or both
#guard (contractUnlawful {violated310_4_a_6_i := true, notComplied310_5_a_5 := true} == true)

-- consumer outside California (P01): consumer must be located in California
#guard (contractUnlawful {violated310_4_a_6_i := true, consumerInCalifornia := false} == false)

-- not purchase of good or service (P01): contract must be for purchase of good or service
#guard (contractUnlawful {violated310_4_a_6_i := true, isPurchaseOfGoodOrService := false} == false)

-- not in connection with solicitation (P01): must be made in connection with telephone solicitation
#guard (contractUnlawful {notComplied310_5_a_5 := true, madeInConnectionWithSolicitation := false} == false)

-- business use (P01): must be primarily personal, family, household use
#guard (contractUnlawful {violated310_4_a_6_i := true, primarilyPersonalUse := false} == false)

-- entity not subject to rule (P03 P04): applies only to entities subject to the rule
#guard (contractUnlawful {violated310_4_a_6_i := true, subjectToTelemarketingRule := false} == false)

-- exempt transaction (P03 P04): does not apply to transactions exempted under 310.6
#guard (contractUnlawful {violated310_4_a_6_i := true, exemptUnder310_6 := true} == false)

-- exempt with both breaches (P03): exemption overrides breaches
#guard (contractUnlawful {violated310_4_a_6_i := true, notComplied310_5_a_5 := true, exemptUnder310_6 := true} == false)

-- not subject and exempt (P03): both limits fail
#guard (contractUnlawful {notComplied310_5_a_5 := true, subjectToTelemarketingRule := false, exemptUnder310_6 := true} == false)

-- exempt without breach (P01 P03): no breach and exempt
#guard (contractUnlawful {exemptUnder310_6 := true} == false)

-- not subject, non-compliance only (P03): applies only to entities subject to the rule
#guard (contractUnlawful {notComplied310_5_a_5 := true, subjectToTelemarketingRule := false} == false)

end CaliforniaLaw.CIV.S1670_6
