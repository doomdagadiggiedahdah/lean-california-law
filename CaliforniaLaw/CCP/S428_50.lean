/-!
# Code of Civil Procedure § 428.50

Status: **passed**

## The law

Stats. 1983, Ch. 176, Sec. 1. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** (a) A party shall file a cross-complaint against any of the parties who filed the complaint or cross-complaint against him or her before or at the same time as the answer to the complaint or cross-complaint.

**P02** (b) Any other cross-complaint may be filed at any time before the court has set a date for trial.

**P03** (c) A party shall obtain leave of court to file any cross-complaint except one filed within the time specified in subdivision (a) or (b).

**P04** Leave may be granted in the interest of justice at any time
during the course of the action.
-/

/-!
## Choices made where the text is open

- Does the (b) time limit (before a trial date is set) also cover a late cross-complaint against a party who filed against the filer? I read (b) as covering only "other" cross-complaints, so a late (a)-type one needs leave even if no trial date is set.
- P04: whether leave is granted (interest of justice, at any time during the action) is for the court and is not modelled.
- "Before or at the same time as the answer" is taken as the header field filedByTimeOfAnswer; no field for when no answer is required.
- A cross-complaint against a party who filed against us, filed after the answer but before a trial date is set: whether it is "any other cross-complaint" under (b) (no leave) or only covered by (a) (leave needed).
- A cross-complaint against a non-filing party, filed with the answer but after a trial date is set: whether being filed by the time of answer counts as "within the time specified in subdivision (a)".
-/

/-!
## Points a checker marked as unclear or missing

- A late (a)-type cross-complaint filed before any trial date is set is treated as needing leave, because (b) covers only 'any other' cross-complaint. That matches the words.
- P04 (leave may be granted in the interest of justice at any time during the action) is not modelled.
-/

namespace CaliforniaLaw.CCP.S428_50

/-- A cross-complaint a party wishes to file. -/
structure Case where
  /-- The cross-complaint is against a party who filed the complaint or cross-complaint against the filing party (P01). -/
  againstPartyWhoFiledAgainstUs : Bool := false
  /-- The cross-complaint is filed before or at the same time as the filing party's answer to that complaint or cross-complaint (P01). -/
  filedByTimeOfAnswer : Bool := false
  /-- At the time of filing, the court has already set a date for trial (P02). -/
  trialDateSet : Bool := false
  deriving DecidableEq, Repr

/-- True if the filing party must obtain leave of court to file this cross-complaint (P03). Does NOT cover whether leave will be granted (P04: it may be granted in the interest of justice at any time during the action). -/
-- (a) "A party shall file a cross-complaint against any of the parties who filed the
-- complaint or cross-complaint against him or her before or at the same time as the
-- answer".
-- (b) "Any other cross-complaint may be filed at any time before the court has set a
-- date for trial."
-- (c) "A party shall obtain leave of court to file any cross-complaint except one filed
-- within the time specified in subdivision (a) or (b)."
-- Reading: (b)'s time applies only to "other" cross-complaints (not against a party who
-- filed against us). So a late (a)-type cross-complaint needs leave even if no trial date
-- is set. Listed in the open points above.
def needsLeave (c : Case) : Bool :=
  if c.againstPartyWhoFiledAgainstUs then !c.filedByTimeOfAnswer else c.trialDateSet

#guard needsLeave { againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true } == false
#guard needsLeave { againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := false } == true
#guard needsLeave { againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true, trialDateSet := true } == false
#guard needsLeave { againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := false, trialDateSet := true } == true
#guard needsLeave { againstPartyWhoFiledAgainstUs := false, trialDateSet := false } == false
#guard needsLeave { againstPartyWhoFiledAgainstUs := false, trialDateSet := true } == true
#guard needsLeave { againstPartyWhoFiledAgainstUs := false, filedByTimeOfAnswer := true, trialDateSet := true } == true
#guard needsLeave { againstPartyWhoFiledAgainstUs := false, filedByTimeOfAnswer := true, trialDateSet := false } == false
#guard needsLeave {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- against filer, with answer, no trial date (P01 P03): within time of (a)
#guard (needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true, trialDateSet := false} == false)

-- against filer, with answer, trial date set (P01 P03): within time of (a); trial date irrelevant to (a)
#guard (needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true, trialDateSet := true} == false)

-- against filer, after answer, trial date set (P01 P02 P03): neither (a) nor (b) time met
#guard (needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := false, trialDateSet := true} == true)

-- other cross-complaint before trial date (P02 P03): within time of (b)
#guard (needsLeave {againstPartyWhoFiledAgainstUs := false, filedByTimeOfAnswer := false, trialDateSet := false} == false)

-- other cross-complaint after trial date (P02 P03): outside (b)
#guard (needsLeave {againstPartyWhoFiledAgainstUs := false, filedByTimeOfAnswer := false, trialDateSet := true} == true)

-- other cross-complaint with answer, before trial date (P02 P03): within (b)
#guard (needsLeave {againstPartyWhoFiledAgainstUs := false, filedByTimeOfAnswer := true, trialDateSet := false} == false)

-- defaults (P02 P03): other cross-complaint, no trial date set
#guard (needsLeave {} == false)

-- trial date only (P02 P03): other cross-complaint after trial date set
#guard (needsLeave {trialDateSet := true} == true)

-- setting trial date changes other cross-complaint (P02): (b) cutoff is setting of trial date
#guard (needsLeave {trialDateSet := true} != needsLeave {trialDateSet := false})

-- timely compulsory unaffected by trial date (P01): (a) timing does not depend on trial date
#guard (needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true, trialDateSet := true} == needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true, trialDateSet := false})

-- late compulsory after trial date versus timely (P01 P03): filing by answer is what avoids leave
#guard (needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := false, trialDateSet := true} && !needsLeave {againstPartyWhoFiledAgainstUs := true, filedByTimeOfAnswer := true, trialDateSet := true})

-- both late cases need leave (P03): neither time limit met
#guard (needsLeave {againstPartyWhoFiledAgainstUs := true, trialDateSet := true} && needsLeave {againstPartyWhoFiledAgainstUs := false, trialDateSet := true})

end CaliforniaLaw.CCP.S428_50
