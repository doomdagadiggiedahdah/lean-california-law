/-!
# Business and Professions Code § 17078

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** If it appears to the court upon any application for a temporary restraining order, or upon the hearing of any order to show cause why a preliminary injunction should not be issued, or upon the hearing of any motion for a preliminary injunction, or if the court shall find, in any such action, that any defendant therein is violating, or has violated, this chapter, then the court shall enjoin the defendant from doing all acts which are prohibited by the section, or sections, of which any provision thereof is being violated, or has been violated, by the defendant.
-/

/-!
## Choices made where the text is open

- Does "the court shall enjoin" leave the court any discretion once a violation appears? Read as mandatory (plainest reading).
- "Appears to the court" at a TRO or hearing stage is a lower standard than a finding; modelled as the same single fact violationShown.
- The scope of "all acts which are prohibited by the section" is left to the court; modelled only as a count of sections.
- Whether an injunction is required when a violation is shown but the number of violated sections is recorded as 0.
-/

/-!
## Points a checker marked as unclear or missing

- the four triggering occasions (TRO application, OSC hearing, PI motion, finding in the action) are merged into one Bool inQualifyingProceeding defaulting to true; fine because each alone suffices.
- scope is only a count of violated sections; the code cannot show that the injunction covers every act prohibited by each violated section and not just the violated provision.
-/

namespace CaliforniaLaw.BPC.S17078

/-- Facts about an injunction under this chapter (BPC 17078). -/
structure Case where
  /-- The action is brought under this chapter and the court is at an application for a temporary restraining order, an order-to-show-cause hearing, a preliminary injunction hearing, or is making findings in the action (P01). -/
  inQualifyingProceeding : Bool := true
  /-- It appears to the court, or the court finds, that the defendant is violating or has violated this chapter (P01). -/
  violationShown : Bool := false
  /-- Number of distinct sections of the chapter the defendant is violating or has violated (P01). -/
  violatedSectionCount : Nat := 0
  deriving DecidableEq, Repr

-- "If it appears to the court upon any application for a temporary restraining order, ... or if the
-- court shall find, in any such action, that any defendant therein is violating, or has violated,
-- this chapter, then the court shall enjoin the defendant ..."
-- Plainest reading: a qualifying proceeding plus a shown violation makes the injunction mandatory.
/-- Whether the court must enjoin the defendant (P01). Does NOT cover the terms of any bond or the final judgment. -/
def mustEnjoin (c : Case) : Bool :=
  c.inQualifyingProceeding && c.violationShown

-- "...enjoin the defendant from doing all acts which are prohibited by the section, or sections,
-- of which any provision thereof is being violated, or has been violated"
/-- Number of violated sections whose prohibited acts the court must enjoin (P01); 0 if no injunction is required. -/
def sectionsToEnjoin (c : Case) : Nat :=
  if mustEnjoin c then c.violatedSectionCount else 0

#guard mustEnjoin { violationShown := true } = true
#guard mustEnjoin { violationShown := false } = false
#guard mustEnjoin { inQualifyingProceeding := false, violationShown := true } = false
#guard mustEnjoin {} = false
#guard sectionsToEnjoin { violationShown := true, violatedSectionCount := 3 } = 3
#guard sectionsToEnjoin { violationShown := true, violatedSectionCount := 1 } = 1
#guard sectionsToEnjoin { violationShown := true, violatedSectionCount := 0 } = 0
#guard sectionsToEnjoin { violationShown := false, violatedSectionCount := 3 } = 0
#guard sectionsToEnjoin { inQualifyingProceeding := false, violationShown := true, violatedSectionCount := 2 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation shown in qualifying proceeding (P01): court shall enjoin
#guard (mustEnjoin { violationShown := true, violatedSectionCount := 1 } == true)

-- no violation shown (P01): needs violation
#guard (mustEnjoin { violationShown := false, violatedSectionCount := 0 } == false)

-- not a qualifying proceeding (P01): only in listed proceedings
#guard (mustEnjoin { inQualifyingProceeding := false, violationShown := true, violatedSectionCount := 1 } == false)

-- neither condition (P01): no violation, no proceeding
#guard (mustEnjoin { inQualifyingProceeding := false } == false)

-- one section enjoined (P01): acts prohibited by the violated section
#guard (sectionsToEnjoin { violationShown := true, violatedSectionCount := 1 } == 1)

-- three sections enjoined (P01): all violated sections
#guard (sectionsToEnjoin { violationShown := true, violatedSectionCount := 3 } == 3)

-- sections but no violation shown (P01): no injunction required
#guard (sectionsToEnjoin { violationShown := false, violatedSectionCount := 3 } == 0)

-- sections but not qualifying proceeding (P01): no injunction required
#guard (sectionsToEnjoin { inQualifyingProceeding := false, violationShown := true, violatedSectionCount := 2 } == 0)

-- default case (P01): no violation
#guard (sectionsToEnjoin ({} : Case) == 0)

-- two sections ongoing (P01): is violating or has violated
#guard (mustEnjoin { violationShown := true, violatedSectionCount := 2 } == true)

-- two sections count (P01): each violated section
#guard (sectionsToEnjoin { violationShown := true, violatedSectionCount := 2 } == 2)

-- default must not enjoin (P01): no violation shown
#guard (mustEnjoin ({} : Case) == false)

end CaliforniaLaw.BPC.S17078
