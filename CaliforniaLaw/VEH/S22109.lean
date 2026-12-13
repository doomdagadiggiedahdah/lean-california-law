/-!
# Vehicle Code § 22109

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall stop or suddenly decrease the speed of a vehicle on a highway without first giving an appropriate signal in the manner provided in this chapter to the driver of any vehicle immediately to the rear when there is opportunity to give the signal.
-/

/-!
## Choices made where the text is open

- "suddenly", "appropriate signal" and "opportunity to give the signal" are left to a court; taken as the header flags.
- "when there is opportunity to give the signal" is read as a condition on the whole duty, so with no opportunity there is no violation.
- The duty is read as owed only when a vehicle is immediately to the rear.
- Stopping or suddenly slowing without a signal when no vehicle is immediately to the rear: "to the driver of any vehicle immediately to the rear" can be read as requiring such a vehicle or as applying generally.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats 'no vehicle immediately to the rear' as no violation. The words require a signal 'to the driver of any vehicle immediately to the rear', so with no such vehicle there is no one owed a signal. This is a fair reading.
- 'appropriate signal in the manner provided in this chapter' depends on other sections that are not in the files. gaveAppropriateSignal is taken as given.
-/

namespace CaliforniaLaw.VEH.S22109

/-- Facts about one driver's stop or slowdown. -/
structure Case where
  /-- P01: the vehicle was on a highway. -/
  onHighway : Bool := false
  /-- P01: the person stopped the vehicle. -/
  stopped : Bool := false
  /-- P01: the person suddenly decreased the vehicle's speed. -/
  suddenlyDecreasedSpeed : Bool := false
  /-- P01: there was a vehicle immediately to the rear. -/
  vehicleImmediatelyBehind : Bool := false
  /-- P01: there was an opportunity to give a signal. -/
  hadOpportunityToSignal : Bool := false
  /-- P01: before stopping or slowing, an appropriate signal in the manner provided in the chapter was given to the driver behind. -/
  gaveAppropriateSignal : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person violated this section (true = violation). It does not cover penalties or fault in any collision. -/
/- "No person shall stop or suddenly decrease the speed of a vehicle on a highway without first giving an appropriate signal in the manner provided in this chapter to the driver of any vehicle immediately to the rear when there is opportunity to give the signal." -/
def violates (c : Case) : Bool :=
  c.onHighway && (c.stopped || c.suddenlyDecreasedSpeed)
    && c.vehicleImmediatelyBehind && c.hadOpportunityToSignal && !c.gaveAppropriateSignal

def base : Case :=
  { onHighway := true, stopped := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true }

#guard violates base == true
#guard violates { base with stopped := false, suddenlyDecreasedSpeed := true } == true
#guard violates { base with suddenlyDecreasedSpeed := true } == true
#guard violates { base with stopped := false } == false
#guard violates { base with onHighway := false } == false
#guard violates { base with vehicleImmediatelyBehind := false } == false
#guard violates { base with hadOpportunityToSignal := false } == false
#guard violates { base with gaveAppropriateSignal := true } == false
#guard violates {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stop without signal (P01): stopped without signal when there was opportunity
#guard (violates {onHighway := true, stopped := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true} == true)

-- sudden slow without signal (P01): sudden decrease without signal
#guard (violates {onHighway := true, suddenlyDecreasedSpeed := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true} == true)

-- stop and slow without signal (P01): both acts
#guard (violates {onHighway := true, stopped := true, suddenlyDecreasedSpeed := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true} == true)

-- stop with signal (P01): signal given
#guard (violates {onHighway := true, stopped := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true, gaveAppropriateSignal := true} == false)

-- slow with signal (P01): signal given
#guard (violates {onHighway := true, suddenlyDecreasedSpeed := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true, gaveAppropriateSignal := true} == false)

-- stop no opportunity (P01): duty only when there is opportunity
#guard (violates {onHighway := true, stopped := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := false} == false)

-- slow no opportunity (P01): duty only when there is opportunity
#guard (violates {onHighway := true, suddenlyDecreasedSpeed := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := false} == false)

-- not on highway (P01): only on a highway
#guard (violates {onHighway := false, stopped := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true} == false)

-- neither stopped nor slowed (P01): no stop or sudden decrease
#guard (violates {onHighway := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true} == false)

-- off highway slow (P01): only on a highway
#guard (violates {onHighway := false, suddenlyDecreasedSpeed := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := true} == false)

-- signal and no opportunity (P01): signal given anyway
#guard (violates {onHighway := true, stopped := true, vehicleImmediatelyBehind := true, hadOpportunityToSignal := false, gaveAppropriateSignal := true} == false)

-- default (P01): nothing happened
#guard (violates {} == false)

end CaliforniaLaw.VEH.S22109
