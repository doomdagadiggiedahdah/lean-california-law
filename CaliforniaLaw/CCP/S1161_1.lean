/-!
# Code of Civil Procedure § 1161.1

Status: **passed**

## The law

Stats. 1990, Ch. 890, Sec. 1 (SB 2498, 1989-90 session). In force from 1991-01-01.

**P01** With respect to application of Section 1161 in cases of possession of commercial real property after default in the payment of rent:

**P02** (a) If the amount stated in the notice provided to the tenant pursuant to subdivision (2) of Section 1161 is clearly identified by the notice as an estimate and the amount claimed is not in fact correct, but it is determined upon the trial or other judicial determination that rent was owing, and the amount claimed in the notice was reasonably estimated, the tenant shall be subject to judgment for possession and the
actual amount of rent and other sums found to be due.

**P03** However, if (1) upon receipt of such a notice claiming an amount identified by the notice as an estimate, the tenant tenders to the landlord within the time for payment required by the notice, the amount which the tenant has reasonably estimated to be due and (2) if at trial it is determined that the amount of rent then due was the amount tendered by the tenant or a lesser amount, the tenant shall be deemed the prevailing party for all purposes.

**P04** If the court determines that the amount so tendered by the tenant was less than the amount due, but was reasonably estimated, the tenant shall retain the right to possession if the tenant pays to the landlord within five days of the effective date of the judgment (1) the amount previously tendered if it had not been previously accepted, (2) the difference between the amount tendered and the amount determined by the court to be due, and (3) any other sums as ordered by the court.

**P05** (b) If the landlord accepts a partial payment of rent, including any payment pursuant to subdivision (a), after serving notice pursuant to Section 1161, the landlord, without any further notice to the tenant, may commence and pursue an action under this chapter to recover the difference between the amount demanded in that notice and the payment actually received, and this shall be specified in the complaint.

**P06** (c) If the landlord accepts a partial payment of rent after filing the complaint pursuant to Section 1166, the landlord’s acceptance of the partial payment is evidence only of that payment, without waiver of any rights or defenses of any of the parties.

**P07** The landlord shall be entitled to amend the complaint to reflect the partial payment without creating a necessity for the filing of an additional answer or other responsive pleading by the tenant, and without prior leave of court,
and such an amendment shall not delay the matter from proceeding.

**P08** However, this subdivision shall apply only if the landlord provides actual notice to the tenant that acceptance of the partial rent payment does not constitute a waiver of any rights, including any right the landlord may have to recover possession of the property.

**P09** (d) “Commercial real property” as used in this section, means all real property in this state except dwelling units made subject to Chapter 2 (commencing with Section 1940) of Title 5 of Part 4 of Division 3 of the Civil Code, mobilehomes as defined in Section 798.3 of the Civil Code, or recreational vehicles as defined in Section 799.24 of the Civil Code.

**P10** (e) For the purposes of this section, there is a presumption affecting the burden of proof that the amount of rent claimed or tendered is reasonably estimated if, in relation to the amount determined to
be due upon the trial or other judicial determination of that issue, the amount claimed or tendered was no more than 20 percent more or less than the amount determined to be due.

**P11** However, if the rent due is contingent upon information primarily within the knowledge of the one party to the lease and that information has not been furnished to, or has not accurately been furnished to, the other party, the court shall consider that fact in determining the reasonableness of the amount of rent claimed or tendered pursuant to subdivision (a).
-/

/-!
## Choices made where the text is open

- P11: how much weight the court gives to withheld or inaccurate information about rent is for the court. noticeAmountPresumedReasonable ignores rentDependsOnWithheldInformation.
- P10: the presumption is also stated for the amount "tendered", but the header function only covers the notice amount; tenderReasonablyEstimated is taken as a plain fact. Should the 20 percent presumption set that field?
- P03: I require the tender to be "reasonably estimated" as well as in time and at or above the amount found due. If the tender was at or above the amount due, is reasonableness still required?
- P03 does not need the notice amount to have been wrong or reasonably estimated (the header has no field for that); I did not require it.
- P10: when the amount determined due is 0, only a notice of 0 passes the 20 percent test. The text does not say what to do then.
- Rounding: 20 percent is tested exactly (claimed*5 against due*6 and due*4), no rounding to cents.
- Whether rentDependsOnWithheldInformation changes the presumption result (P11 says the court "shall consider" it, not that the presumption fails).
- Amount determined due of zero: how the 20 percent band applies.
-/

/-!
## Points a checker marked as unclear or missing

- noticeAmountPresumedReasonable returns false when the notice was not identified as an estimate. The presumption only matters under subdivision (a), which requires an estimate, so this is acceptable.
- the P10 presumption for the tenant's tendered amount, the P04 five-day cure, subdivisions (b) and (c), and the P08 actual-notice condition are not modelled. Only the presumption for the notice amount and the prevailing-party rule are computed.
-/

namespace CaliforniaLaw.CCP.S1161_1

/-- Facts about a commercial rent-default notice and trial (CCP 1161.1). -/
structure Case where
  /-- True if the property is commercial real property: real property in California other than dwelling units under Civil Code ch. 2 of tit. 5 (from 1940), mobilehomes, or recreational vehicles (P01, P09). -/
  isCommercialRealProperty : Bool := true
  /-- True if the notice under Section 1161 clearly identifies the stated amount as an estimate (P02). -/
  noticeIdentifiedAsEstimate : Bool := false
  /-- Amount of rent claimed in the notice, in cents (P02, P10). -/
  noticeAmountCents : Nat := 0
  /-- True if the tenant tendered an amount to the landlord within the time for payment required by the notice (P03). -/
  tenantTenderedInTime : Bool := false
  /-- Amount the tenant tendered, in cents (P03). -/
  tenderAmountCents : Nat := 0
  /-- True if the tenant reasonably estimated the amount tendered (P03). -/
  tenderReasonablyEstimated : Bool := false
  /-- Amount of rent determined at trial or other judicial determination to have been due, in cents (P02, P10). -/
  amountDeterminedDueCents : Nat := 0
  /-- True if the rent due depends on information primarily within one party's knowledge that was not (accurately) furnished to the other; the court must weigh this when judging reasonableness (P11). -/
  rentDependsOnWithheldInformation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the amount claimed in the notice is presumed reasonably estimated under subdivision (e): true if the notice amount is no more than 20 percent above or below the amount determined due. The presumption affects burden of proof only; subdivision (e)'s final caveat is left to the court. Returns false when the section does not apply (not commercial, or notice not identified as an estimate). -/
-- P10: "there is a presumption affecting the burden of proof that the amount of rent claimed or tendered is reasonably estimated if, in relation to the amount determined to be due upon the trial or other judicial determination of that issue, the amount claimed or tendered was no more than 20 percent more or less than the amount determined to be due."
-- P09: "'Commercial real property' ... means all real property in this state except dwelling units ..., mobilehomes ..., or recreational vehicles ..."
-- 20 percent is done in whole numbers: claimed*5 <= due*6 and claimed*5 >= due*4.
def noticeAmountPresumedReasonable (c : Case) : Bool :=
  c.isCommercialRealProperty && c.noticeIdentifiedAsEstimate
    && decide (c.noticeAmountCents * 5 ≤ c.amountDeterminedDueCents * 6)
    && decide (c.noticeAmountCents * 5 ≥ c.amountDeterminedDueCents * 4)

/-- Whether the tenant is deemed the prevailing party for all purposes under subdivision (a): true means yes. Does not cover the five-day cure to retain possession. -/
-- P03: "However, if (1) upon receipt of such a notice claiming an amount identified by the notice as an estimate, the tenant tenders to the landlord within the time for payment required by the notice, the amount which the tenant has reasonably estimated to be due and (2) if at trial it is determined that the amount of rent then due was the amount tendered by the tenant or a lesser amount, the tenant shall be deemed the prevailing party for all purposes."
-- Both (1) and (2) are required (the "and" joins them).
def tenantDeemedPrevailing (c : Case) : Bool :=
  c.isCommercialRealProperty && c.noticeIdentifiedAsEstimate && c.tenantTenderedInTime
    && c.tenderReasonablyEstimated && decide (c.amountDeterminedDueCents ≤ c.tenderAmountCents)

def tBase : Case :=
  { noticeIdentifiedAsEstimate := true, noticeAmountCents := 120000, amountDeterminedDueCents := 100000,
    tenantTenderedInTime := true, tenderAmountCents := 100000, tenderReasonablyEstimated := true }

-- exactly 20 percent over
#guard noticeAmountPresumedReasonable tBase = true
-- one cent over 20 percent
#guard noticeAmountPresumedReasonable { tBase with noticeAmountCents := 120001 } = false
-- exactly 20 percent under
#guard noticeAmountPresumedReasonable { tBase with noticeAmountCents := 80000 } = true
-- one cent under 20 percent under
#guard noticeAmountPresumedReasonable { tBase with noticeAmountCents := 79999 } = false
#guard noticeAmountPresumedReasonable { tBase with noticeIdentifiedAsEstimate := false } = false
#guard noticeAmountPresumedReasonable { tBase with isCommercialRealProperty := false } = false
#guard noticeAmountPresumedReasonable { tBase with noticeAmountCents := 100000 } = true
-- tenant prevailing: due equals tender
#guard tenantDeemedPrevailing tBase = true
-- due one cent more than tender
#guard tenantDeemedPrevailing { tBase with amountDeterminedDueCents := 100001 } = false
-- due less than tender
#guard tenantDeemedPrevailing { tBase with amountDeterminedDueCents := 90000 } = true
#guard tenantDeemedPrevailing { tBase with tenantTenderedInTime := false } = false
#guard tenantDeemedPrevailing { tBase with tenderReasonablyEstimated := false } = false
#guard tenantDeemedPrevailing { tBase with noticeIdentifiedAsEstimate := false } = false
#guard tenantDeemedPrevailing { tBase with isCommercialRealProperty := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice equals amount due (P10): 0% off
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 100000, amountDeterminedDueCents := 100000} == true)

-- notice exactly 20% over (P10): no more than 20 percent more
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 120000, amountDeterminedDueCents := 100000} == true)

-- notice one cent over 20% above (P10): more than 20 percent more
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 120001, amountDeterminedDueCents := 100000} == false)

-- notice 19.999% over (P10): within 20 percent
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 119999, amountDeterminedDueCents := 100000} == true)

-- notice exactly 20% under (P10): no more than 20 percent less
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 80000, amountDeterminedDueCents := 100000} == true)

-- notice one cent beyond 20% under (P10): more than 20 percent less
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 79999, amountDeterminedDueCents := 100000} == false)

-- notice 19.999% under (P10): within 20 percent
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 80001, amountDeterminedDueCents := 100000} == true)

-- notice double the amount due (P10): 100 percent more
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := true, noticeAmountCents := 200000, amountDeterminedDueCents := 100000} == false)

-- notice not identified as estimate (P02 P10): header: false when notice not an estimate
#guard (noticeAmountPresumedReasonable {noticeIdentifiedAsEstimate := false, noticeAmountCents := 100000, amountDeterminedDueCents := 100000} == false)

-- not commercial property (P01 P09): section applies to commercial property only
#guard (noticeAmountPresumedReasonable {isCommercialRealProperty := false, noticeIdentifiedAsEstimate := true, noticeAmountCents := 100000, amountDeterminedDueCents := 100000} == false)

-- tender equals amount due (P03): rent due was the amount tendered
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := true, tenderAmountCents := 100000, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == true)

-- tender more than due (P03): due was a lesser amount
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := true, tenderAmountCents := 100001, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == true)

-- tender one cent short (P03 P04): tender less than amount due
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := true, tenderAmountCents := 99999, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == false)

-- tender late (P03): must tender within time required by notice
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := false, tenderAmountCents := 100000, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == false)

-- tender not reasonably estimated (P03): must tender amount reasonably estimated
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := true, tenderAmountCents := 100000, tenderReasonablyEstimated := false, amountDeterminedDueCents := 100000} == false)

-- notice not an estimate (P03): applies to notice identified as estimate
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := false, noticeAmountCents := 110000, tenantTenderedInTime := true, tenderAmountCents := 100000, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == false)

-- not commercial, tender matches (P01 P09): commercial property only
#guard (tenantDeemedPrevailing {isCommercialRealProperty := false, noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := true, tenderAmountCents := 100000, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == false)

-- tender exceeds due, late (P03): both conditions required
#guard (tenantDeemedPrevailing {noticeIdentifiedAsEstimate := true, noticeAmountCents := 110000, tenantTenderedInTime := false, tenderAmountCents := 150000, tenderReasonablyEstimated := true, amountDeterminedDueCents := 100000} == false)

end CaliforniaLaw.CCP.S1161_1
