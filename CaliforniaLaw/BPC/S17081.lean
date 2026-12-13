/-!
# Business and Professions Code § 17081

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is not necessary for the plaintiff, in any action under this chapter, to provide or file any undertaking or bond for the issuance of any interim or final injunction.
-/

/-!
## Points a checker marked as unclear or missing

- for actions not under this chapter, the code returns 1 ('required'). The section is silent there, and the code's documentation says 1 only means 'not exempted by this section'.
-/

namespace CaliforniaLaw.BPC.S17081

/-- Whether the injunction is interim or final (P01). -/
inductive InjunctionKind where
  | interim
  | final
  deriving DecidableEq, Repr

/-- An injunction sought by a plaintiff (P01). -/
structure Case where
  /-- True if the action is brought under this chapter (P01). -/
  actionUnderChapter : Bool := true
  /-- Kind of injunction sought (P01). -/
  kind : InjunctionKind := InjunctionKind.final
  deriving DecidableEq, Repr

/-- Whether the plaintiff must provide or file an undertaking or bond for the injunction:
1 = required, 0 = not required by this section. For actions not under this chapter the
section says nothing; 1 is returned there only as "not exempted by this section".
Does NOT cover the amount of any bond. -/
/- P01: "It is not necessary for the plaintiff, in any action under this chapter, to provide or file any
   undertaking or bond for the issuance of any interim or final injunction." -/
def bondRequired (c : Case) : Nat :=
  if c.actionUnderChapter then 0 else 1

#guard bondRequired {} = 0
#guard bondRequired { kind := InjunctionKind.interim } = 0
#guard bondRequired { kind := InjunctionKind.final } = 0
#guard bondRequired { actionUnderChapter := false } = 1
#guard bondRequired { actionUnderChapter := false, kind := InjunctionKind.interim } = 1
#guard bondRequired { actionUnderChapter := false, kind := InjunctionKind.final } = 1
#guard bondRequired { actionUnderChapter := true, kind := InjunctionKind.interim } = 0
#guard bondRequired { actionUnderChapter := true, kind := InjunctionKind.final } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default final, under chapter (P01): no bond needed for a final injunction
#guard (bondRequired {} == 0)

-- interim under chapter (P01): no bond needed for an interim injunction
#guard (bondRequired {kind := InjunctionKind.interim} == 0)

-- final under chapter explicit (P01): no bond needed for a final injunction
#guard (bondRequired {actionUnderChapter := true, kind := InjunctionKind.final} == 0)

-- interim under chapter explicit (P01): interim or final
#guard (bondRequired {actionUnderChapter := true, kind := InjunctionKind.interim} == 0)

-- not under chapter final (P01): not exempted by this section (header convention)
#guard (bondRequired {actionUnderChapter := false} == 1)

-- not under chapter interim (P01): not exempted by this section
#guard (bondRequired {actionUnderChapter := false, kind := InjunctionKind.interim} == 1)

-- not under chapter final explicit (P01): not exempted by this section
#guard (bondRequired {actionUnderChapter := false, kind := InjunctionKind.final} == 1)

-- interim equals final under chapter (P01): interim or final treated alike
#guard (bondRequired {kind := InjunctionKind.interim} == bondRequired {kind := InjunctionKind.final})

-- interim equals final outside chapter (P01): kind does not matter
#guard (bondRequired {actionUnderChapter := false, kind := InjunctionKind.interim} == bondRequired {actionUnderChapter := false, kind := InjunctionKind.final})

-- chapter matters (P01): exemption only for actions under the chapter
#guard (bondRequired {actionUnderChapter := true} != bondRequired {actionUnderChapter := false})

-- interim under chapter not 1 (P01): not necessary to file any bond
#guard (bondRequired {actionUnderChapter := true, kind := InjunctionKind.interim} != 1)

-- final under chapter not 1 (P01): not necessary to file any bond
#guard (bondRequired {actionUnderChapter := true, kind := InjunctionKind.final} != 1)

end CaliforniaLaw.BPC.S17081
