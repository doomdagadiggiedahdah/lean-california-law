/-!
# Code of Civil Procedure § 402

Status: **passed**

## The law

Stats. 2002, Ch. 806, Sec. 12 (AB 3027, 2001-02 session). In force from 2003-01-01.

**P01** (a) Except as otherwise provided by law:

**P02** (1) A superior court may specify by local rule the locations where certain types of actions or proceedings are to be filed.

**P03** (2) A superior court may specify by local rule the locations where certain types of actions or proceedings are to be heard or tried.

**P04** (3) A superior court may not dismiss a case, and the
clerk may not reject a case for filing, because it is filed, or a person seeks to file it, in a court location other than the location specified by local rule.

**P05** However, the court may transfer the case on its own motion to the proper court location.

**P06** (b) A superior court may transfer an action or proceeding filed in one location to another location of the superior court.

**P07** This section does not affect the authority of the presiding judge to apportion the business of the court as provided by the California Rules of Court.
-/

/-!
## Choices made where the text is open

- The functions return true whenever this section does not bar dismissal or rejection for location (including when the case was filed in the specified location, where no location ground exists). Should they instead be false unless the case is in a non-specified location and other law allows it?
- "Except as otherwise provided by law": I read it as lifting the bar when other law provides otherwise; it does not say what the other law allows.
-/

/-!
## Points a checker marked as unclear or missing

- when other law provides otherwise, the code says dismissal or rejection for location is allowed. The section only lifts its own bar; whether the other law actually permits dismissal depends on that law.
- P02/P03 (local-rule powers), P05 (the court's own-motion transfer to the proper location), P06 (general transfer power) and P07 (the presiding judge's apportionment authority) are not modelled. The code only answers whether wrong location can ground a dismissal or rejection.
-/

namespace CaliforniaLaw.CCP.S402

/-- Facts about a case filed in a superior court. -/
structure Case where
  /-- The case was filed (or a person seeks to file it) in a court location other than the one specified by local rule (P04). -/
  filedInNonSpecifiedLocation : Bool := false
  /-- Other law provides otherwise than this section (P01 "except as otherwise provided by law"). -/
  otherLawProvidesOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- True when the superior court may dismiss the case because of its filing location (P04).
Does NOT cover dismissal for other reasons. -/
-- "(a) Except as otherwise provided by law: ... (3) A superior court may not dismiss a case,
-- ... because it is filed ... in a court location other than the location specified by local rule."
-- Reading: the bar is lifted only when other law provides otherwise; this section itself never
-- grants a power to dismiss for location, so without a wrong location the answer is false.
def courtMayDismissForLocation (c : Case) : Bool :=
  c.filedInNonSpecifiedLocation && c.otherLawProvidesOtherwise

/-- True when the clerk may reject the case for filing because of its filing location (P04).
Does NOT cover rejection for other reasons. -/
-- "... and the clerk may not reject a case for filing, because it is filed, or a person seeks
-- to file it, in a court location other than the location specified by local rule."
def clerkMayRejectForLocation (c : Case) : Bool :=
  c.filedInNonSpecifiedLocation && c.otherLawProvidesOtherwise

#guard courtMayDismissForLocation {} == false
#guard courtMayDismissForLocation { filedInNonSpecifiedLocation := true } == false
#guard courtMayDismissForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := true } == true
#guard courtMayDismissForLocation { otherLawProvidesOtherwise := true } == false
#guard clerkMayRejectForLocation {} == false
#guard clerkMayRejectForLocation { filedInNonSpecifiedLocation := true } == false
#guard clerkMayRejectForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := true } == true
#guard clerkMayRejectForLocation { otherLawProvidesOtherwise := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Court: wrong location, no other law (P04): may not dismiss for location
#guard (courtMayDismissForLocation { filedInNonSpecifiedLocation := true } == false)

-- Clerk: wrong location, no other law (P04): clerk may not reject for location
#guard (clerkMayRejectForLocation { filedInNonSpecifiedLocation := true } == false)

-- Court: wrong location, other law provides otherwise (P01 P04): except as otherwise provided by law
#guard (courtMayDismissForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := true } == true)

-- Clerk: wrong location, other law provides otherwise (P01 P04): except as otherwise provided by law
#guard (clerkMayRejectForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := true } == true)

-- Court: correct location (P04): The case was filed in the location the local rule specifies, so there is no location defect to dismiss for. Nothing in the section allows dismissing a correctly filed case because of where it was filed.
#guard (courtMayDismissForLocation {} == false)

-- Clerk: correct location (P04): The case is being filed in the specified location, so there is no location ground for the clerk to reject it. The section gives the clerk no power to reject a correctly located filing.
#guard (clerkMayRejectForLocation {} == false)

-- Court: correct location, other law (P01 P04): The other-law exception only lifts the ban on dismissing cases filed in the wrong location. It does not create a power to dismiss a case filed in the correct location. Since this case has no location defect, there is still no location ground for dismissal.
#guard (courtMayDismissForLocation { otherLawProvidesOtherwise := true } == false)

-- Clerk: correct location, other law (P01 P04): The exception only limits the ban on rejecting filings made in the wrong location. It gives the clerk no ground to reject a filing made in the correct location, so the clerk still may not reject it for location.
#guard (clerkMayRejectForLocation { otherLawProvidesOtherwise := true } == false)

-- Court explicit false other law (P04): may not dismiss for location
#guard (courtMayDismissForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := false } == false)

-- Clerk explicit false other law (P04): may not reject for location
#guard (clerkMayRejectForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := false } == false)

-- Neither court nor clerk, wrong location (P04): both barred
#guard ((courtMayDismissForLocation { filedInNonSpecifiedLocation := true } || clerkMayRejectForLocation { filedInNonSpecifiedLocation := true }) == false)

-- Both allowed when other law provides (P01 P04): exception lifts the bar
#guard ((courtMayDismissForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := true } && clerkMayRejectForLocation { filedInNonSpecifiedLocation := true, otherLawProvidesOtherwise := true }) == true)

end CaliforniaLaw.CCP.S402
