/-!
# Civil Code § 3317

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by a carrier’s delay in the delivery of freight, is deemed to be the depreciation in the intrinsic value of the freight during the delay, and also the depreciation, if any, in the market value thereof, otherwise than by reason of a depreciation in its intrinsic value, at the place where it ought to have been delivered, and between the day at which it ought to have been delivered, and the day of its actual delivery.
-/

/-!
## Choices made where the text is open

- "Depreciation in the intrinsic value ... during the delay" and the market value "at the place where it ought to have been delivered": the header gives both figures; the section does not say how to measure either. A court would decide.
- "Also" is read as adding the two amounts; the text does not say they may overlap, and the market figure is defined to exclude intrinsic depreciation.
- Negative market change (value rose) is not modelled; the header uses 0 for no depreciation.
-/

/-!
## Points a checker marked as unclear or missing

- whether there was a delay at all, and the place and dates of measurement, are folded into the input amounts rather than modeled; a market-value rise is represented as 0, consistent with 'if any'.
-/

namespace CaliforniaLaw.CIV.S3317

/-- Facts about a carrier's late delivery of freight (P01). -/
structure Case where
  /-- Depreciation in the intrinsic value of the freight during the delay, in cents; 0 if none (P01). -/
  intrinsicDepreciationCents : Nat := 0
  /-- Depreciation, in cents, in the market value of the freight at the place where it ought to have been delivered, between the day it ought to have been delivered and the day actually delivered, that is NOT due to depreciation in its intrinsic value; 0 if none (P01). -/
  otherMarketDepreciationCents : Nat := 0
  deriving DecidableEq, Repr

/-- The detriment deemed caused by the carrier's delay, in cents: intrinsic depreciation plus other market depreciation. Does NOT cover other damages or whether the carrier is liable. -/
/- "The detriment caused by a carrier's delay in the delivery of freight, is deemed to be the depreciation in the intrinsic value of the freight during the delay, and also the depreciation, if any, in the market value thereof, otherwise than by reason of a depreciation in its intrinsic value, at the place where it ought to have been delivered, and between the day at which it ought to have been delivered, and the day of its actual delivery." -/
def delayDetrimentCents (c : Case) : Nat :=
  c.intrinsicDepreciationCents + c.otherMarketDepreciationCents

#guard delayDetrimentCents { } == 0
#guard delayDetrimentCents { intrinsicDepreciationCents := 1 } == 1
#guard delayDetrimentCents { otherMarketDepreciationCents := 1 } == 1
#guard delayDetrimentCents { intrinsicDepreciationCents := 100, otherMarketDepreciationCents := 50 } == 150
#guard delayDetrimentCents { intrinsicDepreciationCents := 0, otherMarketDepreciationCents := 99999 } == 99999
#guard delayDetrimentCents { intrinsicDepreciationCents := 99999, otherMarketDepreciationCents := 0 } == 99999
#guard delayDetrimentCents { intrinsicDepreciationCents := 1, otherMarketDepreciationCents := 1 } == 2
#guard delayDetrimentCents { intrinsicDepreciationCents := 500, otherMarketDepreciationCents := 500 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no depreciation (P01): 0 + 0
#guard (delayDetrimentCents {} == 0)

-- intrinsic only (P01): 100 + 0
#guard (delayDetrimentCents { intrinsicDepreciationCents := 100 } == 100)

-- market only (P01): 0 + 250
#guard (delayDetrimentCents { otherMarketDepreciationCents := 250 } == 250)

-- both (P01): 100 + 250
#guard (delayDetrimentCents { intrinsicDepreciationCents := 100, otherMarketDepreciationCents := 250 } == 350)

-- one cent each (P01): 1 + 1
#guard (delayDetrimentCents { intrinsicDepreciationCents := 1, otherMarketDepreciationCents := 1 } == 2)

-- carry (P01): 999 + 1
#guard (delayDetrimentCents { intrinsicDepreciationCents := 999, otherMarketDepreciationCents := 1 } == 1000)

-- odd amounts (P01): 12345 + 67890
#guard (delayDetrimentCents { intrinsicDepreciationCents := 12345, otherMarketDepreciationCents := 67890 } == 80235)

-- large intrinsic (P01): 500000 + 0
#guard (delayDetrimentCents { intrinsicDepreciationCents := 500000 } == 500000)

-- equal amounts (P01): 100000 + 100000
#guard (delayDetrimentCents { intrinsicDepreciationCents := 100000, otherMarketDepreciationCents := 100000 } == 200000)

-- one cent market (P01): 0 + 1
#guard (delayDetrimentCents { otherMarketDepreciationCents := 1 } == 1)

-- one cent intrinsic (P01): 1 + 0
#guard (delayDetrimentCents { intrinsicDepreciationCents := 1 } == 1)

-- market larger than intrinsic (P01): 2500 + 97500
#guard (delayDetrimentCents { intrinsicDepreciationCents := 2500, otherMarketDepreciationCents := 97500 } == 100000)

end CaliforniaLaw.CIV.S3317
