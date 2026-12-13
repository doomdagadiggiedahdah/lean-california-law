/-!
# Vehicle Code § 22351

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** (a) The speed of any vehicle upon a highway not in excess of the limits specified in Section 22352 or established as authorized in this code is lawful unless clearly proved to be in violation of the basic speed law.

**P02** (b) The speed of any vehicle upon a highway in excess of the prima facie speed limits in Section 22352 or established as authorized in this code is prima facie unlawful unless the defendant establishes by competent evidence that the speed in excess of said limits did not constitute a violation of the basic speed law at the time, place and under the conditions then existing.
-/

/-!
## Choices made where the text is open

- If a basic speed law violation is clearly proved AND the defendant also established no violation, which prevails? The rule lets "clearly proved" win and returns unlawful.
- Over the limit with a clearly proved violation is returned as unlawful (not prima facie unlawful), following the header's description of the unlawful status.
- Who decides whether a violation is "clearly proved" or the defendant's evidence is "competent" is left to the court; both are taken as given facts.
- Speed over the limit where both a basic speed law violation is clearly proved and the defendant is said to have established no violation (contradictory findings): rebutted or unlawful.
-/

/-!
## Points a checker marked as unclear or missing

- when speed is over the limit and a basic speed law violation is clearly proved, the code returns 'unlawful' instead of 'primaFacieUnlawful'. The section only states P02's presumption for excess speeds. Treating a proven violation as unlawful is a fair reading.
- when clearlyProvedBasicViolation and defendantEstablishedNoViolation are both true, the code lets the clear proof win. The facts contradict each other, and the section does not say which prevails.
-/

namespace CaliforniaLaw.VEH.S22351

/-- Legal status of a vehicle's speed on a highway (P01, P02). -/
inductive SpeedStatus where
  /-- Lawful: speed is not over the limit and no violation of the basic speed law is clearly proved (P01). -/
  | lawful
  /-- Prima facie unlawful, with no successful rebuttal by the defendant (P02). -/
  | primaFacieUnlawful
  /-- Unlawful because a violation of the basic speed law is clearly proved (P01 exception), or the prima facie case is not rebutted and basic-law violation is shown. -/
  | unlawful
  /-- Over the prima facie limit, but the defendant established by competent evidence no basic speed law violation (P02). -/
  | rebutted
  deriving DecidableEq, Repr

/-- Facts about one vehicle's speed on a highway. -/
structure Case where
  /-- Speed of the vehicle in miles per hour (P01, P02). -/
  speedMph : Nat := 0
  /-- The applicable prima facie speed limit in miles per hour, from Section 22352 or as authorized in this code (P01, P02). -/
  limitMph : Nat := 0
  /-- True if it is clearly proved that the speed violated the basic speed law at the time, place and conditions (P01). -/
  clearlyProvedBasicViolation : Bool := false
  /-- True if the defendant established by competent evidence that the speed over the limit did not violate the basic speed law at the time, place and conditions then existing (P02). -/
  defendantEstablishedNoViolation : Bool := false
  deriving DecidableEq, Repr

/-- The legal status of the speed under this section: lawful, prima facie unlawful, rebutted, or unlawful.
Does NOT cover penalties, or what the limit is (given as a fact). -/
/- (a) "The speed of any vehicle upon a highway not in excess of the limits ... is lawful unless clearly proved to be in violation of the basic speed law."
   (b) "The speed of any vehicle upon a highway in excess of the prima facie speed limits ... is prima facie unlawful unless the defendant establishes by competent evidence that the speed in excess of said limits did not constitute a violation of the basic speed law at the time, place and under the conditions then existing."
   Reading: a clearly proved basic-law violation is unlawful at any speed. Otherwise, over the limit is rebutted if the defendant established no violation, else prima facie unlawful; at or under the limit is lawful.
   If both "clearly proved" and "defendant established" are true (contradictory), clearly proved wins (listed in the open points above). -/
def speedStatus (c : Case) : SpeedStatus :=
  if c.clearlyProvedBasicViolation then SpeedStatus.unlawful
  else if decide (c.speedMph > c.limitMph) then
    (if c.defendantEstablishedNoViolation then SpeedStatus.rebutted
     else SpeedStatus.primaFacieUnlawful)
  else SpeedStatus.lawful

#guard speedStatus { speedMph := 55, limitMph := 55 } == SpeedStatus.lawful
#guard speedStatus { speedMph := 54, limitMph := 55 } == SpeedStatus.lawful
#guard speedStatus { speedMph := 56, limitMph := 55 } == SpeedStatus.primaFacieUnlawful
#guard speedStatus { speedMph := 56, limitMph := 55, defendantEstablishedNoViolation := true } == SpeedStatus.rebutted
#guard speedStatus { speedMph := 55, limitMph := 55, clearlyProvedBasicViolation := true } == SpeedStatus.unlawful
#guard speedStatus { speedMph := 56, limitMph := 55, clearlyProvedBasicViolation := true } == SpeedStatus.unlawful
#guard speedStatus { speedMph := 40, limitMph := 55, defendantEstablishedNoViolation := true } == SpeedStatus.lawful
#guard speedStatus { speedMph := 0, limitMph := 0 } == SpeedStatus.lawful
#guard speedStatus { speedMph := 1, limitMph := 0 } == SpeedStatus.primaFacieUnlawful

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- at limit (P01): not in excess of limit
#guard (speedStatus {speedMph := 65, limitMph := 65} == SpeedStatus.lawful)

-- one under (P01): under limit
#guard (speedStatus {speedMph := 64, limitMph := 65} == SpeedStatus.lawful)

-- one over (P02): in excess, no rebuttal
#guard (speedStatus {speedMph := 66, limitMph := 65} == SpeedStatus.primaFacieUnlawful)

-- one over, rebutted (P02): defendant established no basic-law violation
#guard (speedStatus {speedMph := 66, limitMph := 65, defendantEstablishedNoViolation := true} == SpeedStatus.rebutted)

-- at limit, clearly proved (P01): unless clearly proved in violation
#guard (speedStatus {speedMph := 65, limitMph := 65, clearlyProvedBasicViolation := true} == SpeedStatus.unlawful)

-- well under, clearly proved (P01): basic speed law violation proved
#guard (speedStatus {speedMph := 30, limitMph := 65, clearlyProvedBasicViolation := true} == SpeedStatus.unlawful)

-- over, clearly proved, no rebuttal (P02): not rebutted and violation shown
#guard (speedStatus {speedMph := 70, limitMph := 65, clearlyProvedBasicViolation := true} == SpeedStatus.unlawful)

-- at limit, defendant evidence irrelevant (P01): P02 only over the limit
#guard (speedStatus {speedMph := 65, limitMph := 65, defendantEstablishedNoViolation := true} == SpeedStatus.lawful)

-- far over (P02): in excess
#guard (speedStatus {speedMph := 80, limitMph := 25} == SpeedStatus.primaFacieUnlawful)

-- 26 in 25, rebutted (P02): rebutted
#guard (speedStatus {speedMph := 26, limitMph := 25, defendantEstablishedNoViolation := true} == SpeedStatus.rebutted)

-- stopped (P01): not in excess
#guard (speedStatus {speedMph := 0, limitMph := 25} == SpeedStatus.lawful)

-- at limit, proved and defendant evidence (P01): P01 exception; P02 rebuttal not relevant at limit
#guard (speedStatus {speedMph := 25, limitMph := 25, clearlyProvedBasicViolation := true, defendantEstablishedNoViolation := true} == SpeedStatus.unlawful)

end CaliforniaLaw.VEH.S22351
