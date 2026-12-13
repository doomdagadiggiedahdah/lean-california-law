/-!
# Commercial Code § 2615

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Except so far as a seller may have assumed a greater obligation and subject to the preceding section on substituted performance:

**P02** (a) Delay in delivery or nondelivery in whole or in part by a seller who complies with paragraphs (b) and (c) is not a breach of his duty under a contract for sale if performance as agreed has been made impracticable by the occurrence of a contingency the nonoccurrence of which was a basic assumption on which the contract was made or by compliance in good faith with any applicable foreign or domestic governmental regulation or order whether or not it later proves to be invalid.

**P03** (b) Where the causes mentioned in paragraph (a) affect only a part of the seller’s capacity to perform, he must allocate production and deliveries among his customers but may at his option include regular customers not then under contract as well as his own requirements for further manufacture.

**P04** He may so allocate in any manner which is fair and reasonable.

**P05** (c) The seller must notify the buyer seasonably that there will be delay or nondelivery and, when allocation is required under paragraph (b), of the estimated quota thus made available for the buyer.
-/

/-!
## Choices made where the text is open

- "Seasonably", "fair and reasonable" and "impracticable" are left to a court; they are taken as input facts.
- If there is no delay or nondelivery, the function returns 0 (not excused, because nothing needs excusing). Confirm this is wanted.
- An available substitute performance (preceding section) is treated as removing the excuse; the preceding section's text is not in the files.
- Allocation (and the quota in the notice) is treated as required exactly when the causes affect only part of capacity.
- The file does not say whether the notice duty in (c) is a condition of the excuse for nondelivery that is total; it is applied to all cases.
- substituteAvailable true: "subject to the preceding section" may mean no excuse when a substitute must be tendered, but the section does not state the result directly.
- delayOrNondelivery false: no delay to excuse; unclear whether the answer should be 1 or 0.
-/

/-!
## Points a checker marked as unclear or missing

- 'Except so far as a seller may have assumed a greater obligation' could be a partial exception, limited to the extent of the greater obligation. The model treats it as all-or-nothing. The single field allows that reading.
- 'subject to the preceding section' is modelled as no excuse whenever a substitute is available. That is a fair reading of how 2614 interacts with this section.
-/

namespace CaliforniaLaw.COM.S2615

/-- Facts about a seller's delay or nondelivery under a sale contract (COM 2615). -/
structure Case where
  /-- The seller assumed a greater obligation than this section gives (P01). -/
  assumedGreaterObligation : Bool := false
  /-- A commercially reasonable substitute performance under the preceding section (2614) was available and applies (P01). -/
  substituteAvailable : Bool := false
  /-- There is delay or nondelivery in whole or in part (P02). -/
  delayOrNondelivery : Bool := false
  /-- Performance as agreed was made impracticable by a contingency whose nonoccurrence was a basic assumption of the contract (P02). -/
  contingencyOccurred : Bool := false
  /-- Performance was made impracticable by good-faith compliance with a governmental regulation or order, even if later invalid (P02). -/
  governmentCompliance : Bool := false
  /-- The causes affect only part of the seller's capacity to perform (P03). -/
  affectsOnlyPartOfCapacity : Bool := false
  /-- The seller allocated production and deliveries among customers in a fair and reasonable manner (P03, P04). -/
  allocatedFairly : Bool := false
  /-- The seller notified the buyer seasonably of the delay or nondelivery (P05). -/
  notifiedSeasonably : Bool := false
  /-- The seller's notice included the estimated quota available to the buyer (P05); matters only if allocation was required. -/
  noticeIncludedQuota : Bool := false
  deriving DecidableEq, Repr

/-- Whether the delay or nondelivery is excused, i.e. NOT a breach of the seller's duty: 1 excused, 0 not excused. Does NOT cover remedies or other defenses. -/
/- "Except so far as a seller may have assumed a greater obligation and subject to the
   preceding section on substituted performance: (a) Delay in delivery or nondelivery in whole
   or in part by a seller who complies with paragraphs (b) and (c) is not a breach ... if
   performance as agreed has been made impracticable by the occurrence of a contingency ...
   or by compliance in good faith with any applicable ... governmental regulation or order
   (b) Where the causes mentioned in paragraph (a) affect only a part of the seller's capacity
   to perform, he must allocate ... He may so allocate in any manner which is fair and reasonable.
   (c) The seller must notify the buyer seasonably that there will be delay or nondelivery and,
   when allocation is required under paragraph (b), of the estimated quota ..."
   Readings (plainest): a greater assumed obligation or an available substitute means 0;
   no delay at all means 0 (nothing to excuse); allocation is "required" exactly when the causes
   affect only part of capacity. -/
def excusedFromBreach (c : Case) : Nat :=
  let cause := c.contingencyOccurred || c.governmentCompliance
  let allocOk := !c.affectsOnlyPartOfCapacity || c.allocatedFairly
  let noticeOk := c.notifiedSeasonably && (!c.affectsOnlyPartOfCapacity || c.noticeIncludedQuota)
  if !c.assumedGreaterObligation && !c.substituteAvailable && c.delayOrNondelivery
      && cause && allocOk && noticeOk then 1 else 0

#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true } = 1
#guard excusedFromBreach { delayOrNondelivery := true, governmentCompliance := true, notifiedSeasonably := true } = 1
#guard excusedFromBreach { delayOrNondelivery := true, notifiedSeasonably := true } = 0
#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true } = 0
#guard excusedFromBreach { contingencyOccurred := true, notifiedSeasonably := true } = 0
#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true, assumedGreaterObligation := true } = 0
#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true, substituteAvailable := true } = 0
#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true, noticeIncludedQuota := true } = 1
#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true } = 0
#guard excusedFromBreach { delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true, affectsOnlyPartOfCapacity := true, noticeIncludedQuota := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- contingency, notified (P02 P05): impracticability by contingency and seasonable notice
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true} == 1)

-- government compliance, notified (P02 P05): good-faith compliance with regulation
#guard (excusedFromBreach {delayOrNondelivery := true, governmentCompliance := true, notifiedSeasonably := true} == 1)

-- both causes (P02 P05): either cause suffices
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, governmentCompliance := true, notifiedSeasonably := true} == 1)

-- no excusing cause (P02): no impracticability
#guard (excusedFromBreach {delayOrNondelivery := true, notifiedSeasonably := true} == 0)

-- no notice (P02 P05): seller must comply with (c)
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := false} == 0)

-- assumed greater obligation (P01): except so far as seller assumed greater obligation
#guard (excusedFromBreach {assumedGreaterObligation := true, delayOrNondelivery := true, contingencyOccurred := true, notifiedSeasonably := true} == 0)

-- partial capacity, all duties met (P03 P04 P05): allocated fairly and quota notified
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true, notifiedSeasonably := true, noticeIncludedQuota := true} == 1)

-- partial capacity, no allocation (P03): must allocate under (b)
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, affectsOnlyPartOfCapacity := true, allocatedFairly := false, notifiedSeasonably := true, noticeIncludedQuota := true} == 0)

-- partial capacity, no quota in notice (P05): when allocation required, notice must include quota
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true, notifiedSeasonably := true, noticeIncludedQuota := false} == 0)

-- partial capacity, not notified (P05): seasonable notice required
#guard (excusedFromBreach {delayOrNondelivery := true, governmentCompliance := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true, notifiedSeasonably := false, noticeIncludedQuota := true} == 0)

-- whole capacity, no allocation or quota needed (P03 P05): allocation and quota only required when partial
#guard (excusedFromBreach {delayOrNondelivery := true, contingencyOccurred := true, affectsOnlyPartOfCapacity := false, allocatedFairly := false, notifiedSeasonably := true, noticeIncludedQuota := false} == 1)

-- partial capacity, gov compliance, all met (P02 P03 P05): all conditions met
#guard (excusedFromBreach {delayOrNondelivery := true, governmentCompliance := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true, notifiedSeasonably := true, noticeIncludedQuota := true} == 1)

-- greater obligation with partial capacity all met (P01): greater obligation overrides
#guard (excusedFromBreach {assumedGreaterObligation := true, delayOrNondelivery := true, governmentCompliance := true, affectsOnlyPartOfCapacity := true, allocatedFairly := true, notifiedSeasonably := true, noticeIncludedQuota := true} == 0)

end CaliforniaLaw.COM.S2615
