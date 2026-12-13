/-!
# Vehicle Code § 22404

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation or local authority making a determination of the maximum safe speed upon a bridge, elevated structure, tube, or tunnel shall first make an engineering investigation and shall hold a public hearing.

**P02** Notice of the time and place of the public hearing shall be posted upon the bridge, elevated structure, tube, or tunnel at least five days before the date fixed for the hearing.

**P03** Upon the basis of the investigation and all evidence presented at the hearing, the department or local authority shall determine by order in writing the maximum speed which can be maintained with safety to the bridge, elevated
structure, tube or tunnel.

**P04** Thereupon, the authority having jurisdiction over the bridge, elevated structure, tube, or tunnel shall erect and maintain suitable signs specifying the maximum speed so determined at a distance of not more than 500 feet from each end of the bridge, elevated structure, tube, tunnel, or any approach thereto.
-/

/-!
## Choices made where the text is open

- "Within" the five days: notice posted exactly 5 days before the hearing is treated as enough ("at least five days").
- Signs must exist at both ends; exactly 500 feet is allowed ("not more than 500 feet").
- The header has no fact for whether the sign shows the speed that was determined, or whether the signs were put up after the order ("Thereupon"). Missing fact; not checked.
- The header has no fact for who made the determination (Department or local authority) or whether notice was posted on the structure itself. Not checked.
- Whether a defective procedure makes the later determination void is not stated in the text and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says the investigation must come 'first'. The code doesn't model the order of the investigation, the hearing and the order. P03's requirement that the order be based on the investigation and the hearing evidence is folded into a single boolean.
- whether notice was posted 'upon' the structure itself (P02), and the duty to 'maintain' the signs (P04), are not modeled separately.
-/

namespace CaliforniaLaw.VEH.S22404

/-- Facts about a determination of maximum safe speed on a bridge, elevated structure, tube, or tunnel (P01-P04). -/
structure Case where
  /-- True if an engineering investigation was made first (P01). -/
  engineeringInvestigationDone : Bool := false
  /-- True if a public hearing was held (P01). -/
  publicHearingHeld : Bool := false
  /-- Days before the hearing date that notice of time and place was posted upon the structure; none if not posted (P02). -/
  noticePostedDaysBeforeHearing : Option Nat := none
  /-- True if the maximum speed was determined by written order based on the investigation and hearing evidence (P03). -/
  writtenOrderIssued : Bool := false
  /-- Distance in feet of the speed sign from one end of the structure (or an approach to it); none if no sign there (P04). -/
  signDistanceEndAFeet : Option Nat := none
  /-- Distance in feet of the speed sign from the other end of the structure (or an approach to it); none if no sign there (P04). -/
  signDistanceEndBFeet : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the determination procedure was complied with: investigation, hearing, notice posted at least five days before, and written order. -/
-- "shall first make an engineering investigation and shall hold a public hearing. Notice ... shall be posted upon the
-- bridge ... at least five days before the date fixed for the hearing. ... shall determine by order in writing the maximum speed"
def determinationProcedureValid (c : Case) : Bool :=
  c.engineeringInvestigationDone && c.publicHearingHeld &&
  (match c.noticePostedDaysBeforeHearing with
   | some n => decide (5 ≤ n)
   | none => false) &&
  c.writtenOrderIssued

/-- True if signs specifying the speed are erected at each end, each not more than 500 feet from that end or an approach. -/
-- "shall erect and maintain suitable signs specifying the maximum speed so determined at a distance of not more than 500 feet
-- from each end of the bridge ... or any approach thereto."
-- Reading: a sign is needed at both ends; exactly 500 feet is allowed.
def signsCompliant (c : Case) : Bool :=
  let ok : Option Nat → Bool := fun o =>
    match o with
    | some n => decide (n ≤ 500)
    | none => false
  ok c.signDistanceEndAFeet && ok c.signDistanceEndBFeet

def goodProc : Case :=
  { engineeringInvestigationDone := true, publicHearingHeld := true,
    noticePostedDaysBeforeHearing := some 5, writtenOrderIssued := true }

#guard determinationProcedureValid goodProc == true
#guard determinationProcedureValid { goodProc with noticePostedDaysBeforeHearing := some 4 } == false
#guard determinationProcedureValid { goodProc with noticePostedDaysBeforeHearing := some 6 } == true
#guard determinationProcedureValid { goodProc with noticePostedDaysBeforeHearing := none } == false
#guard determinationProcedureValid { goodProc with engineeringInvestigationDone := false } == false
#guard determinationProcedureValid { goodProc with publicHearingHeld := false } == false
#guard determinationProcedureValid { goodProc with writtenOrderIssued := false } == false
#guard signsCompliant { signDistanceEndAFeet := some 500, signDistanceEndBFeet := some 500 } == true
#guard signsCompliant { signDistanceEndAFeet := some 501, signDistanceEndBFeet := some 500 } == false
#guard signsCompliant { signDistanceEndAFeet := some 499, signDistanceEndBFeet := some 0 } == true
#guard signsCompliant { signDistanceEndAFeet := some 100, signDistanceEndBFeet := none } == false
#guard signsCompliant {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice exactly 5 days (P01 P02 P03): at least five days
#guard (determinationProcedureValid { engineeringInvestigationDone := true, publicHearingHeld := true, noticePostedDaysBeforeHearing := some 5, writtenOrderIssued := true } == true)

-- notice 4 days (P02): under five days
#guard (determinationProcedureValid { engineeringInvestigationDone := true, publicHearingHeld := true, noticePostedDaysBeforeHearing := some 4, writtenOrderIssued := true } == false)

-- notice 6 days (P02): over five days
#guard (determinationProcedureValid { engineeringInvestigationDone := true, publicHearingHeld := true, noticePostedDaysBeforeHearing := some 6, writtenOrderIssued := true } == true)

-- notice not posted (P02): notice required
#guard (determinationProcedureValid { engineeringInvestigationDone := true, publicHearingHeld := true, noticePostedDaysBeforeHearing := none, writtenOrderIssued := true } == false)

-- no investigation (P01): investigation required
#guard (determinationProcedureValid { engineeringInvestigationDone := false, publicHearingHeld := true, noticePostedDaysBeforeHearing := some 10, writtenOrderIssued := true } == false)

-- no hearing (P01): hearing required
#guard (determinationProcedureValid { engineeringInvestigationDone := true, publicHearingHeld := false, noticePostedDaysBeforeHearing := some 10, writtenOrderIssued := true } == false)

-- no written order (P03): order in writing required
#guard (determinationProcedureValid { engineeringInvestigationDone := true, publicHearingHeld := true, noticePostedDaysBeforeHearing := some 10, writtenOrderIssued := false } == false)

-- nothing done (P01): nothing done
#guard (determinationProcedureValid {} == false)

-- signs at 500 both ends (P04): not more than 500 feet
#guard (signsCompliant { signDistanceEndAFeet := some 500, signDistanceEndBFeet := some 500 } == true)

-- sign at 501 (P04): over 500 feet
#guard (signsCompliant { signDistanceEndAFeet := some 501, signDistanceEndBFeet := some 100 } == false)

-- sign B at 501 (P04): over 500 feet
#guard (signsCompliant { signDistanceEndAFeet := some 100, signDistanceEndBFeet := some 501 } == false)

-- signs at 499 and 0 (P04): within 500 feet
#guard (signsCompliant { signDistanceEndAFeet := some 499, signDistanceEndBFeet := some 0 } == true)

-- one end missing sign (P04): each end needs a sign
#guard (signsCompliant { signDistanceEndAFeet := some 100, signDistanceEndBFeet := none } == false)

-- no signs (P04): no signs
#guard (signsCompliant {} == false)

end CaliforniaLaw.VEH.S22404
