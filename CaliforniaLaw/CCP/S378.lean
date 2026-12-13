/-!
# Code of Civil Procedure § 378

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) All persons may join in one action as plaintiffs if:

**P02** (1) They assert any right to relief jointly, severally, or in the alternative, in respect of or arising out of the same transaction, occurrence, or series of transactions or occurrences and if any question of law or fact common to all these persons will arise in the action; or

**P03** (2) They have a claim, right, or interest adverse to the defendant in the property or controversy which is the subject of the action.

**P04** (b) It is not necessary that each plaintiff be interested as to every cause of action or as to all relief prayed for.

**P05** Judgment may be given for one or more of the plaintiffs according to their respective right to relief.
-/

/-!
## Choices made where the text is open

- P02 "any question of law or fact common to all these persons": whether such a question exists is left to the court; the function takes it as a given fact.
- P04 and P05 (not every plaintiff needs an interest in every cause of action; judgment for one or more plaintiffs) are not modelled because the header says the function does not cover them.
-/

namespace CaliforniaLaw.CCP.S378

structure Case where
  /-- The persons assert a right to relief jointly, severally, or in the alternative, arising out of the same transaction, occurrence, or series of them (P02). -/
  rightsFromSameTransaction : Bool := false
  /-- A question of law or fact common to all these persons will arise in the action (P02). -/
  commonQuestion : Bool := false
  /-- The persons have a claim, right, or interest adverse to the defendant in the property or controversy that is the subject of the action (P03). -/
  adverseInterestInSubject : Bool := false
  deriving DecidableEq, Repr

/-- Whether the persons may join in one action as plaintiffs: true if (same transaction and common question) or adverse interest in the subject (P01-P03). Does NOT cover judgment allocation (P04, P05) or other joinder rules. -/
-- "(a) All persons may join in one action as plaintiffs if: (1) They assert any right to relief jointly, severally, or
-- in the alternative, in respect of or arising out of the same transaction, occurrence, or series of transactions or
-- occurrences and if any question of law or fact common to all these persons will arise in the action; or
-- (2) They have a claim, right, or interest adverse to the defendant in the property or controversy which is the subject of the action."
-- Reading: the "and" binds the common question to (1) only; (2) stands alone.
def mayJoinAsPlaintiffs (c : Case) : Bool :=
  (c.rightsFromSameTransaction && c.commonQuestion) || c.adverseInterestInSubject

#guard mayJoinAsPlaintiffs {} == false
#guard mayJoinAsPlaintiffs { rightsFromSameTransaction := true } == false
#guard mayJoinAsPlaintiffs { commonQuestion := true } == false
#guard mayJoinAsPlaintiffs { rightsFromSameTransaction := true, commonQuestion := true } == true
#guard mayJoinAsPlaintiffs { adverseInterestInSubject := true } == true
#guard mayJoinAsPlaintiffs { adverseInterestInSubject := true, commonQuestion := true } == true
#guard mayJoinAsPlaintiffs { rightsFromSameTransaction := true, adverseInterestInSubject := true } == true
#guard mayJoinAsPlaintiffs { rightsFromSameTransaction := true, commonQuestion := true, adverseInterestInSubject := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- same transaction and common question (P01 P02): (a)(1) satisfied
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := true, commonQuestion := true, adverseInterestInSubject := false } : Case) == true)

-- same transaction, no common question (P02): (a)(1) needs both
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := true, commonQuestion := false, adverseInterestInSubject := false } : Case) == false)

-- common question, different transactions (P02): (a)(1) needs both
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := false, commonQuestion := true, adverseInterestInSubject := false } : Case) == false)

-- adverse interest only (P03): (a)(2) alone suffices
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := false, commonQuestion := false, adverseInterestInSubject := true } : Case) == true)

-- nothing (P01): no ground
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := false, commonQuestion := false, adverseInterestInSubject := false } : Case) == false)

-- defaults (P01): all false
#guard (mayJoinAsPlaintiffs ({} : Case) == false)

-- all true (P02 P03): both grounds
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := true, commonQuestion := true, adverseInterestInSubject := true } : Case) == true)

-- same transaction plus adverse interest (P02 P03): (a)(2) suffices
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := true, commonQuestion := false, adverseInterestInSubject := true } : Case) == true)

-- common question plus adverse interest (P02 P03): (a)(2) suffices
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := false, commonQuestion := true, adverseInterestInSubject := true } : Case) == true)

-- adverse interest only, short form (P03): or
#guard (mayJoinAsPlaintiffs ({ adverseInterestInSubject := true } : Case) == true)

-- common question only, short form (P02): needs same transaction too
#guard (mayJoinAsPlaintiffs ({ commonQuestion := true } : Case) == false)

-- same transaction only, short form (P02): needs common question too
#guard (mayJoinAsPlaintiffs ({ rightsFromSameTransaction := true } : Case) == false)

end CaliforniaLaw.CCP.S378
