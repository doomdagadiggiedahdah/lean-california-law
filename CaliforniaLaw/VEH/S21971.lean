/-!
# Vehicle Code § 21971

Status: **passed**

## The law

Stats. 2000, Ch. 833, Sec. 12 (AB 2522, 1999-00 session). In force from 2001-01-01.

**P01** Notwithstanding any other provision of law, any person who violates subdivision (a) or (b) of Section 21451, subdivision (b) of Section 21453, subdivision (a) of Section 21950, or Section 21952, and causes the bodily injury of anyone other than the driver is guilty of an infraction punishable under Section 42001.18.
-/

/-!
## Choices made where the text is open

- "anyone other than the driver": which driver? I assumed the driver of the violator's own vehicle, and that the header flag already captures this.
-/

namespace CaliforniaLaw.VEH.S21971

/-- The listed provisions whose violation triggers this section (P01). -/
inductive Provision where
  /-- Section 21451(a). -/
  | s21451a
  /-- Section 21451(b). -/
  | s21451b
  /-- Section 21453(b). -/
  | s21453b
  /-- Section 21950(a). -/
  | s21950a
  /-- Section 21952. -/
  | s21952
  deriving DecidableEq, Repr

structure Case where
  /-- Which of the listed provisions the person violated (only listed ones; other violations are omitted) (P01). -/
  violated : List Provision := []
  /-- The violation caused bodily injury of someone other than the driver (P01). -/
  injuredNonDriver : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is guilty of an infraction punishable under Section 42001.18 by this section. Does NOT cover the penalty amount or other offenses. -/
/- "any person who violates subdivision (a) or (b) of Section 21451, subdivision (b) of Section 21453,
   subdivision (a) of Section 21950, or Section 21952, and causes the bodily injury of anyone other than the
   driver is guilty of an infraction". Violating any one listed provision suffices. -/
def guiltyOfInfraction (c : Case) : Bool :=
  !c.violated.isEmpty && c.injuredNonDriver

-- Tests
#guard guiltyOfInfraction {} == false
#guard guiltyOfInfraction { injuredNonDriver := true } == false
#guard guiltyOfInfraction { violated := [Provision.s21952] } == false
#guard guiltyOfInfraction { violated := [Provision.s21952], injuredNonDriver := true } == true
#guard guiltyOfInfraction { violated := [Provision.s21451a], injuredNonDriver := true } == true
#guard guiltyOfInfraction { violated := [Provision.s21451b], injuredNonDriver := true } == true
#guard guiltyOfInfraction { violated := [Provision.s21453b], injuredNonDriver := true } == true
#guard guiltyOfInfraction { violated := [Provision.s21950a, Provision.s21952], injuredNonDriver := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 21451(a) with injury (P01): listed provision and injury to non-driver
#guard (guiltyOfInfraction {violated := [Provision.s21451a], injuredNonDriver := true} == true)

-- 21451(b) with injury (P01): listed provision
#guard (guiltyOfInfraction {violated := [Provision.s21451b], injuredNonDriver := true} == true)

-- 21453(b) with injury (P01): listed provision
#guard (guiltyOfInfraction {violated := [Provision.s21453b], injuredNonDriver := true} == true)

-- 21950(a) with injury (P01): listed provision
#guard (guiltyOfInfraction {violated := [Provision.s21950a], injuredNonDriver := true} == true)

-- 21952 with injury (P01): listed provision
#guard (guiltyOfInfraction {violated := [Provision.s21952], injuredNonDriver := true} == true)

-- no violation, injury (P01): must violate a listed provision
#guard (guiltyOfInfraction {violated := [], injuredNonDriver := true} == false)

-- 21451(a) no injury (P01): must cause bodily injury of someone other than driver
#guard (guiltyOfInfraction {violated := [Provision.s21451a], injuredNonDriver := false} == false)

-- 21952 no injury (P01): no injury
#guard (guiltyOfInfraction {violated := [Provision.s21952], injuredNonDriver := false} == false)

-- several violations with injury (P01): listed violation and injury
#guard (guiltyOfInfraction {violated := [Provision.s21451b, Provision.s21950a], injuredNonDriver := true} == true)

-- several violations, no injury (P01): no injury
#guard (guiltyOfInfraction {violated := [Provision.s21453b, Provision.s21952], injuredNonDriver := false} == false)

-- nothing (P01): no violation, no injury
#guard (guiltyOfInfraction {} == false)

-- 21950(a) no injury (P01): no injury
#guard (guiltyOfInfraction {violated := [Provision.s21950a]} == false)

end CaliforniaLaw.VEH.S21971
