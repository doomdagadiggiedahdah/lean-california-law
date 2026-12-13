/-!
# Commercial Code § 8504

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A securities intermediary shall promptly obtain and thereafter maintain a financial asset in a quantity corresponding to the aggregate of all security entitlements it has established in favor of its entitlement holders with respect to that financial asset.

**P02** The securities intermediary may maintain those financial assets directly or through one or more other securities intermediaries.

**P03** (b) Except to the extent otherwise agreed by its entitlement holder, a securities intermediary may not grant any security interests in a financial asset it is obligated to maintain pursuant to subdivision (a).

**P04** (c) A securities intermediary satisfies the duty in subdivision (a) if it does either of the following:

**P05** (1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement holder and the securities intermediary.

**P06** (2) In the absence of
agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards to obtain and maintain the financial asset.

**P07** (d) This section does not apply to a clearing corporation that is itself the obligor of an option or similar obligation to which its entitlement holders have security entitlements.
-/

/-!
## Choices made where the text is open

- When an agreement exists but the intermediary did not act as agreed, can due care alone satisfy the duty? I read (c)(2) "in the absence of agreement" as barring it, so no.
- For a clearing corporation excused by (d), should satisfiesDuty be true (no duty) and maySecurityInterest be true (no bar)? I chose true for both.
- Whether `maySecurityInterest` or `satisfiesDuty` should return true or false for a clearing corporation obligor (P07): the section does not apply, but the Bool has no "not applicable" value.
- Whether `maySecurityInterest` is true with no entitlements, when there is no asset the intermediary must maintain.
-/

/-!
## Points a checker marked as unclear or missing

- for a P07 clearing corporation, the section does not apply. The code returns requiredQuantity = 0, maySecurityInterest = true and satisfiesDuty = true to mean 'this section imposes nothing'. That is a fair encoding of non-application.
- P06 applies only 'in the absence of agreement'. The code makes due care irrelevant once any agreement exists, even if the agreement does not address the duty. This matches the plain words.
- P03 'to the extent otherwise agreed' is a single Bool (holderAgreedToSecurityInterests). The code cannot express an agreement that allows security interests only partly, for example for only some units or purposes.
- P01 'promptly obtain' is not modeled. No function gives an answer about timing.
- P02 (holding directly or through other intermediaries) is not modeled. It is permissive, so leaving it out changes no answer.
-/

namespace CaliforniaLaw.COM.S8504

/-- A securities intermediary and one financial asset (P01). -/
structure Case where
  /-- Quantities of each security entitlement the intermediary has established for its
      entitlement holders in this financial asset, in units of the asset (P01). -/
  entitlements : List Nat := []
  /-- The intermediary is a clearing corporation that is itself the obligor of an option or
      similar obligation to which its entitlement holders have security entitlements (P07). -/
  isClearingCorpObligor : Bool := false
  /-- The entitlement holder agreed that the intermediary may grant security interests in the
      asset (P03). -/
  holderAgreedToSecurityInterests : Bool := false
  /-- The intermediary and entitlement holder agreed on how the duty is to be handled (P05). -/
  agreementExists : Bool := false
  /-- The intermediary acted as agreed (meaningful only if an agreement exists) (P05). -/
  actedAsAgreed : Bool := false
  /-- The intermediary exercised due care under reasonable commercial standards to obtain and
      maintain the asset (P06). -/
  exercisedDueCare : Bool := false
  deriving DecidableEq, Repr

/-- Quantity of the financial asset the intermediary must obtain and maintain, in units of the
    asset: the sum of all entitlements, or 0 if the section does not apply (P01, P07). Does not
    cover whether it is held directly or through other intermediaries (P02). -/
/- "(a) A securities intermediary shall promptly obtain and thereafter maintain a financial asset in a quantity corresponding to the aggregate of all security entitlements it has established ... (d) This section does not apply to a clearing corporation that is itself the obligor of an option or similar obligation ..." -/
def requiredQuantity (c : Case) : Nat :=
  if c.isClearingCorpObligor then 0 else c.entitlements.foldl (· + ·) 0

/-- Whether the intermediary may grant security interests in the asset it must maintain (P03). -/
/- "(b) Except to the extent otherwise agreed by its entitlement holder, a securities intermediary may not grant any security interests in a financial asset it is obligated to maintain pursuant to subdivision (a)."
   Reading: for a clearing corporation under (d) the section imposes no bar, so true. -/
def maySecurityInterest (c : Case) : Bool :=
  c.isClearingCorpObligor || c.holderAgreedToSecurityInterests

/-- Whether the intermediary satisfies the duty in (a) via agreement or due care (P04-P06). -/
/- "(c) A securities intermediary satisfies the duty in subdivision (a) if it does either of the following: (1) The securities intermediary acts with respect to the duty as agreed upon ... (2) In the absence of agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards ..."
   Reading: (2) is available only when there is no agreement; with an agreement, (1) governs. A clearing corporation under (d) has no duty, so true. -/
def satisfiesDuty (c : Case) : Bool :=
  if c.isClearingCorpObligor then true
  else if c.agreementExists then c.actedAsAgreed
  else c.exercisedDueCare

#guard requiredQuantity { entitlements := [3, 4, 5] } = 12
#guard requiredQuantity {} = 0
#guard requiredQuantity { entitlements := [7] } = 7
#guard requiredQuantity { entitlements := [3, 4, 5], isClearingCorpObligor := true } = 0
#guard !maySecurityInterest {}
#guard maySecurityInterest { holderAgreedToSecurityInterests := true }
#guard maySecurityInterest { isClearingCorpObligor := true }
#guard satisfiesDuty { agreementExists := true, actedAsAgreed := true }
#guard !satisfiesDuty { agreementExists := true, actedAsAgreed := false, exercisedDueCare := true }
#guard satisfiesDuty { agreementExists := false, exercisedDueCare := true }
#guard !satisfiesDuty { agreementExists := false, exercisedDueCare := false }
#guard satisfiesDuty { isClearingCorpObligor := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no entitlements (P01): aggregate of no entitlements is zero
#guard (requiredQuantity {} == 0)

-- single entitlement (P01): quantity corresponding to the one entitlement
#guard (requiredQuantity {entitlements := [7]} == 7)

-- two entitlements summed (P01): aggregate of all entitlements 5+3
#guard (requiredQuantity {entitlements := [5, 3]} == 8)

-- three entitlements summed (P01): 100+250+1
#guard (requiredQuantity {entitlements := [100, 250, 1]} == 351)

-- clearing corporation obligor (P01 P07): section does not apply to clearing corporation that is obligor
#guard (requiredQuantity {entitlements := [5, 3], isClearingCorpObligor := true} == 0)

-- how held irrelevant to quantity, other facts set (P01 P02): agreement facts do not change the aggregate
#guard (requiredQuantity {entitlements := [10, 20], agreementExists := true, actedAsAgreed := true} == 30)

-- no holder agreement to security interest (P03): may not grant security interests except as agreed
#guard (maySecurityInterest {entitlements := [10]} == false)

-- holder agreed to security interest (P03): except to the extent otherwise agreed by entitlement holder
#guard (maySecurityInterest {entitlements := [10], holderAgreedToSecurityInterests := true} == true)

-- acted as agreed (P04 P05): acts as agreed satisfies duty
#guard (satisfiesDuty {entitlements := [10], agreementExists := true, actedAsAgreed := true} == true)

-- agreement exists but not followed (P04 P05 P06): did not act as agreed; due care route only in absence of agreement
#guard (satisfiesDuty {entitlements := [10], agreementExists := true} == false)

-- agreement exists, not followed, due care (P04 P05 P06): due care route applies only in absence of agreement
#guard (satisfiesDuty {entitlements := [10], agreementExists := true, exercisedDueCare := true} == false)

-- no agreement, due care (P04 P06): absence of agreement plus due care
#guard (satisfiesDuty {entitlements := [10], exercisedDueCare := true} == true)

-- no agreement, no due care (P04 P06): neither route met
#guard (satisfiesDuty {entitlements := [10]} == false)

-- agreement followed and due care (P04 P05): acted as agreed
#guard (satisfiesDuty {entitlements := [10], agreementExists := true, actedAsAgreed := true, exercisedDueCare := true} == true)

end CaliforniaLaw.COM.S8504
