/-!
# Code of Civil Procedure § 488.040

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) If the levying officer is required by any provision of this title to serve any writ, order, notice, or other paper on any person, the plaintiff shall include in the instructions to the levying officer the correct name and address of the person.

**P02** The plaintiff shall use reasonable diligence to ascertain the correct name and address of the person.

**P03** (b) Unless the levying officer has actual knowledge that the name or address included in the instructions is incorrect, the levying officer shall rely on the instructions in serving the writ, order, notice, or other
paper on the person.
-/

/-!
## Choices made where the text is open

- If service is not required, is the plaintiff's duty met (1) or not applicable? I return 1 (no duty unmet).
- Must the officer rely when the instructions contain no name or address at all? I return 0 (nothing to rely on).
- When the levying officer is not required to serve anything (serviceRequired false): whether the plaintiff is treated as having complied (no duty) or not, and whether the officer "must rely".
- Whether the officer must rely when the instructions include no name and address at all.
-/

/-!
## Points a checker marked as unclear or missing

- P03 - officerMustRely is 0 when the instructions contain no name and address. There is nothing to rely on in that case, so this is a fair reading.
- P01/P02 - plaintiffComplied requires both that the name and address are correct and that the plaintiff used reasonable diligence. That matches the text, which states two separate duties.
-/

namespace CaliforniaLaw.CCP.S488_040

/-- Facts about instructions to a levying officer. -/
structure Case where
  /-- P01: the levying officer is required by this title to serve a writ, order, notice, or other paper on a person. -/
  serviceRequired : Bool := true
  /-- P01: the plaintiff's instructions include a name and address for the person. -/
  instructionsIncludeNameAndAddress : Bool := false
  /-- P01: the name and address in the instructions are correct. -/
  nameAndAddressCorrect : Bool := false
  /-- P02: the plaintiff used reasonable diligence to ascertain the correct name and address. -/
  plaintiffUsedReasonableDiligence : Bool := false
  /-- P03: the levying officer has actual knowledge that the name or address in the instructions is incorrect. -/
  officerKnowsIncorrect : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the plaintiff has met the duty to include the correct name and address and use reasonable diligence; 0 if not. -/
/- P01: "If the levying officer is required ... to serve any writ, order, notice, or other paper on any person,
   the plaintiff shall include in the instructions to the levying officer the correct name and address of the person."
   P02: "The plaintiff shall use reasonable diligence to ascertain the correct name and address of the person."
   Reading: the duty only arises when service is required; if it is not required there is no unmet duty, so 1. -/
def plaintiffComplied (c : Case) : Nat :=
  if !c.serviceRequired then 1
  else if c.instructionsIncludeNameAndAddress && c.nameAndAddressCorrect && c.plaintiffUsedReasonableDiligence then 1
  else 0

/-- 1 if the levying officer must rely on the instructions' name and address in serving; 0 if not. -/
/- P03: "Unless the levying officer has actual knowledge that the name or address included in the instructions is
   incorrect, the levying officer shall rely on the instructions in serving the writ, order, notice, or other paper."
   The "unless" attaches to the duty to rely. Correctness of the instructions is not required. -/
def officerMustRely (c : Case) : Nat :=
  if c.serviceRequired && c.instructionsIncludeNameAndAddress && !c.officerKnowsIncorrect then 1 else 0

#guard plaintiffComplied { instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := true, plaintiffUsedReasonableDiligence := true } == 1
#guard plaintiffComplied { instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := true, plaintiffUsedReasonableDiligence := false } == 0
#guard plaintiffComplied { instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := false, plaintiffUsedReasonableDiligence := true } == 0
#guard plaintiffComplied { instructionsIncludeNameAndAddress := false, nameAndAddressCorrect := true, plaintiffUsedReasonableDiligence := true } == 0
#guard plaintiffComplied { serviceRequired := false } == 1
#guard officerMustRely { instructionsIncludeNameAndAddress := true } == 1
#guard officerMustRely { instructionsIncludeNameAndAddress := true, officerKnowsIncorrect := true } == 0
#guard officerMustRely { instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := false } == 1
#guard officerMustRely { instructionsIncludeNameAndAddress := false } == 0
#guard officerMustRely { serviceRequired := false, instructionsIncludeNameAndAddress := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff did everything (P01 P02): correct name/address included with diligence
#guard (plaintiffComplied {instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := true, plaintiffUsedReasonableDiligence := true} == 1)

-- plaintiff default (P01): nothing included
#guard (plaintiffComplied {} == 0)

-- no diligence though correct (P02): must use reasonable diligence
#guard (plaintiffComplied {instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := true} == 0)

-- diligent but incorrect (P01): must include the correct name and address
#guard (plaintiffComplied {instructionsIncludeNameAndAddress := true, plaintiffUsedReasonableDiligence := true} == 0)

-- included only (P01 P02): incorrect and no diligence
#guard (plaintiffComplied {instructionsIncludeNameAndAddress := true} == 0)

-- diligent but nothing included (P01): must include name and address
#guard (plaintiffComplied {plaintiffUsedReasonableDiligence := true} == 0)

-- officer relies, correct (P03): no actual knowledge of error
#guard (officerMustRely {instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := true, plaintiffUsedReasonableDiligence := true} == 1)

-- officer relies, incorrect but unknown (P03): rely unless actual knowledge
#guard (officerMustRely {instructionsIncludeNameAndAddress := true} == 1)

-- officer relies even without plaintiff diligence (P02 P03): only officer's actual knowledge matters
#guard (officerMustRely {instructionsIncludeNameAndAddress := true, nameAndAddressCorrect := true} == 1)

-- officer knows incorrect (P03): actual knowledge exception
#guard (officerMustRely {instructionsIncludeNameAndAddress := true, officerKnowsIncorrect := true} == 0)

-- officer knows incorrect, plaintiff diligent (P03): actual knowledge exception
#guard (officerMustRely {instructionsIncludeNameAndAddress := true, plaintiffUsedReasonableDiligence := true, officerKnowsIncorrect := true} == 0)

-- both functions, wrong address unknown to officer (P01 P03): plaintiff failed duty but officer still relies
#guard (plaintiffComplied {instructionsIncludeNameAndAddress := true, plaintiffUsedReasonableDiligence := true} == 0 && officerMustRely {instructionsIncludeNameAndAddress := true, plaintiffUsedReasonableDiligence := true} == 1)

end CaliforniaLaw.CCP.S488_040
