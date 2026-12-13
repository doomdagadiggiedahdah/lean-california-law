/-!
# Code of Civil Procedure § 485.230

Status: **passed**

## The law

Stats. 2004, Ch. 182, Sec. 10 (AB 3081, 2003-04 session). In force from 2005-07-01.

**P01** Where a right to attach order has been issued by the court, a plaintiff may discover, through any means provided for by, and subject to the protections included in, Title 4 (commencing with Section 2016.010) of Part 4, the identity, location, and value of property in which the defendant has an interest.
-/

/-!
## Choices made where the text is open

- The section grants a permission; it does not say discovery is forbidden without an order. The rule reads it as permitted only when all three facts hold, and says nothing about other discovery rights.
- Whether the "protections" of Title 4 can still block a particular request is left to a person; the rule only answers the grant.
-/

namespace CaliforniaLaw.CCP.S485_230

/-- Facts for CCP 485.230 (discovery after a right to attach order). -/
structure Case where
  /-- P01: the court has issued a right to attach order in the plaintiff's action. -/
  rightToAttachOrderIssued : Bool := false
  /-- P01: the discovery sought is about the identity, location, or value of property in which the defendant has an interest. -/
  aboutDefendantPropertyInterest : Bool := false
  /-- P01: the discovery uses a means provided in Title 4 (Section 2016.010 ff.) of Part 4 of the Code of Civil Procedure. -/
  usesTitle4Means : Bool := false
  deriving DecidableEq, Repr

/-- Whether the plaintiff may discover the identity, location and value of the defendant's property under P01 (true = permitted). Does NOT cover whether a particular discovery request is protected by Title 4 limits (those protections still apply), or any other discovery rights. -/
-- "Where a right to attach order has been issued by the court, a plaintiff may discover,
-- through any means provided for by, and subject to the protections included in, Title 4
-- ..., the identity, location, and value of property in which the defendant has an interest."
-- All three facts must hold.
def plaintiffMayDiscover (c : Case) : Bool :=
  c.rightToAttachOrderIssued && c.aboutDefendantPropertyInterest && c.usesTitle4Means

#guard plaintiffMayDiscover { rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true, usesTitle4Means := true }
#guard !(plaintiffMayDiscover { aboutDefendantPropertyInterest := true, usesTitle4Means := true })
#guard !(plaintiffMayDiscover { rightToAttachOrderIssued := true, usesTitle4Means := true })
#guard !(plaintiffMayDiscover { rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true })
#guard !(plaintiffMayDiscover {})
#guard !(plaintiffMayDiscover { rightToAttachOrderIssued := true })
#guard !(plaintiffMayDiscover { usesTitle4Means := true })
#guard !(plaintiffMayDiscover { aboutDefendantPropertyInterest := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order, property, Title 4 means (P01): all conditions met
#guard (plaintiffMayDiscover {rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true, usesTitle4Means := true} == true)

-- no order (P01): requires a right to attach order
#guard (plaintiffMayDiscover {rightToAttachOrderIssued := false, aboutDefendantPropertyInterest := true, usesTitle4Means := true} == false)

-- not about defendant's property (P01): only identity, location, value of property of defendant
#guard (plaintiffMayDiscover {rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := false, usesTitle4Means := true} == false)

-- not using Title 4 means (P01): through means provided by Title 4
#guard (plaintiffMayDiscover {rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true, usesTitle4Means := false} == false)

-- order only (P01): missing subject and means
#guard (plaintiffMayDiscover {rightToAttachOrderIssued := true} == false)

-- property only (P01): missing order and means
#guard (plaintiffMayDiscover {aboutDefendantPropertyInterest := true} == false)

-- Title 4 only (P01): missing order and subject
#guard (plaintiffMayDiscover {usesTitle4Means := true} == false)

-- nothing (P01): no conditions met
#guard (plaintiffMayDiscover {} == false)

-- all met, negated form (P01): all conditions met
#guard ((!(plaintiffMayDiscover {rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true, usesTitle4Means := true})) == false)

-- all met vs no order differ (P01): the order is required
#guard ((plaintiffMayDiscover {rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true, usesTitle4Means := true} != plaintiffMayDiscover {rightToAttachOrderIssued := false, aboutDefendantPropertyInterest := true, usesTitle4Means := true}) == true)

-- all met, decide form (P01): all conditions met
#guard (decide (plaintiffMayDiscover {rightToAttachOrderIssued := true, aboutDefendantPropertyInterest := true, usesTitle4Means := true} = true))

-- no order, decide form (P01): requires a right to attach order
#guard (decide (plaintiffMayDiscover {rightToAttachOrderIssued := false, aboutDefendantPropertyInterest := true, usesTitle4Means := true} = false))

end CaliforniaLaw.CCP.S485_230
