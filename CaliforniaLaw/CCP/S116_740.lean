/-!
# Code of Civil Procedure § 116.740

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 22 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) If the defendant was not properly served as required by Section 116.330 or 116.340 and did not appear at the hearing in the small claims court, the defendant may file a motion to vacate the judgment with the clerk of the small claims court.

**P02** The motion shall be accompanied by a supporting declaration, and shall be filed within 180 days after the defendant discovers or should have discovered that judgment was entered against the defendant.

**P03** (b) The court may order that the enforcement of the judgment shall be suspended pending a hearing and determination of the
motion to vacate the judgment.

**P04** (c) Upon a showing of good cause, the court may grant the motion to vacate the judgment.

**P05** If the plaintiff is not present, the court shall hear the motion in the plaintiff’s absence.

**P06** (d) Subdivisions (d), (e), and (f) of Section 116.730 apply to any motion to vacate a judgment.
-/

/-!
## Choices made where the text is open

- Is the 180th day still timely? Modelled as yes ("within 180 days").
- Good cause is taken as a fact; what counts as good cause is for the court.
- Whether "properly served" is judged only under Sections 116.330 and 116.340 is taken as given in the flag.
-/

/-!
## Points a checker marked as unclear or missing

- daysFromDiscoveryToFiling is a single count standing for 'discovers or should have discovered'. The caller has to count from the earlier of the two dates.
- P03 (suspending enforcement) and P06 (the cross-reference to 116.730(d)-(f)) are not modeled.
-/

namespace CaliforniaLaw.CCP.S116_740

structure Case where
  /-- The defendant was not properly served as required by Section 116.330 or 116.340 (P01). -/
  notProperlyServed : Bool := false
  /-- The defendant appeared at the small claims hearing (P01). -/
  appearedAtHearing : Bool := false
  /-- The motion was accompanied by a supporting declaration (P02). -/
  hasDeclaration : Bool := false
  /-- Days from when the defendant discovered or should have discovered the judgment to filing of the motion (P02). -/
  daysFromDiscoveryToFiling : Nat := 0
  /-- Good cause has been shown (P04). -/
  goodCauseShown : Bool := false
  deriving DecidableEq, Repr

/-- Whether the small claims court has power to grant the motion to vacate the judgment: the defendant was not properly
served and did not appear, the motion has a declaration and was filed within 180 days of discovery, and good cause is
shown. `true` means the court may grant it (it is discretionary). Does NOT cover suspension of enforcement or Section 116.730. -/
-- "If the defendant was not properly served ... and did not appear at the hearing ..., the defendant may file a motion to
-- vacate ... The motion shall be accompanied by a supporting declaration, and shall be filed within 180 days after the
-- defendant discovers or should have discovered that judgment was entered ... Upon a showing of good cause, the court may
-- grant the motion"
-- Reading: day 180 is still timely.
def courtMayGrant (c : Case) : Bool :=
  c.notProperlyServed && !c.appearedAtHearing && c.hasDeclaration
  && c.daysFromDiscoveryToFiling ≤ 180 && c.goodCauseShown

def ok : Case :=
  { notProperlyServed := true, hasDeclaration := true, goodCauseShown := true, daysFromDiscoveryToFiling := 180 }

#guard courtMayGrant ok == true
#guard courtMayGrant { ok with daysFromDiscoveryToFiling := 181 } == false
#guard courtMayGrant { ok with daysFromDiscoveryToFiling := 179 } == true
#guard courtMayGrant { ok with daysFromDiscoveryToFiling := 0 } == true
#guard courtMayGrant { ok with notProperlyServed := false } == false
#guard courtMayGrant { ok with appearedAtHearing := true } == false
#guard courtMayGrant { ok with hasDeclaration := false } == false
#guard courtMayGrant { ok with goodCauseShown := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, day 180 (P01 P02 P04): within 180 days
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := true, daysFromDiscoveryToFiling := 180, goodCauseShown := true } == true)

-- day 181 (P02): late
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := true, daysFromDiscoveryToFiling := 181, goodCauseShown := true } == false)

-- day 179 (P02): in time
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := true, daysFromDiscoveryToFiling := 179, goodCauseShown := true } == true)

-- day 0 (P02): in time
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := true, daysFromDiscoveryToFiling := 0, goodCauseShown := true } == true)

-- day 1 (P02): in time
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := true, daysFromDiscoveryToFiling := 1, goodCauseShown := true } == true)

-- properly served (P01): requires improper service
#guard (courtMayGrant { notProperlyServed := false, hasDeclaration := true, daysFromDiscoveryToFiling := 10, goodCauseShown := true } == false)

-- appeared at hearing (P01): requires non-appearance
#guard (courtMayGrant { notProperlyServed := true, appearedAtHearing := true, hasDeclaration := true, daysFromDiscoveryToFiling := 10, goodCauseShown := true } == false)

-- no declaration (P02): declaration required
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := false, daysFromDiscoveryToFiling := 10, goodCauseShown := true } == false)

-- no good cause (P04): good cause required
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := true, daysFromDiscoveryToFiling := 10, goodCauseShown := false } == false)

-- served and appeared (P01): both fail
#guard (courtMayGrant { notProperlyServed := false, appearedAtHearing := true, hasDeclaration := true, daysFromDiscoveryToFiling := 10, goodCauseShown := true } == false)

-- late and no declaration (P02): both fail
#guard (courtMayGrant { notProperlyServed := true, hasDeclaration := false, daysFromDiscoveryToFiling := 181, goodCauseShown := true } == false)

-- defaults (P01): nothing shown
#guard (courtMayGrant {} == false)

end CaliforniaLaw.CCP.S116_740
