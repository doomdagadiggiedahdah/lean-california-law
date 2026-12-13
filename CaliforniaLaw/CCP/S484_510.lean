/-!
# Code of Civil Procedure § 484.510

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) At any time after a right to attach order has been issued under Article 1 (commencing with Section 484.010) or after the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order, the plaintiff may apply for a writ of attachment under this article by filing an application which meets the requirements of Section 484.320 with the court in which the action is brought.

**P02** (b) The application shall be accompanied by an affidavit showing that the property sought to be attached is not exempt from attachment.

**P03** Such affidavit may be based on the
affiant’s information and belief.
-/

/-!
## Points a checker marked as unclear or missing

- No fact records whether the application was filed after the trigger ('at any time after'). The code treats the trigger having occurred as enough.
-/

namespace CaliforniaLaw.CCP.S484_510

/-- Facts about a plaintiff's application for a writ of attachment (P01-P03). -/
structure Case where
  /-- A right to attach order has been issued under Article 1 (P01). -/
  rightToAttachOrderIssued : Bool := false
  /-- The court has found under Section 485.240 that plaintiff is entitled to a right to attach order (P01). -/
  courtFoundEntitled : Bool := false
  /-- The application meets the requirements of Section 484.320 (P01). -/
  meetsSection484320 : Bool := false
  /-- The application is filed with the court in which the action is brought (P01). -/
  filedInActionCourt : Bool := false
  /-- The application is accompanied by an affidavit showing the property is not exempt from attachment (P02). -/
  affidavitAttached : Bool := false
  /-- The affidavit is based on the affiant's information and belief (P03). Allowed; does not change the answer. -/
  affidavitOnInformationAndBelief : Bool := false
  deriving DecidableEq, Repr

/-- True if the application for a writ of attachment satisfies this section (timing, filing, affidavit). Does not cover whether the writ is granted. -/
-- P01: "At any time after a right to attach order has been issued under Article 1 ... or after the court has
-- found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order, the plaintiff may
-- apply for a writ of attachment ... by filing an application which meets the requirements of Section 484.320
-- with the court in which the action is brought."
-- P02: "The application shall be accompanied by an affidavit showing that the property sought to be attached is
-- not exempt from attachment."
-- P03: "Such affidavit may be based on the affiant's information and belief." (no effect on the answer)
def applicationProper (c : Case) : Bool :=
  (c.rightToAttachOrderIssued || c.courtFoundEntitled) && c.meetsSection484320
    && c.filedInActionCourt && c.affidavitAttached

#guard applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == true
#guard applicationProper { courtFoundEntitled := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == true
#guard applicationProper { rightToAttachOrderIssued := true, courtFoundEntitled := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == true
#guard applicationProper { meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == false
#guard applicationProper { rightToAttachOrderIssued := true, filedInActionCourt := true, affidavitAttached := true } == false
#guard applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, affidavitAttached := true } == false
#guard applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true } == false
#guard applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true, affidavitOnInformationAndBelief := true } == true
#guard applicationProper {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order issued, all filing parts (P01 P02): after order issued, proper application with affidavit
#guard (applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == true)

-- court found entitled, all filing parts (P01 P02): either the order or the 485.240 finding
#guard (applicationProper { courtFoundEntitled := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == true)

-- both order and finding (P01 P02): timing met
#guard (applicationProper { rightToAttachOrderIssued := true, courtFoundEntitled := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == true)

-- neither order nor finding (P01): may apply only after order or finding
#guard (applicationProper { meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true } == false)

-- does not meet 484.320 (P01): application must meet 484.320
#guard (applicationProper { rightToAttachOrderIssued := true, filedInActionCourt := true, affidavitAttached := true } == false)

-- filed in wrong court (P01): must be filed with the court in which the action is brought
#guard (applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, affidavitAttached := true } == false)

-- no affidavit (P02): shall be accompanied by affidavit
#guard (applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true } == false)

-- affidavit on information and belief, order (P02 P03): affidavit may be based on information and belief
#guard (applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true, affidavitOnInformationAndBelief := true } == true)

-- affidavit on information and belief, finding (P01 P03): belief-based affidavit allowed
#guard (applicationProper { courtFoundEntitled := true, meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true, affidavitOnInformationAndBelief := true } == true)

-- belief flag but no affidavit (P02): no affidavit accompanies application
#guard (applicationProper { rightToAttachOrderIssued := true, meetsSection484320 := true, filedInActionCourt := true, affidavitOnInformationAndBelief := true } == false)

-- nothing (P01): no requirement met
#guard (applicationProper {} == false)

-- no timing, belief affidavit (P01): no order or finding
#guard (applicationProper { meetsSection484320 := true, filedInActionCourt := true, affidavitAttached := true, affidavitOnInformationAndBelief := true } == false)

-- finding, no affidavit (P02): affidavit required
#guard (applicationProper { courtFoundEntitled := true, meetsSection484320 := true, filedInActionCourt := true } == false)

end CaliforniaLaw.CCP.S484_510
