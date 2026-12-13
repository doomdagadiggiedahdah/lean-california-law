/-!
# Labor Code § 206.5

Status: **passed**

## The law

Stats. 2008, Ch. 224, Sec. 1 (AB 2075, 2007-08 session). In force from 2009-01-01.

**P01** (a) An employer shall not require the execution of a release of a claim or right on account of wages due, or to become due, or made as an advance on wages to be earned, unless payment of those wages has been made.

**P02** A release required or executed in violation of the provisions of this section shall be null and void as between the employer and the employee.

**P03** Violation of this section by the employer is a misdemeanor.

**P04** (b) For purposes of this section, “execution of a release” includes requiring an employee, as a condition of being paid, to execute a statement of the hours he or she worked during a pay period which the employer knows to be false.
-/

/-!
## Choices made where the text is open

- P04: a known-false hours statement required "as a condition of being paid" implies the wages were not yet paid. I treat it like any other release, so it is a violation only if the wages were not all paid beforehand (following the header). Is that intended?
- P02 "required or executed in violation": a release the employee executed without the employer requiring it is not modelled (the header has no fact for it); release_void follows employer_violates.
- P01 "unless payment of those wages has been made": read as full payment before the release is required; partial payment does not satisfy it (as the header says).
- P03 misdemeanor is not modelled.
- A known-false hours statement required "as a condition of being paid" when all wages were already paid beforehand: the two facts conflict, so whether that is a violation is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P02 voids a release 'required or executed' in violation; a release executed without being required is not a violation of P01, so treating void == violation is a fair reading.
- P03 (misdemeanor) is not modeled as a separate output, though it follows from employer_violates.
-/

namespace CaliforniaLaw.LAB.S206_5

/-- Facts about an employer requiring a release (LAB 206.5). -/
structure Case where
  /-- True if the release was required or executed on or after January 1, 2009. If false this version of the section does not apply (header). -/
  requiredOnOrAfter2009 : Bool := true
  /-- The employer required execution of a release of a claim or right on account of wages due, to become due, or advanced on wages to be earned (P01). -/
  releaseRequired : Bool := false
  /-- True only if ALL of those wages (in full, not partly) had already been paid BEFORE the release was required. Payment made later, or in exchange for the release, or only for part of the wages (for example only the hours on a false statement), is false (P01). -/
  allWagesPaidBeforeRelease : Bool := false
  /-- The employer required the employee, as a condition of being paid, to execute a statement of hours worked in a pay period which the employer knows to be false (P04). -/
  requiredKnownFalseHoursStatement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer violated this section: required a release (including a known-false hours statement as condition of pay, P04) when the wages had not all been paid beforehand (P01). False if before 2009. Does NOT cover other law or the penalty. -/
/- P01 "An employer shall not require the execution of a release of a claim or right on account of wages due, or to become due, or made as an advance on wages to be earned, unless payment of those wages has been made."
   P04 "'execution of a release' includes requiring an employee, as a condition of being paid, to execute a statement of the hours he or she worked during a pay period which the employer knows to be false." -/
def employer_violates (c : Case) : Bool :=
  c.requiredOnOrAfter2009 &&
  (c.releaseRequired || c.requiredKnownFalseHoursStatement) &&
  !c.allWagesPaidBeforeRelease

/-- Whether the release is null and void as between employer and employee (P02): true when it was required or executed in violation of this section. -/
/- P02 "A release required or executed in violation of the provisions of this section shall be null and void as between the employer and the employee." -/
def release_void (c : Case) : Bool := employer_violates c

#guard !employer_violates { }
#guard employer_violates { releaseRequired := true }
#guard !employer_violates { releaseRequired := true, allWagesPaidBeforeRelease := true }
#guard !employer_violates { releaseRequired := true, requiredOnOrAfter2009 := false }
#guard employer_violates { requiredKnownFalseHoursStatement := true }
#guard !employer_violates { requiredKnownFalseHoursStatement := true, requiredOnOrAfter2009 := false }
#guard release_void { releaseRequired := true }
#guard !release_void { releaseRequired := true, allWagesPaidBeforeRelease := true }
#guard !release_void { }
#guard employer_violates { releaseRequired := true, requiredKnownFalseHoursStatement := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- release required, wages unpaid (P01): release required before payment
#guard (employer_violates { releaseRequired := true, allWagesPaidBeforeRelease := false } == true)

-- release required, wages paid (P01): payment of those wages has been made
#guard (employer_violates { releaseRequired := true, allWagesPaidBeforeRelease := true } == false)

-- nothing required (P01): no release required
#guard (employer_violates {} == false)

-- known-false hours statement, unpaid (P01 P04): false hours statement as condition of pay is execution of a release
#guard (employer_violates { requiredKnownFalseHoursStatement := true } == true)

-- both release and false statement, unpaid (P01 P04): either way a release before payment
#guard (employer_violates { releaseRequired := true, requiredKnownFalseHoursStatement := true } == true)

-- release before 2009 (P01): this version not in force
#guard (employer_violates { requiredOnOrAfter2009 := false, releaseRequired := true } == false)

-- false statement before 2009 (P04): this version not in force
#guard (employer_violates { requiredOnOrAfter2009 := false, requiredKnownFalseHoursStatement := true } == false)

-- void: release required unpaid (P02): required in violation, null and void
#guard (release_void { releaseRequired := true } == true)

-- void: release after full payment (P02): no violation
#guard (release_void { releaseRequired := true, allWagesPaidBeforeRelease := true } == false)

-- void: false hours statement (P02 P04): statement is a release required in violation
#guard (release_void { requiredKnownFalseHoursStatement := true } == true)

-- void: nothing required (P02): no release in violation
#guard (release_void {} == false)

-- void: before 2009 (P02): this version not in force
#guard (release_void { requiredOnOrAfter2009 := false, releaseRequired := true } == false)

end CaliforniaLaw.LAB.S206_5
