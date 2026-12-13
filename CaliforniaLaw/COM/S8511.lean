/-!
# Commercial Code § 8511

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) Except as otherwise provided in subdivisions (b) and (c), if a securities intermediary does not have sufficient interests in a particular financial asset to satisfy both its obligations to entitlement holders who have security entitlements to that financial asset and its obligation to a creditor of the securities intermediary who has a security interest in that financial asset, the claims of entitlement holders, other than the creditor, have priority over the claim of the creditor.

**P02** (b) A claim of a creditor of a securities intermediary who has a security interest in a financial asset held by a securities intermediary has priority over claims of the securities intermediary’s entitlement holders who have security entitlements with respect to that financial asset if the creditor has control over the financial asset.

**P03** (c) If a clearing corporation does not have sufficient financial assets to satisfy both its
obligations to entitlement holders who have security entitlements with respect to a financial asset and its obligation to a creditor of the clearing corporation who has a security interest in that financial asset, the claim of the creditor has priority over the claims of entitlement holders.
-/

/-!
## Choices made where the text is open

- P02 (control) is read as applying only to a securities intermediary that is not a clearing corporation; for a clearing corporation the creditor wins anyway under P03.
- P01 gives no rule for a creditor with no security interest or for sufficient assets: result is notDetermined.
- P01 excludes the creditor itself when it is also an entitlement holder; no fact for that in the header, so it is not modelled.
- P02 "has priority ... if the creditor has control" is read as always winning when control exists, even when a shortfall is not shown; the shortfall is still required here (hasSufficientAssets false) as in P01. Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- The text of P02 (b) has no shortfall condition. The code returns notDetermined when assets are sufficient, even if the creditor has control. Because (b) is drafted as an exception to the shortfall rule in (a), and priority only matters when there is a shortfall, this is a fair reading.
- P01 refers to 'sufficient interests' and P03 to 'sufficient financial assets'. The code uses a single hasSufficientAssets flag for both; a fair simplification.
-/

namespace CaliforniaLaw.COM.S8511

/-- Which claim ranks first. -/
inductive Winner where
  /-- Entitlement holders' claims (other than the creditor) have priority. -/
  | entitlementHolders
  /-- The creditor's claim has priority. -/
  | creditor
  /-- The section gives no priority rule for these facts. -/
  | notDetermined
  deriving DecidableEq, Repr

/-- Facts about a shortfall of a financial asset. -/
structure Case where
  /-- The debtor is a clearing corporation (P03); false means a securities intermediary other than one (P01). -/
  isClearingCorporation : Bool := false
  /-- The debtor has sufficient interests in the financial asset to satisfy both entitlement holders and the creditor (P01, P03). -/
  hasSufficientAssets : Bool := false
  /-- The creditor has a security interest in that financial asset (P01-P03). -/
  creditorHasSecurityInterest : Bool := false
  /-- The creditor has control over the financial asset (P02). -/
  creditorHasControl : Bool := false
  deriving DecidableEq, Repr

/-- Who has priority under COM 8511. notDetermined if assets suffice or the creditor has no
security interest in the asset. Does not say how much each claimant receives. -/
-- (a) "Except as otherwise provided in (b) and (c), if a securities intermediary does not have sufficient
-- interests ... the claims of entitlement holders, other than the creditor, have priority over the claim of the creditor."
-- (b) "A claim of a creditor ... who has a security interest ... has priority ... if the creditor has control"
-- (c) "If a clearing corporation does not have sufficient financial assets ... the claim of the creditor has priority"
def priority (c : Case) : Winner :=
  if c.hasSufficientAssets || !c.creditorHasSecurityInterest then .notDetermined
  else if c.isClearingCorporation then .creditor
  else if c.creditorHasControl then .creditor
  else .entitlementHolders

#guard priority {} = .notDetermined
#guard priority { creditorHasSecurityInterest := true } = .entitlementHolders
#guard priority { creditorHasSecurityInterest := true, creditorHasControl := true } = .creditor
#guard priority { creditorHasSecurityInterest := true, hasSufficientAssets := true } = .notDetermined
#guard priority { isClearingCorporation := true, creditorHasSecurityInterest := true } = .creditor
#guard priority { isClearingCorporation := true, creditorHasSecurityInterest := true, creditorHasControl := true } = .creditor
#guard priority { isClearingCorporation := true, creditorHasSecurityInterest := true, hasSufficientAssets := true } = .notDetermined
#guard priority { isClearingCorporation := true, creditorHasControl := true } = .notDetermined
#guard priority { creditorHasControl := true } = .notDetermined

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- intermediary shortfall, no control (P01): general rule: entitlement holders first
#guard (priority {isClearingCorporation := false, hasSufficientAssets := false, creditorHasSecurityInterest := true, creditorHasControl := false} == Winner.entitlementHolders)

-- intermediary shortfall, creditor control (P01 P02): creditor with control has priority
#guard (priority {isClearingCorporation := false, hasSufficientAssets := false, creditorHasSecurityInterest := true, creditorHasControl := true} == Winner.creditor)

-- clearing corp shortfall, no control (P03): clearing corporation creditor has priority
#guard (priority {isClearingCorporation := true, hasSufficientAssets := false, creditorHasSecurityInterest := true, creditorHasControl := false} == Winner.creditor)

-- clearing corp shortfall, control (P02 P03): clearing corporation creditor has priority
#guard (priority {isClearingCorporation := true, hasSufficientAssets := false, creditorHasSecurityInterest := true, creditorHasControl := true} == Winner.creditor)

-- intermediary sufficient (P01): no shortfall
#guard (priority {isClearingCorporation := false, hasSufficientAssets := true, creditorHasSecurityInterest := true, creditorHasControl := false} == Winner.notDetermined)

-- intermediary sufficient with control (P01 P02): assets suffice, per function spec
#guard (priority {isClearingCorporation := false, hasSufficientAssets := true, creditorHasSecurityInterest := true, creditorHasControl := true} == Winner.notDetermined)

-- clearing corp sufficient (P03): no shortfall
#guard (priority {isClearingCorporation := true, hasSufficientAssets := true, creditorHasSecurityInterest := true, creditorHasControl := false} == Winner.notDetermined)

-- clearing corp sufficient with control (P03): no shortfall
#guard (priority {isClearingCorporation := true, hasSufficientAssets := true, creditorHasSecurityInterest := true, creditorHasControl := true} == Winner.notDetermined)

-- intermediary no security interest (P01): creditor lacks security interest in asset
#guard (priority {isClearingCorporation := false, hasSufficientAssets := false, creditorHasSecurityInterest := false, creditorHasControl := false} == Winner.notDetermined)

-- intermediary no security interest, control (P02): P02 requires security interest
#guard (priority {isClearingCorporation := false, hasSufficientAssets := false, creditorHasSecurityInterest := false, creditorHasControl := true} == Winner.notDetermined)

-- clearing corp no security interest (P03): P03 requires security interest
#guard (priority {isClearingCorporation := true, hasSufficientAssets := false, creditorHasSecurityInterest := false, creditorHasControl := false} == Winner.notDetermined)

-- defaults (P01): no security interest
#guard (priority {} == Winner.notDetermined)

end CaliforniaLaw.COM.S8511
