/-!
# Code of Civil Procedure § 395.1

Status: **passed**

## The law

Stats. 1986, Ch. 820, Sec. 16. In force from 1987-07-01.

**P01** Except as otherwise provided in Section 17005 of the Probate Code pertaining to trustees, when a defendant is sued in an official or representative capacity as executor, administrator, guardian, conservator, or trustee on a claim for the payment of money or for the recovery of personal property, the county which has jurisdiction of the estate which the defendant represents shall be the proper county for the trial of the action.
-/

/-!
## Choices made where the text is open

- The exception for Probate Code 17005 is read as applying only to trustees ("pertaining to trustees"). If probate17005Governs is set for a non-trustee, I ignore it.
- "Official or representative capacity" is taken to be limited to the five listed capacities.
- Claims other than payment of money or recovery of personal property (for example real property) are treated as not fixed by this section.
- Whether probate17005Governs = true has any effect when the defendant is sued as executor, administrator, guardian or conservator (the exception "pertains to trustees").
-/

/-!
## Points a checker marked as unclear or missing

- being sued in an individual capacity while holding one of the listed offices is represented only by Capacity.none; answer is the same (not fixed).
-/

namespace CaliforniaLaw.CCP.S395_1

/-- Kind of representative capacity in which the defendant is sued (P01). -/
inductive Capacity where
  | executor
  | administrator
  | guardian
  | conservator
  | trustee
  /-- Not sued in any of the listed official or representative capacities. -/
  | none
  deriving DecidableEq, Repr

/-- Kind of claim (P01). -/
inductive ClaimKind where
  /-- Claim for the payment of money. -/
  | paymentOfMoney
  /-- Claim for recovery of personal property. -/
  | recoveryOfPersonalProperty
  /-- Any other claim. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an action (P01). -/
structure Case where
  /-- Capacity in which the defendant is sued. -/
  capacity : Capacity := Capacity.none
  /-- Kind of claim sued on. -/
  claim : ClaimKind := ClaimKind.other
  /-- Probate Code section 17005 governs venue for this trustee action instead; one yes/no decided by that section (P01). -/
  probate17005Governs : Bool := false
  deriving DecidableEq, Repr

/-- Result of the venue question. -/
inductive Venue where
  /-- The county having jurisdiction of the estate the defendant represents is the proper county. -/
  | estateCounty
  /-- This section does not fix the county (not covered, or Probate Code 17005 governs). -/
  | notFixedByThisSection
  deriving DecidableEq, Repr

/-- Which county is proper for trial under P01. It does NOT name the county, and does not cover other venue rules. -/
-- "Except as otherwise provided in Section 17005 of the Probate Code pertaining to trustees, when
-- a defendant is sued in an official or representative capacity as executor, administrator,
-- guardian, conservator, or trustee on a claim for the payment of money or for the recovery of
-- personal property, the county which has jurisdiction of the estate which the defendant
-- represents shall be the proper county for the trial of the action."
-- The "except" attaches to trustees only, so probate17005Governs matters only for a trustee.
def properVenue (c : Case) : Venue :=
  let capacityListed : Bool :=
    match c.capacity with
    | Capacity.none => false
    | _ => true
  let claimListed : Bool :=
    match c.claim with
    | ClaimKind.other => false
    | _ => true
  let displaced : Bool := (c.capacity == Capacity.trustee) && c.probate17005Governs
  if capacityListed && claimListed && !displaced then Venue.estateCounty else Venue.notFixedByThisSection

#guard properVenue { capacity := Capacity.executor, claim := ClaimKind.paymentOfMoney } == Venue.estateCounty
#guard properVenue { capacity := Capacity.administrator, claim := ClaimKind.recoveryOfPersonalProperty } == Venue.estateCounty
#guard properVenue { capacity := Capacity.guardian, claim := ClaimKind.paymentOfMoney } == Venue.estateCounty
#guard properVenue { capacity := Capacity.conservator, claim := ClaimKind.recoveryOfPersonalProperty } == Venue.estateCounty
#guard properVenue { capacity := Capacity.trustee, claim := ClaimKind.paymentOfMoney } == Venue.estateCounty
#guard properVenue { capacity := Capacity.trustee, claim := ClaimKind.paymentOfMoney, probate17005Governs := true } == Venue.notFixedByThisSection
#guard properVenue { capacity := Capacity.executor, claim := ClaimKind.paymentOfMoney, probate17005Governs := true } == Venue.estateCounty
#guard properVenue { capacity := Capacity.executor, claim := ClaimKind.other } == Venue.notFixedByThisSection
#guard properVenue { capacity := Capacity.none, claim := ClaimKind.paymentOfMoney } == Venue.notFixedByThisSection
#guard properVenue {} == Venue.notFixedByThisSection

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- executor, money (P01): listed capacity, money claim
#guard (properVenue {capacity := Capacity.executor, claim := ClaimKind.paymentOfMoney} == Venue.estateCounty)

-- administrator, money (P01): listed capacity
#guard (properVenue {capacity := Capacity.administrator, claim := ClaimKind.paymentOfMoney} == Venue.estateCounty)

-- guardian, personal property (P01): recovery of personal property
#guard (properVenue {capacity := Capacity.guardian, claim := ClaimKind.recoveryOfPersonalProperty} == Venue.estateCounty)

-- conservator, money (P01): listed capacity
#guard (properVenue {capacity := Capacity.conservator, claim := ClaimKind.paymentOfMoney} == Venue.estateCounty)

-- trustee, money, 17005 not governing (P01): exception does not apply
#guard (properVenue {capacity := Capacity.trustee, claim := ClaimKind.paymentOfMoney, probate17005Governs := false} == Venue.estateCounty)

-- trustee, money, 17005 governs (P01): except as provided in Probate Code 17005 pertaining to trustees
#guard (properVenue {capacity := Capacity.trustee, claim := ClaimKind.paymentOfMoney, probate17005Governs := true} == Venue.notFixedByThisSection)

-- trustee, property, 17005 governs (P01): 17005 exception
#guard (properVenue {capacity := Capacity.trustee, claim := ClaimKind.recoveryOfPersonalProperty, probate17005Governs := true} == Venue.notFixedByThisSection)

-- trustee, property (P01): listed capacity and claim
#guard (properVenue {capacity := Capacity.trustee, claim := ClaimKind.recoveryOfPersonalProperty} == Venue.estateCounty)

-- executor, other claim (P01): only money or personal property claims
#guard (properVenue {capacity := Capacity.executor, claim := ClaimKind.other} == Venue.notFixedByThisSection)

-- trustee, other claim (P01): claim not covered
#guard (properVenue {capacity := Capacity.trustee, claim := ClaimKind.other} == Venue.notFixedByThisSection)

-- not representative, money (P01): not sued in representative capacity
#guard (properVenue {capacity := Capacity.none, claim := ClaimKind.paymentOfMoney} == Venue.notFixedByThisSection)

-- not representative, property (P01): not representative
#guard (properVenue {capacity := Capacity.none, claim := ClaimKind.recoveryOfPersonalProperty} == Venue.notFixedByThisSection)

-- defaults (P01): no capacity, other claim
#guard (properVenue {} == Venue.notFixedByThisSection)

-- administrator, property (P01): listed
#guard (properVenue {capacity := Capacity.administrator, claim := ClaimKind.recoveryOfPersonalProperty} == Venue.estateCounty)

-- conservator, other claim (P01): claim not covered
#guard (properVenue {capacity := Capacity.conservator, claim := ClaimKind.other} == Venue.notFixedByThisSection)

end CaliforniaLaw.CCP.S395_1
