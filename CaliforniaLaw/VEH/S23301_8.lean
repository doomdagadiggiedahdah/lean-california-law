/-!
# Vehicle Code § 23301.8

Status: **passed**

## The law

Stats. 2009, Ch. 459, Sec. 1 (AB 628, 2009-10 session). In force from 2010-01-01.

**P01** Where an issuing agency permits pay-by-plate toll payment as described in subdivision (e) of Section 23302, it shall communicate, as practicable, the pay-by-plate toll amount in the same manner as it communicates other toll payment methods.

**P02** The issuing agency shall provide publicly available information on how pay-by-plate toll payment works, including the toll amount, process for payment, and period of time a vehicle has to resolve the payment before an issuing agency may process the trip as a violation under Section 40255.

**P03** Communication of this information may include the Department of Transportation’s approved signage, posting of information on the issuing agency’s Internet Web site, media advertising, public meeting or disclosure as required by the issuing agency’s policies, or other methods of communication.

**P04** Except where the issuing agency has an agreement with a vehicle owner that specifies in advance any administrative fees that will be imposed on the owner for pay-by-plate toll payment, administrative costs shall be incorporated into the pay-by-plate toll amount, and no additional administrative costs shall be added above the posted pay-by-plate toll amount.
-/

/-!
## Choices made where the text is open

- If the agency does not permit pay-by-plate payment, does the P04 cap still matter? maxChargeCents ignores agencyPermitsPayByPlate.
- When an advance agreement exists, I allow the posted toll plus adminFeeCents. The header has no fact for whether the agreement actually names that specific fee, so I assumed adminFeeCents is the amount the agreement specifies. A person should check this.
- P01 says "as practicable"; that duty is not modelled.
- Agency does not permit pay-by-plate under 23302(e): whether P04 limits apply at all and what maxChargeCents should return.
-/

/-!
## Points a checker marked as unclear or missing

- P04 allows only the administrative fees that the agreement 'specifies in advance'. adminFeeCents is the fee the agency wants to charge, and nothing ties it to the amount in the agreement. If the agreement specifies $1 but the agency charges $5, the code allows the full $5.
- agencyPermitsPayByPlate is never used. The P01–P03 disclosure duties are not modeled.
-/

namespace CaliforniaLaw.VEH.S23301_8

/-- Facts about a pay-by-plate toll charge (VEH 23301.8). Money in cents. -/
structure Case where
  /-- The issuing agency permits pay-by-plate toll payment under Section 23302(e) (P01). -/
  agencyPermitsPayByPlate : Bool := true
  /-- The posted pay-by-plate toll amount, cents (P04). -/
  postedTollCents : Nat := 0
  /-- The agency has an agreement with the vehicle owner specifying in advance the administrative fees for pay-by-plate payment (P04). -/
  advanceFeeAgreement : Bool := false
  /-- Administrative fee in cents the agency wants to charge above the posted toll (P04). -/
  adminFeeCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total in cents the agency may charge the owner for the pay-by-plate toll: the posted toll, plus the administrative fee only if an advance agreement specifies it (P04). Does NOT cover violation penalties or disclosure duties. -/
-- "Except where the issuing agency has an agreement with a vehicle owner that specifies in advance any administrative fees ..., administrative costs shall be incorporated into the pay-by-plate toll amount, and no additional administrative costs shall be added above the posted pay-by-plate toll amount."
-- Reading: with an advance agreement, the fee (adminFeeCents) may be added; otherwise only the posted toll.
def maxChargeCents (c : Case) : Nat :=
  if c.advanceFeeAgreement then c.postedTollCents + c.adminFeeCents else c.postedTollCents

#guard maxChargeCents { postedTollCents := 500 } == 500
#guard maxChargeCents { postedTollCents := 500, adminFeeCents := 100 } == 500
#guard maxChargeCents { postedTollCents := 500, adminFeeCents := 100, advanceFeeAgreement := true } == 600
#guard maxChargeCents { postedTollCents := 500, adminFeeCents := 0, advanceFeeAgreement := true } == 500
#guard maxChargeCents { postedTollCents := 0, adminFeeCents := 1, advanceFeeAgreement := true } == 1
#guard maxChargeCents { postedTollCents := 0, adminFeeCents := 1 } == 0
#guard maxChargeCents { postedTollCents := 1, adminFeeCents := 1 } == 1
#guard maxChargeCents { postedTollCents := 250, adminFeeCents := 50, advanceFeeAgreement := true } == 300

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fee without agreement (P04): no admin cost above posted toll
#guard (maxChargeCents {postedTollCents := 500, adminFeeCents := 100, advanceFeeAgreement := false} == 500)

-- fee with advance agreement (P04): agreement exception allows specified fee
#guard (maxChargeCents {postedTollCents := 500, adminFeeCents := 100, advanceFeeAgreement := true} == 600)

-- no fee, no agreement (P04): posted toll
#guard (maxChargeCents {postedTollCents := 500, adminFeeCents := 0} == 500)

-- no fee, agreement (P04): posted toll plus zero
#guard (maxChargeCents {postedTollCents := 500, adminFeeCents := 0, advanceFeeAgreement := true} == 500)

-- zero toll, fee, agreement (P04): fee only
#guard (maxChargeCents {postedTollCents := 0, adminFeeCents := 50, advanceFeeAgreement := true} == 50)

-- zero toll, fee, no agreement (P04): no admin cost added
#guard (maxChargeCents {postedTollCents := 0, adminFeeCents := 50, advanceFeeAgreement := false} == 0)

-- 1 cent fee no agreement (P04): no admin cost added
#guard (maxChargeCents {postedTollCents := 875, adminFeeCents := 1} == 875)

-- 1 cent fee agreement (P04): 875 + 1
#guard (maxChargeCents {postedTollCents := 875, adminFeeCents := 1, advanceFeeAgreement := true} == 876)

-- large fee with agreement (P04): 1250 + 2500
#guard (maxChargeCents {postedTollCents := 1250, adminFeeCents := 2500, advanceFeeAgreement := true} == 3750)

-- large fee without agreement (P04): admin costs incorporated into posted toll
#guard (maxChargeCents {postedTollCents := 1250, adminFeeCents := 2500} == 1250)

-- defaults (P04): zero toll, no fee
#guard (maxChargeCents {} == 0)

-- agreement raises charge by exactly fee (P04): 375 vs 300
#guard (maxChargeCents {postedTollCents := 300, adminFeeCents := 75, advanceFeeAgreement := true} == maxChargeCents {postedTollCents := 300, adminFeeCents := 75} + 75)

end CaliforniaLaw.VEH.S23301_8
