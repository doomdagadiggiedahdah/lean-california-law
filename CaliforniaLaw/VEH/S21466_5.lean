/-!
# Vehicle Code § 21466.5

Status: **passed**

## The law

Stats. 1970, Ch. 968. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No person shall place or maintain or display, upon or in view of any highway, any light of any color of such brilliance as to impair the vision of drivers upon the highway.

**P02** A light source shall be considered vision impairing when its brilliance exceeds the values listed below.

**P03** The brightness reading of an objectionable light source shall be measured with a 1 1 2 -degree photoelectric brightness meter placed at the driver’s point of view.

**P04** The maximum measured brightness of the light source within 10 degrees from the driver’s normal line of sight shall not be more than 1,000 times the minimum measured brightness in the driver’s field of view, except that when the minimum measured brightness in the field of view is 10 foot-lamberts or less, the measured brightness of the light source in foot-lambert shall not exceed 500 plus 100 times the angle, in degrees, between the driver’s line of sight and the light source.

**P05** The provisions of this section shall not apply to railroads as defined in Section 229 of the Public Utilities Code.
-/

/-!
## Choices made where the text is open

- P04 "except that": read as replacing the 1,000-times test when the minimum field brightness is 10 foot-lamberts or less (only 500 + 100 x angle then applies). The header summary says "or", which would apply both tests; the two readings differ, for example minimum 0, source 100, angle 0. Please confirm.
- P04 speaks of the source "within 10 degrees" of the line of sight, but the angle input can exceed 10. The rule uses the angle as given with no cap.
- P01 "of such brilliance as to impair vision" is taken to mean exactly the P02/P04 test, with no separate finding that vision was impaired.
- When the minimum field brightness is 10 foot-lamberts or less, it is unclear whether the 500 + 100 x angle limit replaces the 1,000-times limit ("except that") or is added to it. Example: min 1, angle 10, source 1200 is under 1500 but over 1000. Example: min 10, angle 100, source 10200 is under 10500 but over 10000.
- Minimum field brightness of 0: the 1,000-times rule would make any light at all vision impairing, but under the low-light rule only lights over 500 + 100 x angle are. Which one applies depends on the same question.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats the 'except that' clause as replacing the 1,000x test when the minimum field brightness is <= 10 fL, rather than adding to it. This is a fair reading of 'except that'.
- The code applies the 500 + 100 x angle limit at any angle. P04 measures the source 'within 10 degrees' of the line of sight, and the text does not say whether sources outside 10 degrees are covered.
- P01 has a general ban on lights 'of such brilliance as to impair the vision of drivers'. The code tests only the numeric thresholds in P02–P04, which the text treats as defining impairment.
-/

namespace CaliforniaLaw.VEH.S21466_5

/-- One light source placed, maintained or displayed in view of a highway. Brightness in foot-lamberts, measured whole, with a 1 1/2-degree photoelectric brightness meter at the driver's point of view (P03). -/
structure Case where
  /-- The light is placed, maintained or displayed upon or in view of a highway (P01). -/
  inViewOfHighway : Bool := true
  /-- The person responsible is a railroad as defined in Public Utilities Code Section 229 (P05). -/
  isRailroad : Bool := false
  /-- Maximum measured brightness of the light source within 10 degrees of the driver's normal line of sight, in foot-lamberts (P04). -/
  maxSourceBrightnessFL : Nat := 0
  /-- Minimum measured brightness in the driver's field of view, in foot-lamberts (P04). -/
  minFieldBrightnessFL : Nat := 0
  /-- Angle in whole degrees between the driver's line of sight and the light source (P04). -/
  angleDegrees : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: brilliance exceeds the P04 limit. -/
-- P04: "The maximum measured brightness of the light source within 10 degrees from the driver's normal line of sight shall not be more than 1,000 times the minimum measured brightness in the driver's field of view, except that when the minimum measured brightness in the field of view is 10 foot-lamberts or less, the measured brightness of the light source in foot-lambert shall not exceed 500 plus 100 times the angle ..."
-- Reading: "except that" REPLACES the 1,000-times test when the minimum is 10 or less (listed in the open points above).
def brillianceExceeds (c : Case) : Bool :=
  if c.minFieldBrightnessFL ≤ 10 then
    decide (c.maxSourceBrightnessFL > 500 + 100 * c.angleDegrees)
  else
    decide (c.maxSourceBrightnessFL > 1000 * c.minFieldBrightnessFL)

/-- True if the light is prohibited: in view of a highway, not a railroad, and its brilliance exceeds the limit in P04 (source more than 1,000 times the minimum field brightness; or, when the minimum field brightness is 10 foot-lamberts or less, source above 500 + 100 x angle in degrees) (P01 to P05). Does NOT cover penalties. -/
-- P01: "No person shall place or maintain or display, upon or in view of any highway, any light of any color of such brilliance as to impair the vision of drivers upon the highway."
-- P02: "A light source shall be considered vision impairing when its brilliance exceeds the values listed below."
-- P05: "The provisions of this section shall not apply to railroads as defined in Section 229 of the Public Utilities Code."
def lightIsProhibited (c : Case) : Bool :=
  c.inViewOfHighway && !c.isRailroad && brillianceExceeds c

#guard lightIsProhibited { maxSourceBrightnessFL := 1001, minFieldBrightnessFL := 11 } == false
#guard lightIsProhibited { maxSourceBrightnessFL := 11000, minFieldBrightnessFL := 11 } == false
#guard lightIsProhibited { maxSourceBrightnessFL := 11001, minFieldBrightnessFL := 11 } == true
#guard lightIsProhibited { maxSourceBrightnessFL := 500, minFieldBrightnessFL := 10, angleDegrees := 0 } == false
#guard lightIsProhibited { maxSourceBrightnessFL := 501, minFieldBrightnessFL := 10, angleDegrees := 0 } == true
#guard lightIsProhibited { maxSourceBrightnessFL := 1500, minFieldBrightnessFL := 5, angleDegrees := 10 } == false
#guard lightIsProhibited { maxSourceBrightnessFL := 1501, minFieldBrightnessFL := 5, angleDegrees := 10 } == true
#guard lightIsProhibited { maxSourceBrightnessFL := 1, minFieldBrightnessFL := 0, angleDegrees := 0 } == false
#guard lightIsProhibited { maxSourceBrightnessFL := 20000, minFieldBrightnessFL := 5, isRailroad := true } == false
#guard lightIsProhibited { inViewOfHighway := false, maxSourceBrightnessFL := 20000, minFieldBrightnessFL := 5 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- min 20, source 20000 (P02 P04): exactly 1000 times is not more than
#guard (lightIsProhibited {minFieldBrightnessFL := 20, maxSourceBrightnessFL := 20000} == false)

-- min 20, source 20001 (P02 P04): more than 1000 times
#guard (lightIsProhibited {minFieldBrightnessFL := 20, maxSourceBrightnessFL := 20001} == true)

-- min 20, source 19999 (P02 P04): under 1000 times
#guard (lightIsProhibited {minFieldBrightnessFL := 20, maxSourceBrightnessFL := 19999} == false)

-- min 11, source 11001 (P02 P04): more than 1000 x 11
#guard (lightIsProhibited {minFieldBrightnessFL := 11, maxSourceBrightnessFL := 11001} == true)

-- min 11, source 11000 (P02 P04): exactly 1000 x 11
#guard (lightIsProhibited {minFieldBrightnessFL := 11, maxSourceBrightnessFL := 11000} == false)

-- min 11, source 600, angle 0 (P02 P04): min above 10 so 500+100 angle rule does not apply; 600 under 11000
#guard (lightIsProhibited {minFieldBrightnessFL := 11, maxSourceBrightnessFL := 600, angleDegrees := 0} == false)

-- min 10, angle 0, source 501 (P02 P04): exceeds 500 + 0
#guard (lightIsProhibited {minFieldBrightnessFL := 10, maxSourceBrightnessFL := 501, angleDegrees := 0} == true)

-- min 10, angle 0, source 500 (P02 P04): 500 does not exceed 500, and under 10000
#guard (lightIsProhibited {minFieldBrightnessFL := 10, maxSourceBrightnessFL := 500, angleDegrees := 0} == false)

-- min 10, angle 0, source 499 (P02 P04): under both limits
#guard (lightIsProhibited {minFieldBrightnessFL := 10, maxSourceBrightnessFL := 499, angleDegrees := 0} == false)

-- min 10, angle 5, source 1001 (P02 P04): 500 + 100x5 = 1000, exceeded
#guard (lightIsProhibited {minFieldBrightnessFL := 10, maxSourceBrightnessFL := 1001, angleDegrees := 5} == true)

-- min 10, angle 5, source 1000 (P02 P04): equals 1000, not exceeding; under 10000
#guard (lightIsProhibited {minFieldBrightnessFL := 10, maxSourceBrightnessFL := 1000, angleDegrees := 5} == false)

-- min 5, angle 3, source 801 (P02 P04): 500+300 = 800 exceeded; under 5000 but low-light rule applies
#guard (lightIsProhibited {minFieldBrightnessFL := 5, maxSourceBrightnessFL := 801, angleDegrees := 3} == true)

-- min 5, angle 3, source 800 (P02 P04): 800 not exceeding 800, under 5000
#guard (lightIsProhibited {minFieldBrightnessFL := 5, maxSourceBrightnessFL := 800, angleDegrees := 3} == false)

-- min 10, angle 100, source 10501 (P02 P04): exceeds 500+10000 and 10000
#guard (lightIsProhibited {minFieldBrightnessFL := 10, maxSourceBrightnessFL := 10501, angleDegrees := 100} == true)

-- railroad bright light (P05): section does not apply to railroads
#guard (lightIsProhibited {isRailroad := true, minFieldBrightnessFL := 20, maxSourceBrightnessFL := 100000} == false)

-- not in view of highway (P01): only lights upon or in view of a highway
#guard (lightIsProhibited {inViewOfHighway := false, minFieldBrightnessFL := 20, maxSourceBrightnessFL := 100000} == false)

-- railroad low-light case (P04 P05): railroad exempt
#guard (lightIsProhibited {isRailroad := true, minFieldBrightnessFL := 10, maxSourceBrightnessFL := 5000, angleDegrees := 0} == false)

end CaliforniaLaw.VEH.S21466_5
