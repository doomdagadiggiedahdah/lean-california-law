/-!
# Business and Professions Code § 17080

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Any injunction against a violation of this chapter, whether interim or final, shall cover every article or product and not merely the particular article or product involved in the action.
-/

/-!
## Points a checker marked as unclear or missing

- for injunctions not against a violation of this chapter, the code returns 0 ('no'). The section is simply silent there.
-/

namespace CaliforniaLaw.BPC.S17080

/-- Whether the injunction is interim or final (P01). -/
inductive InjunctionKind where
  | interim
  | final
  deriving DecidableEq, Repr

/-- An injunction sought or issued (P01). -/
structure Case where
  /-- Kind of injunction (P01). -/
  kind : InjunctionKind := InjunctionKind.final
  /-- True if the injunction is against a violation of this chapter (P01). -/
  againstViolationOfChapter : Bool := true
  /-- True if the action involved a particular article or product (P01). -/
  particularProductInvolved : Bool := true
  deriving DecidableEq, Repr

/-- Whether the injunction must cover every article or product, not merely the one
involved in the action: 1 = yes, 0 = no (not an injunction against a violation of this chapter).
Does NOT cover whether an injunction should issue at all. -/
/- P01: "Any injunction against a violation of this chapter, whether interim or final, shall cover every
   article or product and not merely the particular article or product involved in the action." -/
def coversEveryProduct (c : Case) : Nat :=
  if c.againstViolationOfChapter then 1 else 0

#guard coversEveryProduct {} = 1
#guard coversEveryProduct { kind := InjunctionKind.interim } = 1
#guard coversEveryProduct { kind := InjunctionKind.final } = 1
#guard coversEveryProduct { againstViolationOfChapter := false } = 0
#guard coversEveryProduct { againstViolationOfChapter := false, kind := InjunctionKind.interim } = 0
#guard coversEveryProduct { particularProductInvolved := false } = 1
#guard coversEveryProduct { particularProductInvolved := true } = 1
#guard coversEveryProduct { kind := InjunctionKind.interim, particularProductInvolved := false } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default final injunction against chapter violation (P01): final injunction against a violation of this chapter covers every article or product
#guard (coversEveryProduct {} == 1)

-- interim injunction (P01): whether interim or final
#guard (coversEveryProduct {kind := InjunctionKind.interim} == 1)

-- final injunction explicit (P01): covers every article, not merely the particular one
#guard (coversEveryProduct {kind := InjunctionKind.final, againstViolationOfChapter := true, particularProductInvolved := true} == 1)

-- interim, particular product involved (P01): interim injunction also covers every article
#guard (coversEveryProduct {kind := InjunctionKind.interim, againstViolationOfChapter := true, particularProductInvolved := true} == 1)

-- final, no particular product flagged (P01): shall cover every article or product
#guard (coversEveryProduct {kind := InjunctionKind.final, particularProductInvolved := false} == 1)

-- interim, no particular product flagged (P01): shall cover every article or product
#guard (coversEveryProduct {kind := InjunctionKind.interim, particularProductInvolved := false} == 1)

-- interim and final same (P01): whether interim or final
#guard (coversEveryProduct {kind := InjunctionKind.interim} == coversEveryProduct {kind := InjunctionKind.final})

-- not against chapter violation, final (P01): section applies only to injunctions against a violation of this chapter
#guard (coversEveryProduct {againstViolationOfChapter := false} == 0)

-- not against chapter violation, interim (P01): section applies only to injunctions against a violation of this chapter
#guard (coversEveryProduct {kind := InjunctionKind.interim, againstViolationOfChapter := false} == 0)

-- not against chapter, no particular product (P01): outside the section
#guard (coversEveryProduct {againstViolationOfChapter := false, particularProductInvolved := false} == 0)

-- not against chapter, interim, no particular product (P01): outside the section
#guard (coversEveryProduct {kind := InjunctionKind.interim, againstViolationOfChapter := false, particularProductInvolved := false} == 0)

-- chapter vs non-chapter differ (P01): only chapter injunctions are covered
#guard (coversEveryProduct {againstViolationOfChapter := true} != coversEveryProduct {againstViolationOfChapter := false})

end CaliforniaLaw.BPC.S17080
