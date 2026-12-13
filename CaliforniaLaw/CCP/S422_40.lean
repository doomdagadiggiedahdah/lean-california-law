/-!
# Code of Civil Procedure § 422.40

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** In the complaint, the title of the action shall include the names of all the parties; but, except as otherwise provided by statute or rule of the Judicial Council, in other pleadings it is sufficient to state the name of the first party on each side with an appropriate indication of other parties.
-/

/-!
## Choices made where the text is open

- Does "except as otherwise provided by statute or rule" also modify the complaint requirement, or only the shortcut for other pleadings? I applied it only to the shortcut.
- When another statute or rule applies, what does it require? The header has no field, so I only denied the shortcut and left naming all parties as sufficient.
- Is naming all parties in a non-complaint pleading acceptable? I assumed yes, as it exceeds the minimum.
- A non-complaint pleading where a statute or Judicial Council rule provides otherwise: the section does not say what that rule requires, so sufficiency cannot be decided.
- A complaint where `otherwiseProvided` is true but not all parties are named: the exception is written into the other-pleadings clause only, but whether a statute could also relax the complaint rule is not stated.
- A non-complaint pleading naming all parties but without `namesFirstPartyEachSide`/`indicatesOthers` set: naming everyone arguably goes beyond the minimum, but the section states only the short form as "sufficient" for other pleadings.
-/

/-!
## Points a checker marked as unclear or missing

- when a side has only one party, the shortcut in other pleadings still requires indicatesOthers. The caller can treat naming the single party as namesAllParties, so the answer is still reachable.
- when a statute or Judicial Council rule 'otherwise provides' for another pleading, the code makes the first-party shortcut unavailable and requires all names. The other rule might be more lenient, but the facts cannot express what it says, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S422_40

/-- A pleading and how its title names parties (P01). -/
structure Case where
  /-- The pleading is the complaint (true) or another pleading (false) (P01). -/
  isComplaint : Bool := true
  /-- A statute or Judicial Council rule provides otherwise for this pleading's title (P01). -/
  otherwiseProvided : Bool := false
  /-- The title includes the names of all parties (P01). -/
  namesAllParties : Bool := false
  /-- The title states the name of the first party on each side (P01). -/
  namesFirstPartyEachSide : Bool := false
  /-- The title has an appropriate indication of the other parties (P01). -/
  indicatesOthers : Bool := false
  deriving DecidableEq, Repr

/-- True if the title of the pleading is sufficient under this section (P01). Does not cover other pleading requirements. -/
-- "In the complaint, the title of the action shall include the names of all the parties;
-- but, except as otherwise provided by statute or rule of the Judicial Council, in other
-- pleadings it is sufficient to state the name of the first party on each side with an
-- appropriate indication of other parties."
-- Reading: the "except" attaches to the shortcut for other pleadings only. Naming all
-- parties is always sufficient. If otherwise provided, the shortcut is unavailable.
def titleSufficient (c : Case) : Bool :=
  c.namesAllParties ||
  (!c.isComplaint && !c.otherwiseProvided && c.namesFirstPartyEachSide && c.indicatesOthers)

#guard titleSufficient { isComplaint := true, namesAllParties := true } == true
#guard titleSufficient { isComplaint := true, namesFirstPartyEachSide := true, indicatesOthers := true } == false
#guard titleSufficient { isComplaint := false, namesFirstPartyEachSide := true, indicatesOthers := true } == true
#guard titleSufficient { isComplaint := false, namesFirstPartyEachSide := true, indicatesOthers := false } == false
#guard titleSufficient { isComplaint := false, namesFirstPartyEachSide := false, indicatesOthers := true } == false
#guard titleSufficient { isComplaint := false, otherwiseProvided := true, namesFirstPartyEachSide := true, indicatesOthers := true } == false
#guard titleSufficient { isComplaint := false, namesAllParties := true } == true
#guard titleSufficient { isComplaint := false, otherwiseProvided := true, namesAllParties := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complaint names all parties (P01): complaint title shall include all parties' names
#guard (titleSufficient {isComplaint := true, namesAllParties := true} == true)

-- complaint names all plus first and indication (P01): all names included
#guard (titleSufficient {isComplaint := true, namesAllParties := true, namesFirstPartyEachSide := true, indicatesOthers := true} == true)

-- complaint names all plus indication (P01): all names included
#guard (titleSufficient {isComplaint := true, namesAllParties := true, indicatesOthers := true} == true)

-- complaint short form only (P01): short form allowed only in other pleadings
#guard (titleSufficient {isComplaint := true, namesFirstPartyEachSide := true, indicatesOthers := true} == false)

-- complaint first party only (P01): not all parties named
#guard (titleSufficient {isComplaint := true, namesFirstPartyEachSide := true} == false)

-- complaint indication only (P01): not all parties named
#guard (titleSufficient {isComplaint := true, indicatesOthers := true} == false)

-- complaint nothing (P01): not all parties named
#guard (titleSufficient {isComplaint := true} == false)

-- other pleading short form (P01): first party on each side plus indication is sufficient
#guard (titleSufficient {isComplaint := false, namesFirstPartyEachSide := true, indicatesOthers := true} == true)

-- other pleading first party without indication (P01): indication of other parties also needed
#guard (titleSufficient {isComplaint := false, namesFirstPartyEachSide := true} == false)

-- other pleading indication without first party (P01): first party on each side needed
#guard (titleSufficient {isComplaint := false, indicatesOthers := true} == false)

-- other pleading nothing (P01): neither all names nor short form
#guard (titleSufficient {isComplaint := false} == false)

-- other pleading everything (P01): short form present, so sufficient
#guard (titleSufficient {isComplaint := false, namesAllParties := true, namesFirstPartyEachSide := true, indicatesOthers := true} == true)

end CaliforniaLaw.CCP.S422_40
