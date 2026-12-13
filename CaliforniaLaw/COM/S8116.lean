/-!
# Commercial Code § 8116

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A securities intermediary that receives a financial asset and establishes a security entitlement to the financial asset in favor of an entitlement holder is a purchaser for value of the financial asset.

**P02** A securities intermediary that acquires a security entitlement to a financial asset from another securities intermediary acquires the security entitlement for value if the securities intermediary acquiring the security entitlement establishes a security entitlement to the financial asset in favor of an entitlement holder.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 - when the conditions fail the code returns 0, meaning 'this section does not make it for value', not 'it is not for value'. The section states no converse.
-/

namespace CaliforniaLaw.COM.S8116

/-- Facts about a securities intermediary (COM 8116). -/
structure Case where
  /-- P01: the intermediary receives a financial asset. -/
  receivesFinancialAsset : Bool := false
  /-- P02: the intermediary acquires a security entitlement to a financial asset from another securities intermediary. -/
  acquiresEntitlementFromOtherIntermediary : Bool := false
  /-- P01/P02: the intermediary establishes a security entitlement to the financial asset in favor of an entitlement holder. -/
  establishesEntitlementForHolder : Bool := false
  deriving DecidableEq, Repr

/-- P01: 1 if the intermediary is a purchaser for value of the financial asset (receives the asset and establishes an entitlement for a holder); 0 otherwise. Does NOT cover the P02 case. -/
/- "A securities intermediary that receives a financial asset and establishes a security entitlement to the financial asset in favor of an entitlement holder is a purchaser for value of the financial asset." Both conditions are needed ("and"). -/
def isPurchaserForValue (c : Case) : Nat :=
  if c.receivesFinancialAsset && c.establishesEntitlementForHolder then 1 else 0

/-- P02: 1 if the intermediary acquires the security entitlement for value (acquires it from another intermediary and establishes an entitlement for a holder); 0 otherwise. -/
/- "A securities intermediary that acquires a security entitlement to a financial asset from another securities intermediary acquires the security entitlement for value if the securities intermediary acquiring the security entitlement establishes a security entitlement to the financial asset in favor of an entitlement holder." -/
def acquiresEntitlementForValue (c : Case) : Nat :=
  if c.acquiresEntitlementFromOtherIntermediary && c.establishesEntitlementForHolder then 1 else 0

-- Tests
#guard isPurchaserForValue { receivesFinancialAsset := true, establishesEntitlementForHolder := true } == 1
#guard isPurchaserForValue { receivesFinancialAsset := true, establishesEntitlementForHolder := false } == 0
#guard isPurchaserForValue { receivesFinancialAsset := false, establishesEntitlementForHolder := true } == 0
#guard isPurchaserForValue {} == 0
#guard isPurchaserForValue { acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := true } == 0
#guard acquiresEntitlementForValue { acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := true } == 1
#guard acquiresEntitlementForValue { acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := false } == 0
#guard acquiresEntitlementForValue { acquiresEntitlementFromOtherIntermediary := false, establishesEntitlementForHolder := true } == 0
#guard acquiresEntitlementForValue {} == 0
#guard acquiresEntitlementForValue { receivesFinancialAsset := true, establishesEntitlementForHolder := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- receives and establishes - purchaser (P01): both elements of P01
#guard (isPurchaserForValue {receivesFinancialAsset := true, establishesEntitlementForHolder := true} == 1)

-- receives only (P01): no entitlement established
#guard (isPurchaserForValue {receivesFinancialAsset := true} == 0)

-- establishes only (P01): did not receive asset
#guard (isPurchaserForValue {establishesEntitlementForHolder := true} == 0)

-- nothing - purchaser (P01): no elements
#guard (isPurchaserForValue {} == 0)

-- acquires from intermediary only, purchaser question (P01): P01 needs receipt of the financial asset
#guard (isPurchaserForValue {acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := true} == 0)

-- acquires and establishes - for value (P02): both elements of P02
#guard (acquiresEntitlementForValue {acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := true} == 1)

-- acquires only (P02): no entitlement established
#guard (acquiresEntitlementForValue {acquiresEntitlementFromOtherIntermediary := true} == 0)

-- establishes only - for value (P02): not acquired from another intermediary
#guard (acquiresEntitlementForValue {establishesEntitlementForHolder := true} == 0)

-- nothing - for value (P02): no elements
#guard (acquiresEntitlementForValue {} == 0)

-- receives and establishes - P02 question (P02): P02 needs acquisition from another intermediary
#guard (acquiresEntitlementForValue {receivesFinancialAsset := true, establishesEntitlementForHolder := true} == 0)

-- all three - both (P01 P02): both provisions met
#guard (isPurchaserForValue {receivesFinancialAsset := true, acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := true} == 1 && acquiresEntitlementForValue {receivesFinancialAsset := true, acquiresEntitlementFromOtherIntermediary := true, establishesEntitlementForHolder := true} == 1)

-- receives and acquires but establishes nothing (P01 P02): establishment required by both
#guard (isPurchaserForValue {receivesFinancialAsset := true, acquiresEntitlementFromOtherIntermediary := true} == 0 && acquiresEntitlementForValue {receivesFinancialAsset := true, acquiresEntitlementFromOtherIntermediary := true} == 0)

end CaliforniaLaw.COM.S8116
