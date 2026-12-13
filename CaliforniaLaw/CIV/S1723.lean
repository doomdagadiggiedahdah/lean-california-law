/-!
# Civil Code § 1723

Status: **passed**

## The law

Stats. 1990, Ch. 422, Sec. 2 (AB 3047, 1989-90 session). In force from 1991-01-01.

**P01** (a) Every retail seller which sells goods to the public in this state that has a policy as to any of those goods of not giving full cash or credit refunds, or of not allowing equal exchanges, or any combination thereof, for at least seven days following purchase of the goods if they are returned and proof of their purchase is presented, shall conspicuously display that policy either on signs posted at each cash register and sales counter, at each public entrance, on tags attached to each item sold under that policy, or on the retail seller’s order forms, if any.

**P02** This display shall state the store’s policy, including, but not limited to,
whether cash refund, store credit, or exchanges will be given for the full amount of the purchase price; the applicable time period; the types of merchandise which are covered by the policy; and any other conditions which govern the refund, credit, or exchange of merchandise.

**P03** (b) This section does not apply to food, plants, flowers, perishable goods, goods marked “as is,” “no returns accepted,” “all sales final,” or with similar language, goods used or damaged after purchase, customized goods received as ordered, goods not returned with their original package, and goods which cannot be resold due to health considerations.

**P04** (c) (1) Any retail store which violates this section shall be liable to the buyer for the amount of the purchase if the buyer returns, or attempts to return, the purchased goods on or before the 30th day after their purchase.

**P05** (2) Violations of this section shall be subject to the remedies provided in the Consumers Legal Remedies Act (Title 1.5 (commencing with Section 1750) of Part 4).

**P06** (3) The duties, rights, and remedies provided in this section are in addition to any other duties, rights, and remedies provided by state law.
-/

/-!
## Choices made where the text is open

- P01 "either ... or": I read it as any ONE display method (registers/counters, entrances, item tags, or order forms) being enough. If the law means every method that exists must be used, the rule needs changing.
- P01 "order forms, if any": I count order forms only when the seller has some (hasOrderForms) and the policy is on them. A seller that has order forms but only displays elsewhere is still fine under my reading.
- P01/P02: I treat a display that is not conspicuous, or that does not state the full policy, as a violation. P02 does not say outright that this is a violation of the section, but it says the display "shall" state these things.
- P04 "on or before the 30th day after their purchase": I count day 30 after purchase as in time, day 31 as late (header: 0 = day of purchase).
- P04 says "retail store" while P01 says "retail seller"; I treat them as the same.
- P03: I apply the exclusions to the duty itself, so an excluded good means no violation and no liability. Some exclusions (used or damaged after purchase, not returned in original package) depend on facts after the sale; the header supplies them as facts about the good.
- P04: the amount of the purchase might include tax or exclude it; I use the header's purchasePriceCents only.
- Signs only at registers/counters (not entrances), or only at entrances: P01's list "on signs posted at each cash register and sales counter, at each public entrance, on tags..., or on order forms" can be read as two separate sign options or as one option requiring signs in both places.
- `onOrderForms` true while `hasOrderForms` false: an inconsistent fact pattern; "if any" does not say how it should be treated.
- Whether `notReturnedWithOriginalPackage` (a fact about the return) can remove the display duty before any return happens; the header treats it as a P03 exclusion, but the timing is not addressed by the words.
- A buyer who returns without proof of purchase: P04 does not mention proof, while P01's policy definition does; whether liability still follows is not stated.
- Policy displayed in a place not listed (e.g. receipt or website only): not modeled and not addressed beyond the listed methods.
-/

/-!
## Points a checker marked as unclear or missing

- hasRestrictivePolicy is one Bool. The facts cannot separately express the policy's length in days, which remedies it offers (cash, credit, exchange), or the proof-of-purchase condition. So the 7-day limit (6 days triggers the duty, 7 does not) cannot be tested inside the model, and a wrong input fact silently changes the answer.
- P05 (Consumers Legal Remedies Act remedies) and P06 (cumulative with other state law) are not modeled. refundLiabilityCents covers only P04 liability, which the code says itself.
- P02's required contents (full-amount remedy type, time period, merchandise types, other conditions) are folded into the single Bool statesFullPolicy. The model cannot express a display that lists some required items but not others.
-/

namespace CaliforniaLaw.CIV.S1723

/-- How the seller's return policy was displayed (P01). Each field is about the
policy that applies to the good in this case. -/
structure Display where
  /-- P01: the policy is posted on signs at each cash register and sales counter. -/
  signsAtRegistersAndCounters : Bool := false
  /-- P01: the policy is posted on signs at each public entrance. -/
  signsAtEntrances : Bool := false
  /-- P01: the policy is on a tag attached to each item sold under that policy
  (including the good in this case). -/
  tagsOnItems : Bool := false
  /-- P01: the retail seller has order forms at all ("on the order forms, if any"). -/
  hasOrderForms : Bool := false
  /-- P01: the policy is displayed on the seller's order forms. -/
  onOrderForms : Bool := false
  /-- P01: whatever display exists is conspicuous. Yes/no question left to the
  fact-finder. -/
  conspicuous : Bool := false
  /-- P02: the display states the whole policy: whether cash refund, store credit or
  exchange is given for the full purchase price; the time period; the types of
  merchandise covered; and any other conditions. -/
  statesFullPolicy : Bool := false
  deriving DecidableEq, Repr

/-- Facts about the good that may take it out of the section (P03). Each is a separate
yes/no fact about the good in this case. -/
structure GoodFacts where
  /-- P03: the good is food. -/
  isFood : Bool := false
  /-- P03: the good is a plant. -/
  isPlant : Bool := false
  /-- P03: the good is flowers. -/
  isFlowers : Bool := false
  /-- P03: the good is perishable goods (other than food, plants, flowers, which have their own fields). -/
  isPerishable : Bool := false
  /-- P03: the good is marked "as is", "no returns accepted", "all sales final", or similar language. -/
  markedNoReturnLanguage : Bool := false
  /-- P03: the good was used or damaged after purchase. -/
  usedOrDamagedAfterPurchase : Bool := false
  /-- P03: the good is customized and was received as ordered. -/
  customizedReceivedAsOrdered : Bool := false
  /-- P03: the good was NOT returned with its original package. -/
  notReturnedWithOriginalPackage : Bool := false
  /-- P03: the good cannot be resold due to health considerations. -/
  cannotResellForHealth : Bool := false
  deriving DecidableEq, Repr

/-- One purchase of one good from a seller, and what happened afterward. -/
structure Case where
  /-- P01: the seller is a retail seller that sells goods to the public in California. -/
  isRetailSellerInState : Bool := false
  /-- P01: the seller has a policy, for this good, of not giving full cash or credit
  refunds, or not allowing equal exchanges, or any combination, for at least seven days
  after purchase when the good is returned with proof of purchase. (True means the
  policy is more restrictive than the seven-day minimum.) -/
  hasRestrictivePolicy : Bool := false
  /-- How the policy was displayed. -/
  display : Display := {}
  /-- Facts about the good (P03 exclusions). -/
  good : GoodFacts := {}
  /-- P04: the amount of the purchase (price paid for the good), in cents. -/
  purchasePriceCents : Nat := 0
  /-- P04: the buyer returned or attempted to return the good; `some d` is the number of
  days after the purchase day on which this happened (0 = the day of purchase),
  `none` if the buyer never returned or tried to return it. If several attempts, the
  earliest. -/
  returnDaysAfterPurchase : Option Nat := none
  deriving DecidableEq, Repr

/-- P03: "This section does not apply to food, plants, flowers, perishable goods, goods
marked 'as is,' 'no returns accepted,' 'all sales final,' or with similar language, goods
used or damaged after purchase, customized goods received as ordered, goods not returned
with their original package, and goods which cannot be resold due to health
considerations." Any one of these takes the good out of the section. -/
def excluded (g : GoodFacts) : Bool :=
  g.isFood || g.isPlant || g.isFlowers || g.isPerishable || g.markedNoReturnLanguage ||
  g.usedOrDamagedAfterPurchase || g.customizedReceivedAsOrdered ||
  g.notReturnedWithOriginalPackage || g.cannotResellForHealth

/-- P01: "either on signs posted at each cash register and sales counter, at each public
entrance, on tags attached to each item sold under that policy, or on the retail seller's
order forms, if any." Plainest reading: any ONE of the places is enough; order forms
count only if the seller has order forms. (See the open points above.) -/
def displayMethodOk (d : Display) : Bool :=
  d.signsAtRegistersAndCounters || d.signsAtEntrances || d.tagsOnItems ||
  (d.hasOrderForms && d.onOrderForms)

/-- P01 "shall conspicuously display that policy" and P02 "This display shall state the
store's policy, including ... the applicable time period; the types of merchandise ...;
and any other conditions". Complied = a permitted place, conspicuous, and full policy. -/
def displayCompliant (d : Display) : Bool :=
  displayMethodOk d && d.conspicuous && d.statesFullPolicy

/-- Whether the seller was under the duty (P01, P03) to display its policy for this good:
the seller is a retail seller in the state with a restrictive policy for the good, and
no P03 exclusion applies. true = duty applies. It does NOT say whether the seller
complied, and does not cover remedies. -/
-- P01: "Every retail seller which sells goods to the public in this state that has a
-- policy as to any of those goods of not giving full cash or credit refunds, or of not
-- allowing equal exchanges, ... for at least seven days following purchase"
-- P03: "This section does not apply to food, plants, ..."
def displayDutyApplies (c : Case) : Bool :=
  c.isRetailSellerInState && c.hasRestrictivePolicy && !excluded c.good

/-- The amount in cents the seller is liable to the buyer for under P04 (the amount of
the purchase) because of a violation of this section: 0 if there is no violation or the
return or attempt came after the 30th day. It does NOT cover Consumers Legal Remedies
Act remedies (P05) or other remedies under state law (P06). -/
-- P04: "Any retail store which violates this section shall be liable to the buyer for the
-- amount of the purchase if the buyer returns, or attempts to return, the purchased goods
-- on or before the 30th day after their purchase."
-- Day 30 after purchase counts (d ≤ 30); day 31 does not.
def refundLiabilityCents (c : Case) : Nat :=
  match c.returnDaysAfterPurchase with
  | none => 0
  | some d =>
    if displayDutyApplies c && !displayCompliant c.display && d ≤ 30
    then c.purchasePriceCents else 0

private def okDisplay : Display :=
  { signsAtEntrances := true, conspicuous := true, statesFullPolicy := true }

private def base : Case :=
  { isRetailSellerInState := true, hasRestrictivePolicy := true,
    purchasePriceCents := 5000, returnDaysAfterPurchase := some 10 }

-- violation (no display), day 10: liable
#guard refundLiabilityCents base == 5000
-- day 30 exactly: liable
#guard refundLiabilityCents { base with returnDaysAfterPurchase := some 30 } == 5000
-- day 31: not liable
#guard refundLiabilityCents { base with returnDaysAfterPurchase := some 31 } == 0
-- day 0: liable
#guard refundLiabilityCents { base with returnDaysAfterPurchase := some 0 } == 5000
-- never returned
#guard refundLiabilityCents { base with returnDaysAfterPurchase := none } == 0
-- compliant display: no liability
#guard refundLiabilityCents { base with display := okDisplay } == 0
-- display not conspicuous: violation
#guard refundLiabilityCents { base with display := { okDisplay with conspicuous := false } } == 5000
-- display incomplete: violation
#guard refundLiabilityCents { base with display := { okDisplay with statesFullPolicy := false } } == 5000
-- order forms flagged but seller has none: does not count
#guard !displayMethodOk { onOrderForms := true }
-- order forms exist and carry policy
#guard displayMethodOk { hasOrderForms := true, onOrderForms := true }
-- excluded good (food): no duty, no liability
#guard refundLiabilityCents { base with good := { isFood := true } } == 0
#guard displayDutyApplies { base with good := { cannotResellForHealth := true } } == false
-- non-restrictive policy: no duty
#guard displayDutyApplies { base with hasRestrictivePolicy := false } == false
#guard displayDutyApplies base == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- duty: retail seller with restrictive policy, no exclusion (P01 P03): P01 duty applies to every retail seller in the state with a policy below the seven-day minimum; no P03 exclusion
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true} == true)

-- duty: not a retail seller in the state (P01): P01 applies only to retail sellers selling goods to the public in this state
#guard (displayDutyApplies {isRetailSellerInState := false, hasRestrictivePolicy := true} == false)

-- duty: policy not restrictive (P01): P01 only reaches policies of not giving refunds/exchanges for at least seven days
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := false} == false)

-- duty: food excluded (P01 P03): P03: section does not apply to food
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {isFood := true}} == false)

-- duty: flowers excluded (P01 P03): P03: section does not apply to flowers
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {isFlowers := true}} == false)

-- duty: perishable goods excluded (P01 P03): P03: section does not apply to perishable goods
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {isPerishable := true}} == false)

-- duty: marked all sales final excluded (P01 P03): P03: goods marked as is / no returns / all sales final or similar
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {markedNoReturnLanguage := true}} == false)

-- duty: used or damaged after purchase excluded (P01 P03): P03: goods used or damaged after purchase
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {usedOrDamagedAfterPurchase := true}} == false)

-- duty: customized received as ordered excluded (P01 P03): P03: customized goods received as ordered
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {customizedReceivedAsOrdered := true}} == false)

-- duty: not returned with original package excluded (P01 P03): P03: goods not returned with their original package
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {notReturnedWithOriginalPackage := true}} == false)

-- duty: cannot be resold for health reasons excluded (P01 P03): P03: goods which cannot be resold due to health considerations
#guard (displayDutyApplies {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {cannotResellForHealth := true}} == false)

-- liability: no display, return on day 10 (P01 P04): duty applies, nothing displayed = violation; return within 30 days -> amount of purchase
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 5000)

-- liability: return on day 0 (day of purchase) (P01 P04): day of purchase is on or before the 30th day
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, purchasePriceCents := 5000, returnDaysAfterPurchase := some 0} == 5000)

-- liability: return on day 29 (P01 P04): one under the 30-day limit
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, purchasePriceCents := 5000, returnDaysAfterPurchase := some 29} == 5000)

-- liability: return exactly on day 30 (P01 P04): P04: on or before the 30th day after purchase
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, purchasePriceCents := 5000, returnDaysAfterPurchase := some 30} == 5000)

-- liability: return on day 31 (P01 P04): after the 30th day, no P04 liability
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, purchasePriceCents := 5000, returnDaysAfterPurchase := some 31} == 0)

-- liability: never returned (P04): P04 requires the buyer to return or attempt to return
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, purchasePriceCents := 5000, returnDaysAfterPurchase := (none : Option Nat)} == 0)

-- liability: compliant conspicuous full-policy tags (P01 P02 P04): tags on each item is one of the listed methods; conspicuous and full policy -> no violation
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, display := {tagsOnItems := true, conspicuous := true, statesFullPolicy := true}, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 0)

-- liability: tags but not conspicuous (P01 P04): P01 requires conspicuous display
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, display := {tagsOnItems := true, conspicuous := false, statesFullPolicy := true}, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 5000)

-- liability: conspicuous tags without full policy (P02 P04): P02: display shall state the full policy; failing that violates the section
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, display := {tagsOnItems := true, conspicuous := true, statesFullPolicy := false}, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 5000)

-- liability: signs at registers/counters and entrances, compliant (P01 P02 P04): signs at every listed sign location satisfy P01 under either reading
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, display := {signsAtRegistersAndCounters := true, signsAtEntrances := true, conspicuous := true, statesFullPolicy := true}, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 0)

-- liability: on existing order forms, compliant (P01 P02 P04): P01: 'or on the retail seller's order forms' is an alternative method
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, display := {hasOrderForms := true, onOrderForms := true, conspicuous := true, statesFullPolicy := true}, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 0)

-- liability: policy not restrictive, no display (P01 P04): no duty, so no violation
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := false, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 0)

-- liability: plant, no display, timely return (P03 P04): P03: section does not apply to plants, so no violation
#guard (refundLiabilityCents {isRetailSellerInState := true, hasRestrictivePolicy := true, good := {isPlant := true}, purchasePriceCents := 5000, returnDaysAfterPurchase := some 10} == 0)

end CaliforniaLaw.CIV.S1723
