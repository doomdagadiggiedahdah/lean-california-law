/-!
# Code of Civil Procedure § 379

Status: **passed**

## The law

Stats. 1975, Ch. 1241. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) All persons may be joined in one action as defendants if there is asserted against them:

**P02** (1) Any right to relief jointly, severally, or in the alternative, in respect of or arising out of the same transaction, occurrence, or series of transactions or occurrences and if any question of law or fact common to all these persons will arise in the action; or

**P03** (2) A claim, right, or interest adverse to them in the property or controversy which is the subject of the action.

**P04** (b) It is not necessary that each defendant be interested as to every cause of action or as to all relief prayed for.

**P05** Judgment may be given against one or more defendants according to their respective liabilities.

**P06** (c) Where the plaintiff is in doubt as to the person from whom he or she is entitled to redress, he or she may join two or more defendants, with the intent that the question as to which, if any, of the defendants is liable, and to what extent, may be determined between the parties.
-/

/-!
## Choices made where the text is open

- In (a)(1), I read "and if any question of law or fact common to all these persons will arise" as a second requirement alongside the same-transaction test, and (a)(1) and (a)(2) as alternatives. Please confirm.
- Subdivision (c) (plaintiff in doubt) is read as an independent ground for joinder, not needing (a) to be met.
- Plaintiff in doubt as to who is liable (P06) with neither P02 nor P03 met: P06 says the plaintiff "may join two or more defendants", which can be read as a separate ground for joinder or only as a statement of purpose within (a).
-/

/-!
## Points a checker marked as unclear or missing

- P06 permits joinder when the plaintiff is in doubt by joining 'two or more defendants'; Case has no field for the number of defendants, so plaintiffInDoubt alone yields true even for a single defendant.
-/

namespace CaliforniaLaw.CCP.S379

/-- Facts about whether several persons may be joined as defendants in one action (P01-P06). -/
structure Case where
  /-- A right to relief is asserted against them jointly, severally, or in the alternative, arising out of the same transaction, occurrence, or series of them (P02). -/
  reliefFromSameTransaction : Bool := false
  /-- A question of law or fact common to all these defendants will arise in the action (P02). -/
  commonQuestion : Bool := false
  /-- A claim, right, or interest adverse to them is asserted in the property or controversy that is the subject of the action (P03). -/
  adverseInterestInSubject : Bool := false
  /-- The plaintiff is in doubt as to the person from whom they are entitled to redress (P06). -/
  plaintiffInDoubt : Bool := false
  /-- Whether each defendant is interested in every cause of action or all relief prayed for (P04). Does not affect joinder. -/
  eachInterestedInAll : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendants may be joined in one action under this section. Does not cover venue, severance, or the amount of any judgment against each. -/
-- (a) "All persons may be joined in one action as defendants if there is asserted against them:
-- (1) Any right to relief jointly, severally, or in the alternative, in respect of or arising out of
-- the same transaction, occurrence, or series of transactions or occurrences and if any question of
-- law or fact common to all these persons will arise in the action; or
-- (2) A claim, right, or interest adverse to them in the property or controversy which is the subject of the action."
-- (b) "It is not necessary that each defendant be interested as to every cause of action or as to all relief prayed for."
-- (c) "Where the plaintiff is in doubt as to the person from whom he or she is entitled to redress,
-- he or she may join two or more defendants..."
-- Reading: the "and" in (1) joins the transaction test and the common-question test; (1) and (2) are alternatives.
def mayJoinDefendants (c : Case) : Bool :=
  (c.reliefFromSameTransaction && c.commonQuestion) || c.adverseInterestInSubject || c.plaintiffInDoubt

#guard mayJoinDefendants ({ reliefFromSameTransaction := true, commonQuestion := true } : Case) == true
#guard mayJoinDefendants ({ reliefFromSameTransaction := true } : Case) == false
#guard mayJoinDefendants ({ commonQuestion := true } : Case) == false
#guard mayJoinDefendants ({ adverseInterestInSubject := true } : Case) == true
#guard mayJoinDefendants ({ plaintiffInDoubt := true } : Case) == true
#guard mayJoinDefendants ({} : Case) == false
#guard mayJoinDefendants ({ eachInterestedInAll := true } : Case) == false
#guard mayJoinDefendants ({ eachInterestedInAll := false, plaintiffInDoubt := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing asserted (P01 P02 P03): neither ground of (a) is met
#guard (mayJoinDefendants ({} : Case) == false)

-- same transaction and common question (P01 P02): P02 satisfied
#guard (mayJoinDefendants {reliefFromSameTransaction := true, commonQuestion := true} == true)

-- same transaction without common question (P01 P02): P02 also needs a common question
#guard (mayJoinDefendants {reliefFromSameTransaction := true} == false)

-- common question without same transaction (P01 P02): P02 also needs relief from the same transaction
#guard (mayJoinDefendants {commonQuestion := true} == false)

-- adverse interest alone (P01 P03): P03 is an independent ground ('or')
#guard (mayJoinDefendants {adverseInterestInSubject := true} == true)

-- adverse interest plus same transaction only (P01 P02 P03): P03 suffices even though P02 is incomplete
#guard (mayJoinDefendants {adverseInterestInSubject := true, reliefFromSameTransaction := true} == true)

-- adverse interest plus common question only (P01 P02 P03): P03 suffices
#guard (mayJoinDefendants {adverseInterestInSubject := true, commonQuestion := true} == true)

-- not each interested in all, P02 met (P02 P04): P04: not necessary that each defendant be interested in every cause
#guard (mayJoinDefendants {reliefFromSameTransaction := true, commonQuestion := true, eachInterestedInAll := false} == true)

-- each interested in all but no ground (P01 P04): interest in all causes is not itself a ground
#guard (mayJoinDefendants {eachInterestedInAll := true} == false)

-- each interested in all, P03 met (P03 P04): P03 ground met
#guard (mayJoinDefendants {adverseInterestInSubject := true, eachInterestedInAll := true} == true)

-- doubt plus P02 met (P02 P06): P02 met; doubt cannot prevent joinder
#guard (mayJoinDefendants {reliefFromSameTransaction := true, commonQuestion := true, plaintiffInDoubt := true} == true)

-- doubt plus P03 met (P03 P06): P03 met
#guard (mayJoinDefendants {adverseInterestInSubject := true, plaintiffInDoubt := true} == true)

-- everything true (P01 P02 P03 P04 P06): both grounds met
#guard (mayJoinDefendants {reliefFromSameTransaction := true, commonQuestion := true, adverseInterestInSubject := true, plaintiffInDoubt := true, eachInterestedInAll := true} == true)

end CaliforniaLaw.CCP.S379
