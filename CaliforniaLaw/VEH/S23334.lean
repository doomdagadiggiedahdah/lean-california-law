/-!
# Vehicle Code § 23334

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation may adopt rules and regulations not inconsistent with this chapter for the control of traffic on any vehicular crossing to aid and insure the safe and orderly flow of traffic, and shall, so far as practicable, notify the public of the rules and regulations by signs on the vehicular crossing.
-/

/-!
## Choices made where the text is open

- P01: "to aid and insure the safe and orderly flow of traffic" is read as a condition on the power to adopt a rule; it could be only a statement of purpose, with the court judging it loosely.
- P01: "so far as practicable" leaves practicability to a judgment; the header gives it as a fact.
- P01: the section does not say whether signs are a condition for the rule taking effect; I only model the duty to post them.
- P01: "this chapter" is not identified in the section text; consistency is taken from the header fact.
- Whether signs must be posted when practicable for a rule that fails the adoption conditions (inconsistent with the chapter, not for a crossing, or not aiding flow); the header excludes validity, so the result is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- the code makes the purpose clause ('to aid and insure the safe and orderly flow of traffic') a condition on the rulemaking power. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23334

/-- Facts about a proposed traffic rule of the Department of Transportation (P01). -/
structure Case where
  /-- The rule is for control of traffic on a vehicular crossing (P01). -/
  forVehicularCrossing : Bool := false
  /-- The rule aims to aid and insure safe and orderly flow of traffic (P01). -/
  aidsSafeOrderlyFlow : Bool := false
  /-- The rule is not inconsistent with this chapter (P01). -/
  consistentWithChapter : Bool := false
  /-- It is practicable to notify the public by signs on the crossing (P01). -/
  signsPracticable : Bool := false
  deriving DecidableEq, Repr

/-- True if the Department may adopt the rule (P01). Does not cover procedure for adoption. -/
/- P01: "The Department of Transportation may adopt rules and regulations not inconsistent with this chapter for the
   control of traffic on any vehicular crossing to aid and insure the safe and orderly flow of traffic..."
   All three conditions are required (plainest reading: the purpose clause limits the power). -/
def mayAdoptRule (c : Case) : Bool :=
  c.forVehicularCrossing && c.aidsSafeOrderlyFlow && c.consistentWithChapter

/-- True if the Department must notify the public of the rule by signs on the crossing (P01: "so far as practicable"). Does not cover whether the rule was validly adopted. -/
/- P01: "...and shall, so far as practicable, notify the public of the rules and regulations by signs on the vehicular
   crossing." The duty applies exactly when signs are practicable. -/
def mustPostSigns (c : Case) : Bool :=
  c.signsPracticable

#guard mayAdoptRule {} == false
#guard mayAdoptRule { forVehicularCrossing := true, aidsSafeOrderlyFlow := true, consistentWithChapter := true } == true
#guard mayAdoptRule { aidsSafeOrderlyFlow := true, consistentWithChapter := true } == false
#guard mayAdoptRule { forVehicularCrossing := true, consistentWithChapter := true } == false
#guard mayAdoptRule { forVehicularCrossing := true, aidsSafeOrderlyFlow := true } == false
#guard mustPostSigns {} == false
#guard mustPostSigns { signsPracticable := true } == true
#guard mustPostSigns { signsPracticable := true, forVehicularCrossing := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): may adopt
#guard (mayAdoptRule {forVehicularCrossing := true, aidsSafeOrderlyFlow := true, consistentWithChapter := true} == true)

-- all met, signs practicable (P01): signs do not affect power
#guard (mayAdoptRule {forVehicularCrossing := true, aidsSafeOrderlyFlow := true, consistentWithChapter := true, signsPracticable := true} == true)

-- not for a crossing (P01): must be on vehicular crossing
#guard (mayAdoptRule {aidsSafeOrderlyFlow := true, consistentWithChapter := true} == false)

-- not aiding flow (P01): purpose required
#guard (mayAdoptRule {forVehicularCrossing := true, consistentWithChapter := true} == false)

-- inconsistent with chapter (P01): not inconsistent required
#guard (mayAdoptRule {forVehicularCrossing := true, aidsSafeOrderlyFlow := true} == false)

-- nothing met (P01): no power
#guard (mayAdoptRule {} == false)

-- only consistent (P01): other conditions missing
#guard (mayAdoptRule {consistentWithChapter := true, signsPracticable := true} == false)

-- only for crossing (P01): other conditions missing
#guard (mayAdoptRule {forVehicularCrossing := true} == false)

-- valid rule, signs practicable (P01): shall notify so far as practicable
#guard (mustPostSigns {forVehicularCrossing := true, aidsSafeOrderlyFlow := true, consistentWithChapter := true, signsPracticable := true} == true)

-- valid rule, signs impracticable (P01): only so far as practicable
#guard (mustPostSigns {forVehicularCrossing := true, aidsSafeOrderlyFlow := true, consistentWithChapter := true, signsPracticable := false} == false)

-- default, signs impracticable (P01): not practicable
#guard (mustPostSigns {} == false)

-- crossing rule only, signs impracticable (P01): not practicable
#guard (mustPostSigns {forVehicularCrossing := true} == false)

end CaliforniaLaw.VEH.S23334
