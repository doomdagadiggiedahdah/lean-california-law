/-!
# Civil Code § 1656

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** All things that in law or usage are considered as incidental to a contract, or as necessary to carry it into effect, are implied therefrom, unless some of them are expressly mentioned therein, when all other things of the same class are deemed to be excluded.
-/

/-!
## Choices made where the text is open

- "in law or usage" may attach only to "incidental" or to both "incidental" and "necessary". I treat incidental-in-law-or-usage OR necessary as enough, as the header's fields suggest.
- What counts as "the same class" is for a court. The header gives one yes/no field and I use it.
- A thing that is itself expressly mentioned is treated as not implied. This follows the header note, not the section's words.
- What impliedInContract should return when the thing itself is expressly mentioned: it is then an express term, not an implied one, and the section does not say; left out.
-/

/-!
## Points a checker marked as unclear or missing

- The code returns 'not implied' for a thing that is itself expressly mentioned. Such a thing is an express term rather than an implied one, so it is still part of the contract. The documented meaning of impliedInContract makes this a fair reading.
- Whether two things are 'of the same class' is a single Bool given as input. The code cannot work it out.
-/

namespace CaliforniaLaw.CIV.S1656

/-- Facts about one thing possibly implied in a contract. -/
structure Case where
  /-- In law or usage the thing is considered incidental to the contract (P01). -/
  incidentalInLawOrUsage : Bool := false
  /-- The thing is necessary to carry the contract into effect (P01). -/
  necessaryToCarryIntoEffect : Bool := false
  /-- The thing itself is expressly mentioned in the contract (P01). -/
  expresslyMentioned : Bool := false
  /-- Some other thing of the same class is expressly mentioned in the contract (P01). -/
  otherSameClassExpresslyMentioned : Bool := false
  deriving DecidableEq, Repr

/-- True when the thing is implied in the contract (P01). Things of the same class as an expressly mentioned
thing are excluded. Does NOT cover things that are expressly stated (those are terms, not implications). -/
/- "All things that in law or usage are considered as incidental to a contract, or as necessary to carry it into
   effect, are implied therefrom, unless some of them are expressly mentioned therein, when all other things of the
   same class are deemed to be excluded."
   Read: incidental OR necessary; and not implied if it is itself expressly mentioned, or another of its class is. -/
def impliedInContract (c : Case) : Bool :=
  (c.incidentalInLawOrUsage || c.necessaryToCarryIntoEffect)
  && !c.expresslyMentioned && !c.otherSameClassExpresslyMentioned

#guard impliedInContract {} == false
#guard impliedInContract { incidentalInLawOrUsage := true } == true
#guard impliedInContract { necessaryToCarryIntoEffect := true } == true
#guard impliedInContract { incidentalInLawOrUsage := true, necessaryToCarryIntoEffect := true } == true
#guard impliedInContract { incidentalInLawOrUsage := true, expresslyMentioned := true } == false
#guard impliedInContract { necessaryToCarryIntoEffect := true, otherSameClassExpresslyMentioned := true } == false
#guard impliedInContract { incidentalInLawOrUsage := true, expresslyMentioned := true, otherSameClassExpresslyMentioned := true } == false
#guard impliedInContract { expresslyMentioned := true } == false
#guard impliedInContract { otherSameClassExpresslyMentioned := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- incidental only (P01): incidental things are implied
#guard (impliedInContract {incidentalInLawOrUsage := true} == true)

-- necessary only (P01): necessary things are implied
#guard (impliedInContract {necessaryToCarryIntoEffect := true} == true)

-- incidental and necessary (P01): either suffices
#guard (impliedInContract {incidentalInLawOrUsage := true, necessaryToCarryIntoEffect := true} == true)

-- neither (P01): not incidental nor necessary
#guard (impliedInContract {incidentalInLawOrUsage := false, necessaryToCarryIntoEffect := false} == false)

-- incidental, same class mentioned (P01): other things of the same class are excluded
#guard (impliedInContract {incidentalInLawOrUsage := true, otherSameClassExpresslyMentioned := true} == false)

-- necessary, same class mentioned (P01): excluded by express mention of class
#guard (impliedInContract {necessaryToCarryIntoEffect := true, otherSameClassExpresslyMentioned := true} == false)

-- both, same class mentioned (P01): exclusion overrides
#guard (impliedInContract {incidentalInLawOrUsage := true, necessaryToCarryIntoEffect := true, otherSameClassExpresslyMentioned := true} == false)

-- neither, same class mentioned (P01): nothing to imply
#guard (impliedInContract {otherSameClassExpresslyMentioned := true} == false)

-- all defaults (P01): nothing present
#guard (impliedInContract {} == false)

-- incidental, nothing mentioned (explicit) (P01): incidental and no express mention
#guard (impliedInContract {incidentalInLawOrUsage := true, necessaryToCarryIntoEffect := false, expresslyMentioned := false, otherSameClassExpresslyMentioned := false} == true)

-- necessary, nothing mentioned (explicit) (P01): necessary and no express mention
#guard (impliedInContract {incidentalInLawOrUsage := false, necessaryToCarryIntoEffect := true, expresslyMentioned := false, otherSameClassExpresslyMentioned := false} == true)

-- neither, nothing mentioned (explicit) (P01): not incidental or necessary
#guard (impliedInContract {incidentalInLawOrUsage := false, necessaryToCarryIntoEffect := false, expresslyMentioned := false, otherSameClassExpresslyMentioned := false} == false)

end CaliforniaLaw.CIV.S1656
