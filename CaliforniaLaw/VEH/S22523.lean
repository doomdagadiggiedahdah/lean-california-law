/-!
# Vehicle Code § 22523

Status: **passed**

## The law

Stats. 1996, Ch. 676, Sec. 2 (SB 1111, 1995-96 session). In force from 1997-01-01.

**P01** (a) No person shall abandon a vehicle upon any highway.

**P02** (b) No person shall abandon a vehicle upon public or private property without the express or implied consent of the owner or person in lawful possession or control of the property.

**P03** (c) Any person convicted of a violation of this section shall be punished by a fine of not less than one hundred dollars ($100) and shall provide proof that the costs of removal and
disposition of the vehicle have been paid.

**P04** No part of any fine imposed shall be suspended.

**P05** The fine may be paid in installments if the court determines that the defendant is unable to pay the entire amount in one payment.

**P06** (d) Proof that the costs of removal and disposition of the vehicle have been paid shall not be required if proof is provided to the court that the vehicle was stolen prior to abandonment.

**P07** That proof may consist of a police report or other evidence acceptable to the court.

**P08** (e) The costs required to be paid for the removal and disposition of any vehicle determined to be abandoned pursuant to Section 22669 shall not exceed those for towing and seven days of storage.

**P09** This subdivision does not apply if the registered owner or legal owner has completed and returned to the lienholder a “Declaration of Opposition” form within the time specified in Section 22851.8.

**P10** (f) (1) If a vehicle is abandoned in violation of subdivision (b) and is not redeemed after impound, the last registered owner is guilty of an infraction.

**P11** In addition to any other penalty, the registered owner shall be liable for any deficiency remaining after disposal of the vehicle under Section 3071 or 3072 of the Civil Code or Section 22851.10 of this code.

**P12** (2) The filing of a report of sale or transfer of the vehicle pursuant to Section 5602, the filing of a vehicle theft report with a law enforcement agency, or the filing of a form or notice with the department pursuant to subdivision (b) of Section 4456 or Section 5900 or 5901 relieves the registered owner of liability under this subdivision.
-/

/-!
## Choices made where the text is open

- P08 cap: I read "shall not exceed those for towing and seven days of storage" as a ceiling of towing plus seven days of storage that also limits "other" costs. The result is the lesser of actual costs and that ceiling. Should "other" costs be outside the cap?
- P09: "This subdivision does not apply" is read as lifting the cap when the Declaration of Opposition was timely, so full actual costs apply.
- P07: "other evidence acceptable to the court" is a court judgment; it is modelled as the single yes/no field provenStolenBeforeAbandonment.
- The header has no field for the (a) and (b) conduct elements (abandoning on a highway, or on property without consent), so P01 and P02 are not modelled. Only "convicted" is used. Consider adding such a field.
- Subdivision (f)(1) refers to abandonment "in violation of subdivision (b)" only, not (a). I followed that.
- P08 applies to a vehicle "determined to be abandoned pursuant to Section 22669", whether or not the person was convicted. I did not require conviction there.
- A Section 22669 vehicle with no timely Declaration of Opposition that has "other" removal/disposition costs beyond towing and storage: "shall not exceed those for towing and seven days of storage" can mean a dollar cap equal to towing plus seven days' storage (other costs allowed within it), or that only towing and up to seven days' storage may be charged at all (other costs excluded).
-/

/-!
## Points a checker marked as unclear or missing

- P08 caps the costs at 'those for towing and seven days of storage'. The code uses min(actual total, towing + 7 x daily storage), so other costs fall within the cap. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22523

/-- The facts about an abandoned vehicle case. -/
structure Case where
  /-- The person was convicted of violating this section (P03). -/
  convicted : Bool := false
  /-- The vehicle was proven (police report or other evidence acceptable to the court) to have been stolen before abandonment (P06, P07). -/
  provenStolenBeforeAbandonment : Bool := false
  /-- The vehicle was determined to be abandoned under Section 22669 (P08). -/
  abandonedUnder22669 : Bool := false
  /-- The registered or legal owner completed and returned a "Declaration of Opposition" to the lienholder within the time in Section 22851.8 (P09). -/
  declarationOfOppositionTimely : Bool := false
  /-- Towing cost in cents (P08). -/
  towingCents : Nat := 0
  /-- Storage cost per day in cents (P08). -/
  storageCentsPerDay : Nat := 0
  /-- Number of days the vehicle was stored (P08). -/
  daysStored : Nat := 0
  /-- Other removal and disposition costs in cents beyond towing and storage (P03, P08). -/
  otherRemovalCostsCents : Nat := 0
  /-- The vehicle was abandoned in violation of subdivision (b) (private or public property without consent) (P10). -/
  abandonedInViolationOfB : Bool := false
  /-- The vehicle was not redeemed after impound (P10). -/
  notRedeemedAfterImpound : Bool := false
  /-- The registered owner filed a report of sale or transfer (Sec. 5602), a theft report, or a form or notice under Sec. 4456(b), 5900 or 5901 (P12). -/
  ownerFiledReliefFiling : Bool := false
  deriving DecidableEq, Repr

/-- Minimum fine in cents for a convicted person (at least $100 = 10000 cents); 0 if not convicted. Does NOT cover installments, maximum fines or other penalties. -/
-- "Any person convicted of a violation of this section shall be punished by a fine of not less
-- than one hundred dollars ($100) ..."
def minFineCents (c : Case) : Nat :=
  if c.convicted then 10000 else 0

/-- True if the convicted person must prove that removal and disposition costs were paid. False if not convicted or if the vehicle was proven stolen before abandonment. -/
-- "... and shall provide proof that the costs of removal and disposition of the vehicle have been
-- paid." (d) "Proof ... shall not be required if proof is provided to the court that the vehicle
-- was stolen prior to abandonment."
def removalProofRequired (c : Case) : Bool :=
  c.convicted && !c.provenStolenBeforeAbandonment

/-- Maximum removal and disposition costs in cents that may be required for a vehicle abandoned under Section 22669. Capped at towing plus seven days of storage unless a timely Declaration of Opposition applies, in which case the cap does not apply and the full actual costs (towing, all storage days, other) are the answer. If not abandoned under 22669, also the full actual costs. -/
-- "The costs required to be paid for the removal and disposition of any vehicle determined to be
-- abandoned pursuant to Section 22669 shall not exceed those for towing and seven days of storage.
-- This subdivision does not apply if the registered owner or legal owner has completed and
-- returned to the lienholder a 'Declaration of Opposition' form within the time specified ..."
-- Reading: the cap is towing plus up to seven days of storage, and "other" costs are within the
-- cap (so also limited). The answer is the lesser of actual costs and the cap.
def maxRemovalCostsCents (c : Case) : Nat :=
  let full := c.towingCents + c.storageCentsPerDay * c.daysStored + c.otherRemovalCostsCents
  let cap := c.towingCents + c.storageCentsPerDay * 7
  if c.abandonedUnder22669 && !c.declarationOfOppositionTimely then min full cap else full

/-- True if the last registered owner is guilty of an infraction under subdivision (f)(1): abandoned in violation of (b), not redeemed after impound, and not relieved by a filing under (f)(2). Does NOT cover liability for any deficiency. -/
-- "If a vehicle is abandoned in violation of subdivision (b) and is not redeemed after impound,
-- the last registered owner is guilty of an infraction." (f)(2): the listed filings "relieve[] the
-- registered owner of liability under this subdivision."
def ownerGuiltyOfInfraction (c : Case) : Bool :=
  c.abandonedInViolationOfB && c.notRedeemedAfterImpound && !c.ownerFiledReliefFiling

#guard minFineCents { convicted := true } == 10000
#guard minFineCents {} == 0
#guard removalProofRequired { convicted := true } == true
#guard removalProofRequired { convicted := true, provenStolenBeforeAbandonment := true } == false
#guard removalProofRequired { convicted := false } == false
#guard maxRemovalCostsCents { abandonedUnder22669 := true, towingCents := 5000, storageCentsPerDay := 1000, daysStored := 10, otherRemovalCostsCents := 2000 } == 12000
#guard maxRemovalCostsCents { abandonedUnder22669 := true, towingCents := 5000, storageCentsPerDay := 1000, daysStored := 7 } == 12000
#guard maxRemovalCostsCents { abandonedUnder22669 := true, towingCents := 5000, storageCentsPerDay := 1000, daysStored := 8 } == 12000
#guard maxRemovalCostsCents { abandonedUnder22669 := true, towingCents := 5000, storageCentsPerDay := 1000, daysStored := 3 } == 8000
#guard maxRemovalCostsCents { abandonedUnder22669 := true, declarationOfOppositionTimely := true, towingCents := 5000, storageCentsPerDay := 1000, daysStored := 10, otherRemovalCostsCents := 2000 } == 17000
#guard maxRemovalCostsCents { towingCents := 5000, storageCentsPerDay := 1000, daysStored := 10, otherRemovalCostsCents := 2000 } == 17000
#guard ownerGuiltyOfInfraction { abandonedInViolationOfB := true, notRedeemedAfterImpound := true } == true
#guard ownerGuiltyOfInfraction { abandonedInViolationOfB := true, notRedeemedAfterImpound := true, ownerFiledReliefFiling := true } == false
#guard ownerGuiltyOfInfraction { abandonedInViolationOfB := true } == false
#guard ownerGuiltyOfInfraction { notRedeemedAfterImpound := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- convicted fine (P03): not less than $100
#guard (minFineCents {convicted := true} == 10000)

-- not convicted fine (P03): header: 0 if not convicted
#guard (minFineCents {convicted := false} == 0)

-- convicted, vehicle stolen, fine still applies (P03 P06): theft only excuses the removal-cost proof, not the fine
#guard (minFineCents {convicted := true, provenStolenBeforeAbandonment := true} == 10000)

-- convicted must prove costs paid (P03): shall provide proof costs have been paid
#guard (removalProofRequired {convicted := true} == true)

-- convicted, proven stolen (P06 P07): proof not required if vehicle stolen prior to abandonment
#guard (removalProofRequired {convicted := true, provenStolenBeforeAbandonment := true} == false)

-- not convicted (P03): duty applies to convicted persons
#guard (removalProofRequired {convicted := false} == false)

-- not convicted, stolen (P03 P06): neither
#guard (removalProofRequired {convicted := false, provenStolenBeforeAbandonment := true} == false)

-- 22669, exactly 7 days storage (P08): 15000 + 7*2000 = 29000, at cap
#guard (maxRemovalCostsCents {abandonedUnder22669 := true, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 7} == 29000)

-- 22669, 8 days storage (P08): capped at towing + 7 days = 29000 (actual 31000)
#guard (maxRemovalCostsCents {abandonedUnder22669 := true, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 8} == 29000)

-- 22669, 6 days storage (P08): 15000 + 6*2000 = 27000, under cap
#guard (maxRemovalCostsCents {abandonedUnder22669 := true, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 6} == 27000)

-- 22669, 30 days storage (P08): capped at 29000
#guard (maxRemovalCostsCents {abandonedUnder22669 := true, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 30} == 29000)

-- 22669, timely Declaration of Opposition, 30 days (P08 P09): cap does not apply: 15000 + 30*2000 = 75000
#guard (maxRemovalCostsCents {abandonedUnder22669 := true, declarationOfOppositionTimely := true, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 30} == 75000)

-- 22669, declaration, other costs (P08 P09): 15000 + 20000 + 5000 = 40000
#guard (maxRemovalCostsCents {abandonedUnder22669 := true, declarationOfOppositionTimely := true, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 10, otherRemovalCostsCents := 5000} == 40000)

-- not 22669, 30 days, other costs (P08): cap only for 22669 vehicles: 15000 + 60000 + 5000
#guard (maxRemovalCostsCents {abandonedUnder22669 := false, towingCents := 15000, storageCentsPerDay := 2000, daysStored := 30, otherRemovalCostsCents := 5000} == 80000)

-- owner infraction (P10): abandoned in violation of (b) and not redeemed
#guard (ownerGuiltyOfInfraction {abandonedInViolationOfB := true, notRedeemedAfterImpound := true} == true)

-- owner filed relief filing (P10 P12): filing relieves the registered owner
#guard (ownerGuiltyOfInfraction {abandonedInViolationOfB := true, notRedeemedAfterImpound := true, ownerFiledReliefFiling := true} == false)

-- vehicle redeemed (P10): must not be redeemed
#guard (ownerGuiltyOfInfraction {abandonedInViolationOfB := true, notRedeemedAfterImpound := false} == false)

-- not in violation of (b) (P10): infraction only for abandonment under (b)
#guard (ownerGuiltyOfInfraction {abandonedInViolationOfB := false, notRedeemedAfterImpound := true} == false)

end CaliforniaLaw.VEH.S22523
