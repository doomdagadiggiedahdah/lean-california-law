/-!
# Code of Civil Procedure § 337.5

Status: **passed**

## The law

Stats. 2010, Ch. 719, Sec. 7 (SB 856, 2009-10 session). In force from 2010-10-19.

**P01** Within 10 years:
(a) An action upon any general obligation bonds or coupons, not secured in whole or in part by a lien on real property, issued by any county, city and county, municipal corporation, district (including school districts), or other political subdivision of the State of California.

**P02** (b) An action upon a judgment or decree of any court of the United States or of any state within the United States.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say when the 10-year period starts, and the code models only its length. That matches the text.
-/

namespace CaliforniaLaw.CCP.S337_5

/-- Kind of action brought (P01, P02). -/
inductive ActionKind where
  /-- An action upon general obligation bonds or coupons (P01). -/
  | bondOrCoupon
  /-- An action upon a judgment or decree of a court (P02). -/
  | judgment
  /-- Any other kind of action. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of court that rendered a judgment or decree (P02). -/
inductive CourtKind where
  /-- A court of the United States. -/
  | federal
  /-- A court of any state within the United States (including California). -/
  | stateCourt
  /-- Any other court (for example a foreign-country court). -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- What kind of action is brought (P01, P02). -/
  kind : ActionKind := ActionKind.other
  /-- Bond case (P01): the bonds or coupons are general obligation bonds. -/
  isGeneralObligation : Bool := false
  /-- Bond case (P01): the bonds or coupons are secured in whole or in part by a lien on real property. -/
  securedByRealPropertyLien : Bool := false
  /-- Bond case (P01): the issuer is a California county, city and county, municipal corporation, district (including school district), or other political subdivision of the State of California. -/
  issuerIsCaliforniaPoliticalSubdivision : Bool := false
  /-- Judgment case (P02): which kind of court rendered the judgment or decree. -/
  court : CourtKind := CourtKind.other
  deriving DecidableEq, Repr

/-- Number of years allowed to bring the action under this section (P01, P02). `none` means this section sets no period for the action. It does NOT say when the period starts running, nor any tolling or other limit. -/
-- "Within 10 years: (a) An action upon any general obligation bonds or coupons, not secured in
-- whole or in part by a lien on real property, issued by any county, ... or other political
-- subdivision of the State of California. (b) An action upon a judgment or decree of any court
-- of the United States or of any state within the United States."
def limitYears (c : Case) : Option Nat :=
  match c.kind with
  | ActionKind.bondOrCoupon =>
    if c.isGeneralObligation && !c.securedByRealPropertyLien
        && c.issuerIsCaliforniaPoliticalSubdivision then some 10 else none
  | ActionKind.judgment =>
    match c.court with
    | CourtKind.federal => some 10
    | CourtKind.stateCourt => some 10
    | CourtKind.other => none
  | ActionKind.other => none

#guard limitYears ({ kind := ActionKind.bondOrCoupon, isGeneralObligation := true, issuerIsCaliforniaPoliticalSubdivision := true } : Case) == some 10
#guard limitYears ({ kind := ActionKind.bondOrCoupon, isGeneralObligation := true, securedByRealPropertyLien := true, issuerIsCaliforniaPoliticalSubdivision := true } : Case) == none
#guard limitYears ({ kind := ActionKind.bondOrCoupon, isGeneralObligation := false, issuerIsCaliforniaPoliticalSubdivision := true } : Case) == none
#guard limitYears ({ kind := ActionKind.bondOrCoupon, isGeneralObligation := true, issuerIsCaliforniaPoliticalSubdivision := false } : Case) == none
#guard limitYears ({ kind := ActionKind.judgment, court := CourtKind.federal } : Case) == some 10
#guard limitYears ({ kind := ActionKind.judgment, court := CourtKind.stateCourt } : Case) == some 10
#guard limitYears ({ kind := ActionKind.judgment, court := CourtKind.other } : Case) == none
#guard limitYears ({ kind := ActionKind.other, court := CourtKind.federal } : Case) == none
#guard limitYears ({} : Case) == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unsecured GO bond of CA subdivision (P01): within 10 years
#guard (limitYears {kind := ActionKind.bondOrCoupon, isGeneralObligation := true, securedByRealPropertyLien := false, issuerIsCaliforniaPoliticalSubdivision := true} == some 10)

-- GO bond secured by real property lien (P01): not secured in whole or in part by a lien required
#guard (limitYears {kind := ActionKind.bondOrCoupon, isGeneralObligation := true, securedByRealPropertyLien := true, issuerIsCaliforniaPoliticalSubdivision := true} == (none : Option Nat))

-- non-GO bond (P01): only general obligation bonds
#guard (limitYears {kind := ActionKind.bondOrCoupon, isGeneralObligation := false, securedByRealPropertyLien := false, issuerIsCaliforniaPoliticalSubdivision := true} == (none : Option Nat))

-- bond issuer not CA subdivision (P01): issuer must be a California political subdivision
#guard (limitYears {kind := ActionKind.bondOrCoupon, isGeneralObligation := true, securedByRealPropertyLien := false, issuerIsCaliforniaPoliticalSubdivision := false} == (none : Option Nat))

-- bond issuer not CA, court federal irrelevant (P01): court kind only matters for judgment actions
#guard (limitYears {kind := ActionKind.bondOrCoupon, isGeneralObligation := true, securedByRealPropertyLien := false, issuerIsCaliforniaPoliticalSubdivision := false, court := CourtKind.federal} == (none : Option Nat))

-- good bond, court field other (P01): court field irrelevant to bond action
#guard (limitYears {kind := ActionKind.bondOrCoupon, isGeneralObligation := true, securedByRealPropertyLien := false, issuerIsCaliforniaPoliticalSubdivision := true, court := CourtKind.other} == some 10)

-- federal court judgment (P02): court of the United States
#guard (limitYears {kind := ActionKind.judgment, court := CourtKind.federal} == some 10)

-- state court judgment (P02): court of any state within the United States
#guard (limitYears {kind := ActionKind.judgment, court := CourtKind.stateCourt} == some 10)

-- foreign court judgment (P02): not a US or state court
#guard (limitYears {kind := ActionKind.judgment, court := CourtKind.other} == (none : Option Nat))

-- judgment action with bond facts, foreign court (P01 P02): bond facts irrelevant to a judgment action
#guard (limitYears {kind := ActionKind.judgment, court := CourtKind.other, isGeneralObligation := true, issuerIsCaliforniaPoliticalSubdivision := true} == (none : Option Nat))

-- other action (P01 P02): section sets no period
#guard (limitYears {kind := ActionKind.other} == (none : Option Nat))

-- other action with all qualifying facts (P01 P02): not an action on a bond or judgment
#guard (limitYears {kind := ActionKind.other, isGeneralObligation := true, issuerIsCaliforniaPoliticalSubdivision := true, court := CourtKind.federal} == (none : Option Nat))

end CaliforniaLaw.CCP.S337_5
