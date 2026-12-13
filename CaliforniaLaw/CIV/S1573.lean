/-!
# Civil Code § 1573

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Constructive fraud consists:
1.

**P02** In any breach of duty which, without an actually fraudulent intent, gains an advantage to the person in fault, or any one claiming under him, by misleading another to his prejudice, or to the prejudice of any one claiming under him; or,
2.

**P03** In any such act or omission as the law specially declares to be fraudulent, without respect to actual fraud.
-/

/-!
## Choices made where the text is open

- Kind 1 is read as needing all of: breach, no actual fraudulent intent, advantage gained, and another misled to prejudice (advantage gained "by misleading"). Confirm that misleading is required and not just an advantage.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'without an actually fraudulent intent' is coded as a requirement, so a breach with proved actual intent is not constructive fraud under limb 1. Read the other way, it only says intent is not needed. The code's reading is fair, and actual fraud would be covered elsewhere anyway.
-/

namespace CaliforniaLaw.CIV.S1573

/-- Facts about one act or omission possibly constituting constructive fraud (Civil Code 1573). -/
structure Case where
  /-- There was a breach of duty (P02). -/
  breachOfDuty : Bool := false
  /-- The breach was done with actually fraudulent intent (P02 requires "without an actually fraudulent intent" for the first kind). -/
  actuallyFraudulentIntent : Bool := false
  /-- The breach gained an advantage to the person in fault, or to anyone claiming under that person (P02). -/
  gainsAdvantageToPersonInFault : Bool := false
  /-- The breach misled another person (or one claiming under them) to their prejudice (P02). -/
  misledAnotherToPrejudice : Bool := false
  /-- The act or omission is one that the law specially declares to be fraudulent, without respect to actual fraud. Decided by other law; one yes/no field (P03). -/
  lawSpeciallyDeclaresFraudulent : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act or omission is constructive fraud under either kind in this section (P01-P03). Does NOT cover remedies or actual fraud. -/
/- P01: "Constructive fraud consists:"
   P02: "In any breach of duty which, without an actually fraudulent intent, gains an advantage to the person in fault,
   or any one claiming under him, by misleading another to his prejudice, or to the prejudice of any one claiming under him; or,"
   P03: "In any such act or omission as the law specially declares to be fraudulent, without respect to actual fraud."
   Reading: kind 1 needs all four of breach, no actual fraudulent intent, advantage gained, and another misled to prejudice
   (the advantage is gained "by misleading"). The two kinds are alternatives ("or"). -/
def isConstructiveFraud (c : Case) : Bool :=
  (c.breachOfDuty && !c.actuallyFraudulentIntent && c.gainsAdvantageToPersonInFault && c.misledAnotherToPrejudice)
    || c.lawSpeciallyDeclaresFraudulent

#guard isConstructiveFraud {} == false
#guard isConstructiveFraud { breachOfDuty := true, gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true } == true
#guard isConstructiveFraud { breachOfDuty := true, actuallyFraudulentIntent := true, gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true } == false
#guard isConstructiveFraud { gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true } == false
#guard isConstructiveFraud { breachOfDuty := true, misledAnotherToPrejudice := true } == false
#guard isConstructiveFraud { breachOfDuty := true, gainsAdvantageToPersonInFault := true } == false
#guard isConstructiveFraud { lawSpeciallyDeclaresFraudulent := true } == true
#guard isConstructiveFraud { lawSpeciallyDeclaresFraudulent := true, actuallyFraudulentIntent := true } == true
#guard isConstructiveFraud { breachOfDuty := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all P02 elements, no fraudulent intent (P01 P02): breach without actual intent gaining advantage by misleading another
#guard (isConstructiveFraud { breachOfDuty := true, gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true } == true)

-- P02 elements but actual fraudulent intent (P02): P02 requires without an actually fraudulent intent
#guard (isConstructiveFraud { breachOfDuty := true, actuallyFraudulentIntent := true, gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true } == false)

-- no breach of duty (P02): P02 needs a breach of duty
#guard (isConstructiveFraud { gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true } == false)

-- no advantage gained (P02): P02 needs advantage to person in fault
#guard (isConstructiveFraud { breachOfDuty := true, misledAnotherToPrejudice := true } == false)

-- no misleading to prejudice (P02): advantage must be gained by misleading another to prejudice
#guard (isConstructiveFraud { breachOfDuty := true, gainsAdvantageToPersonInFault := true } == false)

-- nothing (P01): neither kind
#guard (isConstructiveFraud {} == false)

-- law specially declares fraudulent only (P03): second kind
#guard (isConstructiveFraud { lawSpeciallyDeclaresFraudulent := true } == true)

-- law declares + actual intent (P03): without respect to actual fraud
#guard (isConstructiveFraud { lawSpeciallyDeclaresFraudulent := true, actuallyFraudulentIntent := true } == true)

-- everything true (P02 P03): P03 applies regardless of intent
#guard (isConstructiveFraud { breachOfDuty := true, actuallyFraudulentIntent := true, gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true, lawSpeciallyDeclaresFraudulent := true } == true)

-- both kinds met (P02 P03): either kind suffices
#guard (isConstructiveFraud { breachOfDuty := true, gainsAdvantageToPersonInFault := true, misledAnotherToPrejudice := true, lawSpeciallyDeclaresFraudulent := true } == true)

-- misled only (P02): missing breach and advantage
#guard (isConstructiveFraud { misledAnotherToPrejudice := true } == false)

-- intent only (P02): no elements
#guard (isConstructiveFraud { actuallyFraudulentIntent := true } == false)

-- breach only (P02): missing advantage and misleading
#guard (isConstructiveFraud { breachOfDuty := true } == false)

end CaliforniaLaw.CIV.S1573
