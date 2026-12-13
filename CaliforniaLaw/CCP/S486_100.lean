/-!
# Code of Civil Procedure § 486.100

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Upon ex parte application of the defendant or, if the court so orders, after a noticed hearing, the court may modify or vacate the temporary protective order if it determines that such action would be in the interest of justice and equity to the parties, taking into account the effect on the defendant of the continuance of the original order, the effect on the plaintiff of modifying or vacating the order, and any other factors.
-/

/-!
## Choices made where the text is open

- Must the noticed-hearing route also be on the defendant's application, or may the plaintiff or the court on its own motion start it? Plainest reading used: defendant only on both routes.
- "any other factors" and "interest of justice and equity" are left to the court; modelled as the single yes/no field interestOfJusticeAndEquity.
- Header has no field for the plaintiff's applying or the court acting on its own motion; if those are allowed, the header is missing a fact.
- An application by someone other than the defendant (e.g. plaintiff) heard after a court-ordered noticed hearing: P01 may tie "application of the defendant" only to the ex parte route.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'Upon ex parte application of the defendant or, if the court so orders, after a noticed hearing' does not say whose application starts the noticed-hearing route. The code requires the defendant to have applied in both routes. That is a fair reading.
- The 'interest of justice and equity' determination and the weighing of factors are reduced to one Bool. The code then treats the outcome as permission only ('may'), which matches the text.
-/

namespace CaliforniaLaw.CCP.S486_100

/-- Facts about an application to modify or vacate a temporary protective order. -/
structure Case where
  /-- The application is made by the defendant (P01). -/
  appliedByDefendant : Bool := false
  /-- The application was made ex parte (true) rather than after a noticed hearing (P01). -/
  exParte : Bool := true
  /-- If the application was set for a noticed hearing, the court ordered that it be (P01). -/
  courtOrderedNoticedHearing : Bool := false
  /-- The court determines that modifying or vacating is in the interest of justice and equity to the parties, taking into account the effect on the defendant of continuing the order, the effect on the plaintiff of modifying or vacating it, and other factors (P01). A court judgment, one yes/no field. -/
  interestOfJusticeAndEquity : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court has power to modify or vacate the temporary protective order on this application (true = the court may; it is never required to). Does not say whether it will. -/
-- "Upon ex parte application of the defendant or, if the court so orders, after a noticed
-- hearing, the court may modify or vacate the temporary protective order if it determines
-- that such action would be in the interest of justice and equity to the parties ..."
-- Reading: the application is the defendant's in both routes; the ex parte route needs no
-- court order, the noticed-hearing route needs the court to have ordered it.
def courtMayModifyOrVacate (c : Case) : Bool :=
  c.appliedByDefendant && c.interestOfJusticeAndEquity &&
  (c.exParte || c.courtOrderedNoticedHearing)

#guard courtMayModifyOrVacate { appliedByDefendant := true, interestOfJusticeAndEquity := true } = true
#guard courtMayModifyOrVacate { appliedByDefendant := true, interestOfJusticeAndEquity := false } = false
#guard courtMayModifyOrVacate { appliedByDefendant := false, interestOfJusticeAndEquity := true } = false
#guard courtMayModifyOrVacate { appliedByDefendant := true, exParte := false, interestOfJusticeAndEquity := true } = false
#guard courtMayModifyOrVacate { appliedByDefendant := true, exParte := false, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := true } = true
#guard courtMayModifyOrVacate { appliedByDefendant := true, exParte := false, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := false } = false
#guard courtMayModifyOrVacate { appliedByDefendant := true, exParte := true, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := true } = true
#guard courtMayModifyOrVacate { } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defendant ex parte, justice found (P01): ex parte application of defendant plus finding
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := true, interestOfJusticeAndEquity := true} == true)

-- defendant ex parte, no justice finding (P01): requires determination of interest of justice and equity
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := true, interestOfJusticeAndEquity := false} == false)

-- defendant noticed hearing ordered, justice found (P01): after a noticed hearing if the court so orders
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := false, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := true} == true)

-- defendant noticed hearing ordered, no finding (P01): finding still required
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := false, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := false} == false)

-- defendant noticed hearing not ordered (P01): noticed hearing route only if the court so orders
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := false, courtOrderedNoticedHearing := false, interestOfJusticeAndEquity := true} == false)

-- defendant noticed hearing not ordered, no finding (P01): neither route nor finding
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := false, courtOrderedNoticedHearing := false, interestOfJusticeAndEquity := false} == false)

-- non-defendant ex parte, finding (P01): ex parte route is only on application of the defendant
#guard (courtMayModifyOrVacate {appliedByDefendant := false, exParte := true, interestOfJusticeAndEquity := true} == false)

-- non-defendant ex parte, no finding (P01): neither defendant nor finding
#guard (courtMayModifyOrVacate {appliedByDefendant := false, exParte := true, interestOfJusticeAndEquity := false} == false)

-- non-defendant, no ex parte, no order (P01): no route available
#guard (courtMayModifyOrVacate {appliedByDefendant := false, exParte := false, courtOrderedNoticedHearing := false, interestOfJusticeAndEquity := true} == false)

-- all defaults (P01): not defendant and no finding
#guard (courtMayModifyOrVacate {} == false)

-- defendant ex parte, order flag irrelevant (P01): ex parte route satisfied with finding
#guard (courtMayModifyOrVacate {appliedByDefendant := true, exParte := true, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := true} == true)

-- non-defendant ex parte with order flag, no finding (P01): no finding
#guard (courtMayModifyOrVacate {appliedByDefendant := false, exParte := true, courtOrderedNoticedHearing := true, interestOfJusticeAndEquity := false} == false)

end CaliforniaLaw.CCP.S486_100
