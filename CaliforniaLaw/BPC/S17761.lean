/-!
# Business and Professions Code § 17761

Status: **passed**

## The law

Stats. 1997, Ch. 310, Sec. 2 (SB 170, 1997-98 session). In force from 1998-01-01.

**P01** It is unlawful for any person to issue any trading stamp unless the stamp has imprinted on it both of the following:

**P02** (a) The name of the trading stamp company that is responsible for the redemption of the stamp.

**P03** (b) The redeemable value of the stamp in cents, mills, or fraction of cents.
-/

/-!
## Points a checker marked as unclear or missing

- There is no fact saying whether a stamp is actually being issued. The function assumes issuance is taking place, which matches its stated scope.
-/

namespace CaliforniaLaw.BPC.S17761

/-- Facts about a trading stamp being issued (BPC 17761). -/
structure Case where
  /-- P02 (a): the stamp has imprinted on it the name of the trading stamp company responsible for its redemption. -/
  hasCompanyNameImprinted : Bool := false
  /-- P03 (b): the stamp has imprinted on it its redeemable value in cents, mills, or fraction of cents. -/
  hasRedeemableValueImprinted : Bool := false
  deriving DecidableEq, Repr

/-- Whether it is unlawful for a person to issue this trading stamp (P01). True = unlawful. Does not cover penalties. -/
/- P01: "It is unlawful for any person to issue any trading stamp unless the stamp has imprinted on it both of the following:
   (a) The name of the trading stamp company that is responsible for the redemption of the stamp.
   (b) The redeemable value of the stamp in cents, mills, or fraction of cents."
   "both": missing either item makes issuing unlawful. -/
def issuanceUnlawful (c : Case) : Bool :=
  !(c.hasCompanyNameImprinted && c.hasRedeemableValueImprinted)

#guard issuanceUnlawful { hasCompanyNameImprinted := true, hasRedeemableValueImprinted := true } == false
#guard issuanceUnlawful { hasCompanyNameImprinted := true, hasRedeemableValueImprinted := false } == true
#guard issuanceUnlawful { hasCompanyNameImprinted := false, hasRedeemableValueImprinted := true } == true
#guard issuanceUnlawful { hasCompanyNameImprinted := false, hasRedeemableValueImprinted := false } == true
#guard issuanceUnlawful ({} : Case) == true
#guard issuanceUnlawful { hasCompanyNameImprinted := true } == true
#guard issuanceUnlawful { hasRedeemableValueImprinted := true } == true
#guard (!issuanceUnlawful { hasCompanyNameImprinted := true, hasRedeemableValueImprinted := true }) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both imprinted (P01 P02 P03): both required items present
#guard (issuanceUnlawful {hasCompanyNameImprinted := true, hasRedeemableValueImprinted := true} == false)

-- only company name (P01 P03): value missing
#guard (issuanceUnlawful {hasCompanyNameImprinted := true} == true)

-- only value (P01 P02): company name missing
#guard (issuanceUnlawful {hasRedeemableValueImprinted := true} == true)

-- neither (P01): both missing
#guard (issuanceUnlawful {} == true)

-- both imprinted (explicit fields, decide) (P01 P02 P03): both items present, lawful
#guard (decide (issuanceUnlawful {hasRedeemableValueImprinted := true, hasCompanyNameImprinted := true} = false))

-- only company name, value explicitly false (P01 P03): redeemable value missing
#guard (decide (issuanceUnlawful {hasCompanyNameImprinted := true, hasRedeemableValueImprinted := false} = true))

-- only value, name explicitly false (P01 P02): company name missing
#guard (decide (issuanceUnlawful {hasCompanyNameImprinted := false, hasRedeemableValueImprinted := true} = true))

-- neither, explicitly false (P01): nothing imprinted
#guard (decide (issuanceUnlawful {hasCompanyNameImprinted := false, hasRedeemableValueImprinted := false} = true))

-- both imprinted, negated form (P01 P02 P03): lawful when both present
#guard (!(issuanceUnlawful {hasCompanyNameImprinted := true, hasRedeemableValueImprinted := true}))

-- missing value, direct form (P03): (b) required
#guard (issuanceUnlawful {hasCompanyNameImprinted := true, hasRedeemableValueImprinted := false})

-- missing name, direct form (P02): (a) required
#guard (issuanceUnlawful {hasCompanyNameImprinted := false, hasRedeemableValueImprinted := true})

-- neither, direct form (P01): both missing
#guard (issuanceUnlawful ({} : Case))

end CaliforniaLaw.BPC.S17761
