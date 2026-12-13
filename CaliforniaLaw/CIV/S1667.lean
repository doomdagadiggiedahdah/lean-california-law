/-!
# Civil Code § 1667

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** That is not lawful which is:
1.

**P02** Contrary to an express provision of law;
2.

**P03** Contrary to the policy of express law, though not expressly prohibited; or,
3.

**P04** Otherwise contrary to good morals.
-/

/-!
## Choices made where the text is open

- P03 and P04: whether something is contrary to the policy of express law or to good morals is a court's judgment; the rules take it as a given yes/no and do not decide it.
- The three numbered grounds are read as alternatives (any one makes the thing not lawful), despite the "or," only appearing after item 2.
-/

namespace CaliforniaLaw.CIV.S1667

/-- Something (e.g. a contract or act) being tested for lawfulness (P01-P04). -/
structure Case where
  /-- True if it is contrary to an express provision of law (P02). -/
  contraryToExpressLaw : Bool := false
  /-- True if it is contrary to the policy of express law, though not expressly prohibited
(P03). Left to a court; one yes/no. -/
  contraryToPolicyOfExpressLaw : Bool := false
  /-- True if it is otherwise contrary to good morals (P04). Left to a court; one yes/no. -/
  contraryToGoodMorals : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the thing is NOT lawful under this section, else 0.
Does NOT cover consequences of unlawfulness. -/
/- P01: "That is not lawful which is:"
   P02: "1. Contrary to an express provision of law;"
   P03: "2. Contrary to the policy of express law, though not expressly prohibited; or,"
   P04: "3. Otherwise contrary to good morals."
   Reading: any one ground suffices. -/
def isUnlawful (c : Case) : Nat :=
  if c.contraryToExpressLaw || c.contraryToPolicyOfExpressLaw || c.contraryToGoodMorals then 1 else 0

#guard isUnlawful {} = 0
#guard isUnlawful { contraryToExpressLaw := true } = 1
#guard isUnlawful { contraryToPolicyOfExpressLaw := true } = 1
#guard isUnlawful { contraryToGoodMorals := true } = 1
#guard isUnlawful { contraryToExpressLaw := true, contraryToPolicyOfExpressLaw := true, contraryToGoodMorals := true } = 1
#guard isUnlawful { contraryToExpressLaw := true, contraryToGoodMorals := true } = 1
#guard isUnlawful { contraryToPolicyOfExpressLaw := true, contraryToGoodMorals := true } = 1
#guard isUnlawful { contraryToExpressLaw := false, contraryToPolicyOfExpressLaw := false, contraryToGoodMorals := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01): none of the three grounds
#guard (isUnlawful {} == 0)

-- contrary to express law (P02): ground 1
#guard (isUnlawful {contraryToExpressLaw := true} == 1)

-- contrary to policy only (P03): ground 2, though not expressly prohibited
#guard (isUnlawful {contraryToPolicyOfExpressLaw := true} == 1)

-- contrary to good morals only (P04): ground 3
#guard (isUnlawful {contraryToGoodMorals := true} == 1)

-- express law and policy (P02 P03): any ground
#guard (isUnlawful {contraryToExpressLaw := true, contraryToPolicyOfExpressLaw := true} == 1)

-- express law and morals (P02 P04): any ground
#guard (isUnlawful {contraryToExpressLaw := true, contraryToGoodMorals := true} == 1)

-- policy and morals (P03 P04): any ground
#guard (isUnlawful {contraryToPolicyOfExpressLaw := true, contraryToGoodMorals := true} == 1)

-- all three (P02 P03 P04): any ground
#guard (isUnlawful {contraryToExpressLaw := true, contraryToPolicyOfExpressLaw := true, contraryToGoodMorals := true} == 1)

-- explicit all false (P01): lawful under this section
#guard (isUnlawful {contraryToExpressLaw := false, contraryToPolicyOfExpressLaw := false, contraryToGoodMorals := false} == 0)

-- express law, others explicitly false (P02): ground 1 alone suffices
#guard (isUnlawful {contraryToExpressLaw := true, contraryToPolicyOfExpressLaw := false, contraryToGoodMorals := false} == 1)

-- policy, others explicitly false (P03): ground 2 alone suffices
#guard (isUnlawful {contraryToExpressLaw := false, contraryToPolicyOfExpressLaw := true, contraryToGoodMorals := false} == 1)

-- morals, others explicitly false (P04): ground 3 alone suffices
#guard (isUnlawful {contraryToExpressLaw := false, contraryToPolicyOfExpressLaw := false, contraryToGoodMorals := true} == 1)

end CaliforniaLaw.CIV.S1667
