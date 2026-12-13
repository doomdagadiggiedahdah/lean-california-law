/-!
# Labor Code § 434

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** The provisions of this article shall not apply to applications for employment filed with common carriers by railroad subject to the act of Congress known as the Railway Labor Act.
-/

/-!
## Points a checker marked as unclear or missing

- The three conditions (application for employment, filed with a common carrier by railroad, carrier subject to the Railway Labor Act) are folded into one Bool, so the code cannot tell which one failed; the result is still correct if the input is set correctly.
-/

namespace CaliforniaLaw.LAB.S434

/-- An application for employment (LAB 434). -/
structure Case where
  /-- The application was filed with a common carrier by railroad that is subject to the federal Railway Labor Act (P01). -/
  filedWithRailwayLaborActCarrier : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provisions of the article apply to this application for employment. Does NOT say what the article requires. -/
-- P01: "The provisions of this article shall not apply to applications for employment filed with common
-- carriers by railroad subject to the act of Congress known as the Railway Labor Act."
def articleApplies (c : Case) : Bool :=
  !c.filedWithRailwayLaborActCarrier

#guard articleApplies {} = true
#guard articleApplies { filedWithRailwayLaborActCarrier := true } = false
#guard articleApplies { filedWithRailwayLaborActCarrier := false } = true
#guard (articleApplies { filedWithRailwayLaborActCarrier := true }) == false
#guard !(articleApplies { filedWithRailwayLaborActCarrier := true })
#guard articleApplies ({} : Case)
#guard articleApplies { filedWithRailwayLaborActCarrier := true } != articleApplies {}
#guard articleApplies { filedWithRailwayLaborActCarrier := false } = articleApplies {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary employer (P01): exclusion does not apply
#guard (articleApplies {filedWithRailwayLaborActCarrier := false} == true)

-- Railway Labor Act rail carrier (P01): article shall not apply
#guard (articleApplies {filedWithRailwayLaborActCarrier := true} == false)

-- default facts (P01): default is not a rail carrier
#guard (articleApplies {} == true)

-- rail carrier, decide form (P01): excluded
#guard (decide (articleApplies {filedWithRailwayLaborActCarrier := true} = false))

-- non-carrier, decide form (P01): not excluded
#guard (decide (articleApplies {filedWithRailwayLaborActCarrier := false} = true))

-- results differ (P01): only the carrier status decides
#guard (articleApplies {filedWithRailwayLaborActCarrier := true} != articleApplies {filedWithRailwayLaborActCarrier := false})

-- negation for carrier (P01): excluded
#guard (!(articleApplies {filedWithRailwayLaborActCarrier := true}))

-- non-carrier applies (bare) (P01): not excluded
#guard (articleApplies {filedWithRailwayLaborActCarrier := false})

-- default equals non-carrier (P01): same facts
#guard (articleApplies {} == articleApplies {filedWithRailwayLaborActCarrier := false})

-- carrier and non-carrier conjunction (P01): exclusion only for carrier
#guard ((articleApplies {filedWithRailwayLaborActCarrier := false} && !(articleApplies {filedWithRailwayLaborActCarrier := true})) == true)

-- carrier not applicable, decide negation (P01): excluded
#guard (decide (articleApplies {filedWithRailwayLaborActCarrier := true} ≠ true))

-- non-carrier, or-form (P01): non-carrier is covered
#guard ((articleApplies {filedWithRailwayLaborActCarrier := true} || articleApplies {filedWithRailwayLaborActCarrier := false}) == true)

end CaliforniaLaw.LAB.S434
