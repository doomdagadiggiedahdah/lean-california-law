/-!
# Commercial Code § 8503

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) To the extent necessary for a securities intermediary to satisfy all security entitlements with respect to a particular financial asset, all interests in that financial asset held by the securities intermediary are held by the securities intermediary for the entitlement holders, are not property of the securities intermediary, and are not subject to claims of creditors of the securities intermediary, except as otherwise provided in Section 8511.

**P02** (b) An entitlement holder’s property interest with respect to a particular financial asset under subdivision (a) is a pro rata property interest in all interests in that financial asset held by the securities intermediary, without regard to the time the entitlement holder acquired the security entitlement or the time the securities intermediary acquired the interest in that financial asset.

**P03** (c) An entitlement holder’s property interest with respect to a particular
financial asset under subdivision (a) may be enforced against the securities intermediary only by exercise of the entitlement holder’s rights under Sections 8505 to 8508, inclusive.

**P04** (d) An entitlement holder’s property interest with respect to a particular financial asset under subdivision (a) may be enforced against a purchaser of the financial asset or interest therein only if all of the following conditions are met:

**P05** (1) Insolvency proceedings have been initiated by or against the securities intermediary.

**P06** (2) The securities intermediary does not have sufficient interests in the financial asset to satisfy the security entitlements of all of its entitlement holders to that financial asset.

**P07** (3) The securities intermediary violated its obligations under Section 8504 by transferring the financial asset or interest therein to the purchaser.

**P08** (4) The purchaser is not
protected under subdivision (e).

**P09** The trustee or other liquidator, acting on behalf of all entitlement holders having security entitlements with respect to a particular financial asset, may recover the financial asset, or interest therein, from the purchaser.

**P10** If the trustee or other liquidator elects not to pursue that right, an entitlement holder whose security entitlement remains unsatisfied has the right to recover its interest in the financial asset from the purchaser.

**P11** (e) An action based on the entitlement holder’s property interest with respect to a particular financial asset under subdivision (a), whether framed in conversion, replevin, constructive trust, equitable lien, or other theory, may not be asserted against any purchaser of a financial asset or interest therein who gives value, obtains control, and does not act in collusion with the securities intermediary in violating the securities intermediary’s obligations under Section 8504.
-/

/-!
## Choices made where the text is open

- Section 8511 exception to creditor protection is not in this section and is not modelled; a person must decide whether a separate fact is needed.
- Header has no fact for whether the purchaser acquired from the intermediary at all, or for the trustee-first ordering (P09/P10); these are left out.
- P01 "to the extent necessary": read as the lesser of interests held and total entitlements.
-/

/-!
## Points a checker marked as unclear or missing

- holderProRataUnits takes the pro rata share of ALL interests held, even when they exceed total entitlements, and rounds down. P02 says 'all interests', but the interest arises 'under subdivision (a)', which reaches only as far as needed. Either reading is fair.
- the Section 8511 exception in P01 and the P03 enforcement route against the intermediary are not modelled.
- the P09/P10 rules on who may recover (the trustee first; a holder only if the trustee elects not to pursue and the holder is unsatisfied) are not modelled.
-/

namespace CaliforniaLaw.COM.S8503

/-- Facts about one financial asset held by a securities intermediary (COM 8503). Quantities are in units of the financial asset. -/
structure Case where
  /-- P01: total units of the financial asset in which the intermediary holds interests. -/
  interestsHeldUnits : Nat := 0
  /-- P01: total units needed to satisfy all security entitlements of all entitlement holders for this asset. -/
  totalEntitlementsUnits : Nat := 0
  /-- P02: units of this entitlement holder's own security entitlement. -/
  holderEntitlementUnits : Nat := 0
  /-- P05: insolvency proceedings have been initiated by or against the intermediary. -/
  insolvencyInitiated : Bool := false
  /-- P06: the intermediary lacks sufficient interests in the asset to satisfy all holders' entitlements. -/
  intermediaryInsufficient : Bool := false
  /-- P07: the intermediary violated its Section 8504 obligations by transferring the asset or interest to the purchaser. -/
  transferViolated8504 : Bool := false
  /-- P11: the purchaser gave value. -/
  purchaserGaveValue : Bool := false
  /-- P11: the purchaser obtained control. -/
  purchaserObtainedControl : Bool := false
  /-- P11: the purchaser acted in collusion with the intermediary in violating its Section 8504 obligations. -/
  purchaserColluded : Bool := false
  deriving DecidableEq, Repr

/-- P04-P08, P11: 1 if the entitlement holder's property interest may be enforced against the purchaser (all of P05-P08 hold; the purchaser is protected only if it gave value, obtained control and did not collude); 0 otherwise. Does NOT say who sues (trustee first, else holder) or recovery amount. -/
/- (d) "only if all of the following conditions are met: (1) Insolvency proceedings have been initiated ...
   (2) The securities intermediary does not have sufficient interests ... (3) The securities intermediary violated
   its obligations under Section 8504 ... (4) The purchaser is not protected under subdivision (e)."
   (e) "may not be asserted against any purchaser ... who gives value, obtains control, and does not act in
   collusion with the securities intermediary". Protected = all three together. -/
def enforceableAgainstPurchaser (c : Case) : Nat :=
  let protectedPurchaser := c.purchaserGaveValue && c.purchaserObtainedControl && !c.purchaserColluded
  if c.insolvencyInitiated && c.intermediaryInsufficient && c.transferViolated8504 && !protectedPurchaser then 1 else 0

/-- P01: units of the intermediary's interests in the asset that are held for entitlement holders and not subject to its creditors' claims: the lesser of interestsHeldUnits and totalEntitlementsUnits. Does NOT cover the Section 8511 exception. -/
/- (a) "To the extent necessary for a securities intermediary to satisfy all security entitlements with respect to a
   particular financial asset, all interests in that financial asset held by the securities intermediary are held ...
   for the entitlement holders, are not property of the securities intermediary, and are not subject to claims of
   creditors". -/
def protectedFromCreditorsUnits (c : Case) : Nat :=
  if c.interestsHeldUnits ≤ c.totalEntitlementsUnits then c.interestsHeldUnits else c.totalEntitlementsUnits

/-- P02: the holder's pro rata share in units of the interests held by the intermediary: interestsHeldUnits * holderEntitlementUnits / totalEntitlementsUnits (integer division, rounded down), 0 if totalEntitlementsUnits is 0, regardless of acquisition times. Not capped beyond that. -/
/- (b) "a pro rata property interest in all interests in that financial asset held by the securities intermediary,
   without regard to the time the entitlement holder acquired the security entitlement or the time the securities
   intermediary acquired the interest". -/
def holderProRataUnits (c : Case) : Nat :=
  if c.totalEntitlementsUnits = 0 then 0
  else c.interestsHeldUnits * c.holderEntitlementUnits / c.totalEntitlementsUnits

#guard enforceableAgainstPurchaser { insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true } == 1
#guard enforceableAgainstPurchaser { intermediaryInsufficient := true, transferViolated8504 := true } == 0
#guard enforceableAgainstPurchaser { insolvencyInitiated := true, transferViolated8504 := true } == 0
#guard enforceableAgainstPurchaser { insolvencyInitiated := true, intermediaryInsufficient := true } == 0
#guard enforceableAgainstPurchaser { insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true, purchaserObtainedControl := true } == 0
#guard enforceableAgainstPurchaser { insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true, purchaserObtainedControl := true, purchaserColluded := true } == 1
#guard enforceableAgainstPurchaser { insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true } == 1
#guard protectedFromCreditorsUnits { interestsHeldUnits := 100, totalEntitlementsUnits := 100 } == 100
#guard protectedFromCreditorsUnits { interestsHeldUnits := 101, totalEntitlementsUnits := 100 } == 100
#guard protectedFromCreditorsUnits { interestsHeldUnits := 99, totalEntitlementsUnits := 100 } == 99
#guard holderProRataUnits { interestsHeldUnits := 50, totalEntitlementsUnits := 100, holderEntitlementUnits := 10 } == 5
#guard holderProRataUnits { interestsHeldUnits := 10, totalEntitlementsUnits := 3, holderEntitlementUnits := 1 } == 3
#guard holderProRataUnits { interestsHeldUnits := 10, totalEntitlementsUnits := 0, holderEntitlementUnits := 1 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, purchaser gave nothing (P04 P05 P06 P07 P08): all four conditions met; purchaser not protected
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true} == 1)

-- protected purchaser (P08 P11): value, control, no collusion
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true, purchaserObtainedControl := true, purchaserColluded := false} == 0)

-- colluding purchaser (P08 P11): collusion removes protection
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true, purchaserObtainedControl := true, purchaserColluded := true} == 1)

-- value but no control (P08 P11): control required for protection
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true, purchaserObtainedControl := false} == 1)

-- control but no value (P08 P11): value required for protection
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := false, purchaserObtainedControl := true} == 1)

-- no insolvency (P05): all conditions must be met
#guard (enforceableAgainstPurchaser {insolvencyInitiated := false, intermediaryInsufficient := true, transferViolated8504 := true} == 0)

-- intermediary sufficient (P06): all conditions must be met
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := false, transferViolated8504 := true} == 0)

-- no 8504 violation (P07): all conditions must be met
#guard (enforceableAgainstPurchaser {insolvencyInitiated := true, intermediaryInsufficient := true, transferViolated8504 := false} == 0)

-- protected purchaser and no insolvency (P05 P11): fails on two grounds
#guard (enforceableAgainstPurchaser {insolvencyInitiated := false, intermediaryInsufficient := true, transferViolated8504 := true, purchaserGaveValue := true, purchaserObtainedControl := true} == 0)

-- creditors: holdings exceed entitlements (P01): only to the extent necessary to satisfy entitlements
#guard (protectedFromCreditorsUnits {interestsHeldUnits := 100, totalEntitlementsUnits := 80} == 80)

-- creditors: holdings short (P01): all 50 needed
#guard (protectedFromCreditorsUnits {interestsHeldUnits := 50, totalEntitlementsUnits := 80} == 50)

-- creditors: equal (P01): exactly enough
#guard (protectedFromCreditorsUnits {interestsHeldUnits := 80, totalEntitlementsUnits := 80} == 80)

-- creditors: one over (P01): one extra unit is the intermediary's
#guard (protectedFromCreditorsUnits {interestsHeldUnits := 81, totalEntitlementsUnits := 80} == 80)

-- pro rata exact (P02): 90 x 30 / 100 = 27
#guard (holderProRataUnits {interestsHeldUnits := 90, totalEntitlementsUnits := 100, holderEntitlementUnits := 30} == 27)

-- pro rata rounded down (P02): 1000 / 80 = 12.5 -> 12
#guard (holderProRataUnits {interestsHeldUnits := 50, totalEntitlementsUnits := 80, holderEntitlementUnits := 20} == 12)

-- pro rata thirds (P02): 100/3 = 33.33 -> 33
#guard (holderProRataUnits {interestsHeldUnits := 100, totalEntitlementsUnits := 3, holderEntitlementUnits := 1} == 33)

-- pro rata zero total (P02): no entitlements
#guard (holderProRataUnits {interestsHeldUnits := 100, totalEntitlementsUnits := 0, holderEntitlementUnits := 0} == 0)

-- pro rata full holdings (P02): sole holder
#guard (holderProRataUnits {interestsHeldUnits := 100, totalEntitlementsUnits := 100, holderEntitlementUnits := 100} == 100)

end CaliforniaLaw.COM.S8503
