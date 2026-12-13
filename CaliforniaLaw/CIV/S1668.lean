/-!
# Civil Code § 1668

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** All contracts which have for their object, directly or indirectly, to exempt any one from responsibility for his own fraud, or willful injury to the person or property of another, or violation of law, whether willful or negligent, are against the policy of the law.
-/

/-!
## Choices made where the text is open

- Does "willful" modify only "injury" (my reading) or also "fraud"? Fraud is treated as covered either way. Does "negligent" violation of law cover any statute, or only some? I treated any violation as covered.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies 'his own' to violation of law too. The words allow this, and it is the natural reading.
- A contract exempting someone from merely negligent injury that is not a violation of law cannot be entered as a distinct fact. This does not change the answer, because such a contract is outside P01 and the default gives 0.
-/

namespace CaliforniaLaw.CIV.S1668

/-- A contract examined for exculpatory purpose (P01). -/
structure Case where
  /-- True if the contract's object, directly or indirectly, is to exempt someone from
responsibility for his own fraud (P01). -/
  exemptsOwnFraud : Bool := false
  /-- True if its object is to exempt someone from responsibility for his own willful injury
to the person or property of another (P01). -/
  exemptsOwnWillfulInjury : Bool := false
  /-- True if its object is to exempt someone from responsibility for his own violation of
law, whether willful or negligent (P01). -/
  exemptsOwnViolationOfLaw : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the contract is against the policy of the law under this section, else 0.
Does NOT cover other grounds of invalidity or remedies. -/
-- "All contracts which have for their object, directly or indirectly, to exempt any one from
-- responsibility for his own fraud, or willful injury to the person or property of another,
-- or violation of law, whether willful or negligent, are against the policy of the law."
-- Reading: "willful" qualifies only injury; "whether willful or negligent" qualifies violation
-- of law. Any one of the three objects suffices.
def againstPolicyOfLaw (c : Case) : Nat :=
  if c.exemptsOwnFraud || c.exemptsOwnWillfulInjury || c.exemptsOwnViolationOfLaw then 1 else 0

#guard againstPolicyOfLaw {} == 0
#guard againstPolicyOfLaw { exemptsOwnFraud := true } == 1
#guard againstPolicyOfLaw { exemptsOwnWillfulInjury := true } == 1
#guard againstPolicyOfLaw { exemptsOwnViolationOfLaw := true } == 1
#guard againstPolicyOfLaw { exemptsOwnFraud := true, exemptsOwnWillfulInjury := true, exemptsOwnViolationOfLaw := true } == 1
#guard againstPolicyOfLaw { exemptsOwnFraud := false, exemptsOwnWillfulInjury := true } == 1
#guard againstPolicyOfLaw { exemptsOwnFraud := false, exemptsOwnWillfulInjury := false, exemptsOwnViolationOfLaw := false } == 0
#guard againstPolicyOfLaw { exemptsOwnFraud := true, exemptsOwnViolationOfLaw := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exculpatory object (P01): none of the listed objects
#guard (againstPolicyOfLaw {} == 0)

-- exempts own fraud (P01): exempt from own fraud
#guard (againstPolicyOfLaw {exemptsOwnFraud := true} == 1)

-- exempts willful injury (P01): willful injury to person or property
#guard (againstPolicyOfLaw {exemptsOwnWillfulInjury := true} == 1)

-- exempts violation of law (P01): violation of law, willful or negligent
#guard (againstPolicyOfLaw {exemptsOwnViolationOfLaw := true} == 1)

-- fraud and injury (P01): any listed object
#guard (againstPolicyOfLaw {exemptsOwnFraud := true, exemptsOwnWillfulInjury := true} == 1)

-- fraud and violation (P01): any listed object
#guard (againstPolicyOfLaw {exemptsOwnFraud := true, exemptsOwnViolationOfLaw := true} == 1)

-- injury and violation (P01): any listed object
#guard (againstPolicyOfLaw {exemptsOwnWillfulInjury := true, exemptsOwnViolationOfLaw := true} == 1)

-- all three (P01): any listed object
#guard (againstPolicyOfLaw {exemptsOwnFraud := true, exemptsOwnWillfulInjury := true, exemptsOwnViolationOfLaw := true} == 1)

-- explicit all false (P01): none of the listed objects
#guard (againstPolicyOfLaw {exemptsOwnFraud := false, exemptsOwnWillfulInjury := false, exemptsOwnViolationOfLaw := false} == 0)

-- fraud only explicit (P01): fraud alone suffices
#guard (againstPolicyOfLaw {exemptsOwnFraud := true, exemptsOwnWillfulInjury := false, exemptsOwnViolationOfLaw := false} == 1)

-- injury only explicit (P01): willful injury alone suffices
#guard (againstPolicyOfLaw {exemptsOwnFraud := false, exemptsOwnWillfulInjury := true, exemptsOwnViolationOfLaw := false} == 1)

-- violation only explicit (P01): violation of law alone suffices
#guard (againstPolicyOfLaw {exemptsOwnFraud := false, exemptsOwnWillfulInjury := false, exemptsOwnViolationOfLaw := true} == 1)

end CaliforniaLaw.CIV.S1668
