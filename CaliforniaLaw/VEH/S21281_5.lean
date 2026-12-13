/-!
# Vehicle Code § 21281.5

Status: **passed**

## The law

Stats. 2007, Ch. 106, Sec. 5 (AB 470, 2007-08 session). In force from 2008-01-01.

**P01** (a) A person shall not operate an EPAMD on a sidewalk, bike path, pathway, trail, bike lane, street, road, or highway at a speed greater than is reasonable and prudent having due regard for weather, visibility, pedestrians, and other conveyance traffic on, and the surface, width, and condition of, the sidewalk, bike path, pathway, trail, bike lane, street, road, or highway.

**P02** (b) A person shall not operate an EPAMD at a speed that endangers the safety of persons or property.

**P03** (c) A person shall not operate an EPAMD on a sidewalk, bike path, pathway, trail, bike lane, street, road, or highway with willful or wanton disregard for the safety of persons or property.

**P04** (d) A person operating an EPAMD on a sidewalk, bike path, pathway, trail, bike lane, street, road, or highway shall yield the right-of-way to all pedestrians on foot, including persons with disabilities using assistive devices and service animals that are close enough to constitute a hazard.
-/

/-!
## Choices made where the text is open

- Subdivision (b) names no place, while (a), (c) and (d) list places. I applied (b) anywhere, ignoring operatingOnListedPlace. The header describes that flag as covering P01-P04. Should (b) also be limited to the listed places?
-/

/-!
## Points a checker marked as unclear or missing

- (b) names no place, and the code applies it anywhere. That is a fair reading.
- 'close enough to constitute a hazard' is read as qualifying all pedestrians, not only service animals. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21281_5

/-- Facts about one person operating an EPAMD (electric personal assistive mobility device). -/
structure Case where
  /-- The person is operating an EPAMD on a sidewalk, bike path, pathway, trail, bike lane, street, road, or highway (P01-P04). -/
  operatingOnListedPlace : Bool := true
  /-- The speed is greater than is reasonable and prudent having due regard for weather, visibility, pedestrians, other conveyance traffic, and the surface, width, and condition of the place (P01). A single yes/no judgment. -/
  speedExceedsReasonableAndPrudent : Bool := false
  /-- The speed endangers the safety of persons or property (P02). -/
  speedEndangersSafety : Bool := false
  /-- The operation shows willful or wanton disregard for the safety of persons or property (P03). -/
  willfulOrWantonDisregard : Bool := false
  /-- A pedestrian on foot (including a person with a disability using an assistive device, and service animals) is close enough to constitute a hazard (P04). -/
  pedestrianCloseEnoughToBeHazard : Bool := false
  /-- The operator yielded the right-of-way to that pedestrian (P04). -/
  yieldedRightOfWay : Bool := false
  deriving DecidableEq, Repr

/-- True if the operator violates any subdivision (a) to (d) of this section. Does NOT cover penalties or other vehicle rules. -/
/- (a) "A person shall not operate an EPAMD on a sidewalk, bike path, ... at a speed greater than is
   reasonable and prudent ..." (listed places only)
   (b) "A person shall not operate an EPAMD at a speed that endangers the safety of persons or
   property." (no place named; reading chosen: applies anywhere)
   (c) "... on a sidewalk, bike path, ... with willful or wanton disregard for the safety of persons
   or property." (listed places)
   (d) "A person operating an EPAMD on a sidewalk, ... shall yield the right-of-way to all pedestrians
   on foot ... that are close enough to constitute a hazard." (listed places)
   A violation of any one is a violation of the section. -/
def violatesSection (c : Case) : Bool :=
  (c.operatingOnListedPlace
      && (c.speedExceedsReasonableAndPrudent || c.willfulOrWantonDisregard
          || (c.pedestrianCloseEnoughToBeHazard && !c.yieldedRightOfWay)))
    || c.speedEndangersSafety

#guard !violatesSection {}
#guard violatesSection { speedExceedsReasonableAndPrudent := true }
#guard !violatesSection { speedExceedsReasonableAndPrudent := true, operatingOnListedPlace := false }
#guard violatesSection { speedEndangersSafety := true }
#guard violatesSection { speedEndangersSafety := true, operatingOnListedPlace := false }
#guard violatesSection { willfulOrWantonDisregard := true }
#guard !violatesSection { willfulOrWantonDisregard := true, operatingOnListedPlace := false }
#guard violatesSection { pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := false }
#guard !violatesSection { pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := true }
#guard !violatesSection { pedestrianCloseEnoughToBeHazard := false, yieldedRightOfWay := false }
#guard !violatesSection { pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := false, operatingOnListedPlace := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01 P02 P03 P04): no violation
#guard (violatesSection {} == false)

-- unreasonable speed on street (P01): (a)
#guard (violatesSection { speedExceedsReasonableAndPrudent := true } == true)

-- unreasonable speed off listed place (P01): (a) limited to listed places
#guard (violatesSection { operatingOnListedPlace := false, speedExceedsReasonableAndPrudent := true } == false)

-- endangering speed (P02): (b)
#guard (violatesSection { speedEndangersSafety := true } == true)

-- endangering speed off listed place (P02): (b) has no place limit
#guard (violatesSection { operatingOnListedPlace := false, speedEndangersSafety := true } == true)

-- willful disregard (P03): (c)
#guard (violatesSection { willfulOrWantonDisregard := true } == true)

-- willful disregard off listed place (P03): (c) limited to listed places
#guard (violatesSection { operatingOnListedPlace := false, willfulOrWantonDisregard := true } == false)

-- failed to yield to close pedestrian (P04): (d)
#guard (violatesSection { pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := false } == true)

-- yielded to close pedestrian (P04): yielded
#guard (violatesSection { pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := true } == false)

-- no hazard pedestrian, not yielded (P04): no duty
#guard (violatesSection { pedestrianCloseEnoughToBeHazard := false, yieldedRightOfWay := false } == false)

-- failed to yield off listed place (P04): (d) limited to listed places
#guard (violatesSection { operatingOnListedPlace := false, pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := false } == false)

-- yielded but speed unreasonable (P01 P04): (a) still violated
#guard (violatesSection { speedExceedsReasonableAndPrudent := true, pedestrianCloseEnoughToBeHazard := true, yieldedRightOfWay := true } == true)

-- off place, all but endangering (P01 P03 P04): (a),(c),(d) require listed place
#guard (violatesSection { operatingOnListedPlace := false, speedExceedsReasonableAndPrudent := true, willfulOrWantonDisregard := true, pedestrianCloseEnoughToBeHazard := true } == false)

-- everything (P01 P02 P03 P04): multiple violations
#guard (violatesSection { speedExceedsReasonableAndPrudent := true, speedEndangersSafety := true, willfulOrWantonDisregard := true, pedestrianCloseEnoughToBeHazard := true } == true)

end CaliforniaLaw.VEH.S21281_5
