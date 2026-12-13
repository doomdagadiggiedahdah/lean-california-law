/-!
# Business and Professions Code § 17205

Status: **passed**

## The law

Stats. 1977, Ch. 299. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Unless otherwise expressly provided, the remedies or penalties provided by this chapter are cumulative to each other and to the remedies or penalties available under all other laws of this state.
-/

/-!
## Points a checker marked as unclear or missing

- an express provision could make one remedy non-cumulative to only some others, for example to remedies under other state laws but not to remedies within the chapter. The model uses a single Bool for the whole case. Given this granularity, that is a fair simplification.
-/

namespace CaliforniaLaw.BPC.S17205

/-- Facts about a remedy or penalty under this chapter (BPC 17205). -/
structure Case where
  /-- The chapter or another law expressly provides that the remedies or penalties are NOT cumulative in this situation (P01, "unless otherwise expressly provided"). -/
  expresslyNotCumulative : Bool := false
  deriving DecidableEq, Repr

/-- True if the remedies and penalties of this chapter are cumulative to each other and to remedies under other California laws (P01).
Does NOT say which remedies are available or their amounts. -/
/- "Unless otherwise expressly provided, the remedies or penalties provided by this chapter are cumulative
to each other and to the remedies or penalties available under all other laws of this state."
Cumulative unless an express provision says otherwise. -/
def remediesCumulative (c : Case) : Bool :=
  !c.expresslyNotCumulative

#guard remediesCumulative {} = true
#guard remediesCumulative { expresslyNotCumulative := false } = true
#guard remediesCumulative { expresslyNotCumulative := true } = false
#guard (remediesCumulative { expresslyNotCumulative := true } == false) = true
#guard (remediesCumulative {} == true) = true
#guard remediesCumulative { expresslyNotCumulative := !true } = true
#guard remediesCumulative { expresslyNotCumulative := !false } = false
#guard (!remediesCumulative { expresslyNotCumulative := true }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default (P01): cumulative unless expressly provided otherwise
#guard (remediesCumulative {} == true)

-- explicit not excluded (P01): no express provision
#guard (remediesCumulative {expresslyNotCumulative := false} == true)

-- explicit not excluded (decide) (P01): no express provision
#guard (decide (remediesCumulative {expresslyNotCumulative := false} = true))

-- explicit not excluded (bare) (P01): no express provision
#guard (remediesCumulative {expresslyNotCumulative := false})

-- anonymous ctor false (P01): no express provision
#guard (remediesCumulative (⟨false⟩ : Case) == true)

-- default (bare) (P01): default rule
#guard (remediesCumulative {})

-- expressly not cumulative (P01): unless otherwise expressly provided
#guard (remediesCumulative {expresslyNotCumulative := true} == false)

-- expressly not cumulative (decide) (P01): express exception
#guard (decide (remediesCumulative {expresslyNotCumulative := true} = false))

-- expressly not cumulative (not) (P01): express exception
#guard (!remediesCumulative {expresslyNotCumulative := true})

-- anonymous ctor true (P01): express exception
#guard (remediesCumulative (⟨true⟩ : Case) == false)

-- exception flips (P01): express provision changes the result
#guard (remediesCumulative {} != remediesCumulative {expresslyNotCumulative := true})

-- result is negation of flag (P01): only the express provision matters
#guard (remediesCumulative {expresslyNotCumulative := true} == !remediesCumulative {expresslyNotCumulative := false})

end CaliforniaLaw.BPC.S17205
