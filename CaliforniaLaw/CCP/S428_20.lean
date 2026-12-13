/-!
# Code of Civil Procedure § 428.20

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** When a person files a cross-complaint as authorized by Section 428.10, he may join any person as a cross-complainant or cross-defendant, whether or not such person is already a party to the action, if, had the cross-complaint been filed as an independent action, the joinder of that party would have been permitted by the statutes governing joinder of parties.
-/

/-!
## Choices made where the text is open

- Whether joinder would have been permitted in an independent action depends on other joinder statutes not in the files; taken as the single Bool fact. The header gives it a default of false, so a case without it is not joinable.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the joinder statutes would permit the joinder is decided outside this section and is taken as one yes/no field.
-/

namespace CaliforniaLaw.CCP.S428_20

/-- Role the joined person would take (P01). -/
inductive JoinedRole where
  /-- Joined as a cross-complainant. -/
  | crossComplainant
  /-- Joined as a cross-defendant. -/
  | crossDefendant
  deriving DecidableEq, Repr

/-- Facts about joining one person to a cross-complaint. -/
structure Case where
  /-- The cross-complaint is filed as authorized by Section 428.10 (P01). -/
  authorizedBy428_10 : Bool := true
  /-- The role the person would be joined in (P01). -/
  role : JoinedRole := JoinedRole.crossDefendant
  /-- The person is already a party to the action (P01). Does not affect the answer. -/
  alreadyParty : Bool := false
  /-- If the cross-complaint were filed as an independent action, the statutes governing joinder of parties would permit joining this person. Left to those other statutes; one yes/no (P01). -/
  joinderPermittedAsIndependentAction : Bool := false
  deriving DecidableEq, Repr

/-- True if the cross-complainant may join the person under this section. Does not cover whether the cross-complaint itself is authorized beyond the given field, nor other limits on the cross-complaint (P01). -/
/- "When a person files a cross-complaint as authorized by Section 428.10, he may join any person as a cross-complainant or cross-defendant, whether or not such person is already a party to the action, if, had the cross-complaint been filed as an independent action, the joinder of that party would have been permitted by the statutes governing joinder of parties."
   Role and existing party status do not matter. -/
def mayJoin (c : Case) : Bool :=
  c.authorizedBy428_10 && c.joinderPermittedAsIndependentAction

#guard mayJoin { joinderPermittedAsIndependentAction := true }
#guard !mayJoin {}
#guard !mayJoin { authorizedBy428_10 := false, joinderPermittedAsIndependentAction := true }
#guard mayJoin { alreadyParty := true, joinderPermittedAsIndependentAction := true }
#guard mayJoin { alreadyParty := false, joinderPermittedAsIndependentAction := true }
#guard mayJoin { role := JoinedRole.crossComplainant, joinderPermittedAsIndependentAction := true }
#guard !mayJoin { role := JoinedRole.crossComplainant, joinderPermittedAsIndependentAction := false }
#guard !mayJoin { alreadyParty := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- permitted cross-defendant (P01): joinder would be permitted
#guard (mayJoin {authorizedBy428_10 := true, role := JoinedRole.crossDefendant, joinderPermittedAsIndependentAction := true} == true)

-- permitted cross-complainant (P01): either role
#guard (mayJoin {authorizedBy428_10 := true, role := JoinedRole.crossComplainant, joinderPermittedAsIndependentAction := true} == true)

-- permitted, already a party (P01): whether or not already a party
#guard (mayJoin {authorizedBy428_10 := true, alreadyParty := true, joinderPermittedAsIndependentAction := true} == true)

-- permitted cross-complainant, already a party (P01): whether or not already a party
#guard (mayJoin {authorizedBy428_10 := true, role := JoinedRole.crossComplainant, alreadyParty := true, joinderPermittedAsIndependentAction := true} == true)

-- not permitted (P01): joinder statutes would not permit
#guard (mayJoin {authorizedBy428_10 := true, joinderPermittedAsIndependentAction := false} == false)

-- not permitted cross-complainant (P01): joinder not permitted
#guard (mayJoin {authorizedBy428_10 := true, role := JoinedRole.crossComplainant} == false)

-- not permitted, already a party (P01): being a party does not substitute
#guard (mayJoin {authorizedBy428_10 := true, alreadyParty := true} == false)

-- cross-complaint not authorized (P01): applies to cross-complaints filed as authorized by 428.10
#guard (mayJoin {authorizedBy428_10 := false, joinderPermittedAsIndependentAction := true} == false)

-- not authorized, cross-complainant (P01): not authorized
#guard (mayJoin {authorizedBy428_10 := false, role := JoinedRole.crossComplainant, joinderPermittedAsIndependentAction := true} == false)

-- not authorized, not permitted (P01): neither
#guard (mayJoin {authorizedBy428_10 := false} == false)

-- not authorized, already party (P01): not authorized
#guard (mayJoin {authorizedBy428_10 := false, alreadyParty := true, joinderPermittedAsIndependentAction := true} == false)

-- defaults (P01): joinder not permitted by default
#guard (mayJoin {} == false)

end CaliforniaLaw.CCP.S428_20
