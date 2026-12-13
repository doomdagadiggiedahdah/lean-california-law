/-!
# Civil Code § 1695.13

Status: **passed**

## The law

Stats. 1980, Ch. 423, Sec. 10. In force from 1980-07-11.

**P01** It is unlawful for any person to initiate, enter into, negotiate, or consummate any transaction involving residential real property in foreclosure, as defined in Section 1695.1, if such person, by the terms of such transaction, takes unconscionable advantage of the property owner in foreclosure.
-/

/-!
## Choices made where the text is open

- Whether the advantage taken is "unconscionable" is a judgment for the court. I took it as a given fact.
- "By the terms of such transaction" may require the unconscionable advantage to appear in the terms of the deal, not just in how it was carried out. I took the header's single fact as covering that.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - takesUnconscionableAdvantage does not separate advantage taken 'by the terms of the transaction' from advantage taken in other ways. The field's doc folds this in.
-/

namespace CaliforniaLaw.CIV.S1695_13

/-- Facts about one person's conduct in a transaction. -/
structure Case where
  /-- The person initiated, entered into, negotiated, or consummated the transaction (P01). -/
  tookPartInTransaction : Bool := false
  /-- The transaction involves residential real property in foreclosure as defined in Section 1695.1 (decided under that section) (P01). -/
  involvesResidentialPropertyInForeclosure : Bool := false
  /-- By the terms of the transaction, the person takes unconscionable advantage of the property owner in foreclosure (a judgment left to the court) (P01). -/
  takesUnconscionableAdvantage : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's conduct is unlawful under this section. Does NOT cover remedies or penalties. -/
-- "It is unlawful for any person to initiate, enter into, negotiate, or consummate any transaction
-- involving residential real property in foreclosure, as defined in Section 1695.1, if such person,
-- by the terms of such transaction, takes unconscionable advantage of the property owner in foreclosure."
-- The four verbs are alternatives, folded into tookPartInTransaction; all three facts are required.
def isUnlawful (c : Case) : Bool :=
  c.tookPartInTransaction && c.involvesResidentialPropertyInForeclosure && c.takesUnconscionableAdvantage

#guard isUnlawful { tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := true } == true
#guard isUnlawful { tookPartInTransaction := false, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := true } == false
#guard isUnlawful { tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := false, takesUnconscionableAdvantage := true } == false
#guard isUnlawful { tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := false } == false
#guard isUnlawful {} == false
#guard isUnlawful { takesUnconscionableAdvantage := true } == false
#guard isUnlawful { tookPartInTransaction := true } == false
#guard isUnlawful { involvesResidentialPropertyInForeclosure := true } == false
#guard isUnlawful { tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three elements (P01): participates in foreclosure transaction and takes unconscionable advantage
#guard (isUnlawful {tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := true} == true)

-- no unconscionable advantage (P01): unconscionable advantage required
#guard (isUnlawful {tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := false} == false)

-- not foreclosure property (P01): must involve residential real property in foreclosure
#guard (isUnlawful {tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := false, takesUnconscionableAdvantage := true} == false)

-- did not take part (P01): must initiate, enter into, negotiate or consummate
#guard (isUnlawful {tookPartInTransaction := false, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := true} == false)

-- only took part (P01): missing two elements
#guard (isUnlawful {tookPartInTransaction := true} == false)

-- only foreclosure (P01): missing two elements
#guard (isUnlawful {involvesResidentialPropertyInForeclosure := true} == false)

-- only advantage (P01): missing two elements
#guard (isUnlawful {takesUnconscionableAdvantage := true} == false)

-- nothing (P01): no elements
#guard (isUnlawful {} == false)

-- all three, decide form (P01): all elements met
#guard (decide (isUnlawful {tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true, takesUnconscionableAdvantage := true} = true))

-- explicit all false (P01): no elements
#guard (isUnlawful {tookPartInTransaction := false, involvesResidentialPropertyInForeclosure := false, takesUnconscionableAdvantage := false} == false)

-- advantage on non-foreclosure, no part (P01): advantage alone is not enough
#guard (!(isUnlawful {tookPartInTransaction := false, involvesResidentialPropertyInForeclosure := false, takesUnconscionableAdvantage := true}))

-- participant in foreclosure, fair terms (P01): fair foreclosure transactions are not unlawful
#guard (!(isUnlawful {tookPartInTransaction := true, involvesResidentialPropertyInForeclosure := true}))

end CaliforniaLaw.CIV.S1695_13
