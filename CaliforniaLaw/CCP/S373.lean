/-!
# Code of Civil Procedure § 373

Status: **passed**

## The law

Stats. 2014, Ch. 144, Sec. 6 (AB 1847, 2013-14 session). In force from 2015-01-01.

**P01** When a guardian ad litem is appointed, he or she shall be appointed as follows:

**P02** (a) If the minor is the plaintiff the appointment must be made before the summons is issued, upon the application of the minor, if the minor is 14 years of age or older, or, if under that age, upon the application of a relative or friend of the minor.

**P03** (b) If the minor is the defendant, upon the application of the minor, if the minor is 14 years of age or older, and the minor applies within 10 days after the service of the summons, or, if under that age or if the minor neglects to apply, then upon the application of a relative or friend of the minor, or of any other party to the action, or by the court on its own motion.

**P04** (c) If the person lacking legal competence to make decisions is a party to an action or proceeding, upon the application of a relative or friend of the person lacking legal competence to make decisions, or of any other party to the action or proceeding, or by the court on its own motion.
-/

/-!
## Choices made where the text is open

- (b): if a minor 14 or older applies after the 10 days, is that a valid minor application, or does it count as "neglects to apply" so a relative, other party or the court may then act? The model treats a late minor application as invalid and requires minorNeglectedToApply for other applicants when the minor is 14 or older.
- (b): may a relative, other party or the court apply for a 14+ defendant minor before the 10 days run out? The model says no unless the minor neglected to apply.
- (b): "within 10 days after the service" is read as day 10 inclusive (daysAfterServiceApplied ≤ 10).
- (a): the "before the summons is issued" requirement is applied to every plaintiff appointment, whoever applies.
- (c): the "minor" applicant is not an allowed applicant for an incompetent party; the text lists only relative or friend, other party, or the court.
- (b) "any other party to the action" is listed only for the under-14/neglect branch; (a) has no other-party or court route for a plaintiff. Followed literally.
- Header: no field says whether the minor is actually a party, or whether "age 14" is measured on application date; ageYears is taken as given.
- Minor defendant 14 or older who applied after the 10 days but `minorNeglectedToApply` is false: whether late application itself counts as neglect, letting others apply.
- Incompetent party with applicant `theMinor`: the category does not fit the facts.
- Whether the plaintiff's "before the summons is issued" rule also binds the defendant or incompetent-party cases.
-/

/-!
## Points a checker marked as unclear or missing

- whether a 14+ defendant who applies after day 10 counts as having 'neglected to apply' is left to the minorNeglectedToApply flag rather than derived from daysAfterServiceApplied. Either reading is supported by the text.
- daysAfterServiceApplied is a Nat, so an application made before service cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S373

/-- Kind of party needing a guardian ad litem. -/
inductive PartyKind where
  /-- P02: minor who is the plaintiff. -/
  | minorPlaintiff
  /-- P03: minor who is the defendant. -/
  | minorDefendant
  /-- P04: person lacking legal competence to make decisions, a party. -/
  | incompetentParty
  deriving DecidableEq, Repr

/-- Who seeks the appointment. -/
inductive Applicant where
  /-- The minor. -/
  | theMinor
  /-- A relative or friend of the minor or incompetent person. -/
  | relativeOrFriend
  /-- Any other party to the action. -/
  | otherParty
  /-- The court on its own motion. -/
  | courtOnOwnMotion
  deriving DecidableEq, Repr

/-- Facts about an appointment of guardian ad litem (CCP 373). -/
structure Case where
  /-- Kind of party. -/
  party : PartyKind := PartyKind.minorPlaintiff
  /-- Who applies or moves. -/
  applicant : Applicant := Applicant.relativeOrFriend
  /-- P02-P03: age of the minor in years (ignored for incompetent party). -/
  minorAgeYears : Nat := 0
  /-- P02: the appointment is made before the summons is issued. -/
  madeBeforeSummonsIssued : Bool := false
  /-- P03: days after service of summons when the minor applied (only if the minor applied). -/
  daysAfterServiceApplied : Nat := 0
  /-- P03: the minor defendant neglected to apply. -/
  minorNeglectedToApply : Bool := false
  deriving DecidableEq, Repr

/-- True if the appointment is made in the way allowed by P01-P04. -/
-- (a) Plaintiff: "the appointment must be made before the summons is issued, upon the
-- application of the minor, if the minor is 14 years of age or older, or, if under that age,
-- upon the application of a relative or friend of the minor."
-- (b) Defendant: "upon the application of the minor, if the minor is 14 years of age or older,
-- and the minor applies within 10 days after the service of the summons, or, if under that age
-- or if the minor neglects to apply, then upon the application of a relative or friend of the
-- minor, or of any other party to the action, or by the court on its own motion."
-- (c) Incompetent party: "upon the application of a relative or friend ..., or of any other
-- party ..., or by the court on its own motion."
-- Plainest reading: a 14+ defendant minor who applies later than 10 days is not a valid
-- minor application; other applicants are allowed only if under 14 or minor neglected to apply.
def appointmentProper (c : Case) : Bool :=
  match c.party with
  | PartyKind.minorPlaintiff =>
    c.madeBeforeSummonsIssued &&
      ((decide (c.minorAgeYears ≥ 14) && c.applicant == Applicant.theMinor) ||
       (decide (c.minorAgeYears < 14) && c.applicant == Applicant.relativeOrFriend))
  | PartyKind.minorDefendant =>
    (decide (c.minorAgeYears ≥ 14) && c.applicant == Applicant.theMinor
      && decide (c.daysAfterServiceApplied ≤ 10)) ||
    ((decide (c.minorAgeYears < 14) || c.minorNeglectedToApply) &&
      (c.applicant == Applicant.relativeOrFriend || c.applicant == Applicant.otherParty
        || c.applicant == Applicant.courtOnOwnMotion))
  | PartyKind.incompetentParty =>
    c.applicant == Applicant.relativeOrFriend || c.applicant == Applicant.otherParty
      || c.applicant == Applicant.courtOnOwnMotion

#guard appointmentProper { party := PartyKind.minorPlaintiff, applicant := Applicant.theMinor, minorAgeYears := 14, madeBeforeSummonsIssued := true } = true
#guard appointmentProper { party := PartyKind.minorPlaintiff, applicant := Applicant.theMinor, minorAgeYears := 13, madeBeforeSummonsIssued := true } = false
#guard appointmentProper { party := PartyKind.minorPlaintiff, applicant := Applicant.relativeOrFriend, minorAgeYears := 13, madeBeforeSummonsIssued := true } = true
#guard appointmentProper { party := PartyKind.minorPlaintiff, applicant := Applicant.relativeOrFriend, minorAgeYears := 13, madeBeforeSummonsIssued := false } = false
#guard appointmentProper { party := PartyKind.minorPlaintiff, applicant := Applicant.relativeOrFriend, minorAgeYears := 14, madeBeforeSummonsIssued := true } = false
#guard appointmentProper { party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 14, daysAfterServiceApplied := 10 } = true
#guard appointmentProper { party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 14, daysAfterServiceApplied := 11 } = false
#guard appointmentProper { party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 13, daysAfterServiceApplied := 1 } = false
#guard appointmentProper { party := PartyKind.minorDefendant, applicant := Applicant.otherParty, minorAgeYears := 13 } = true
#guard appointmentProper { party := PartyKind.minorDefendant, applicant := Applicant.courtOnOwnMotion, minorAgeYears := 15, minorNeglectedToApply := true } = true
#guard appointmentProper { party := PartyKind.minorDefendant, applicant := Applicant.otherParty, minorAgeYears := 15 } = false
#guard appointmentProper { party := PartyKind.incompetentParty, applicant := Applicant.courtOnOwnMotion } = true
#guard appointmentProper { party := PartyKind.incompetentParty, applicant := Applicant.theMinor } = false
#guard appointmentProper { party := PartyKind.incompetentParty, applicant := Applicant.otherParty } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff 14, minor applies before summons (P02): 14 or older, minor applies
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.theMinor, minorAgeYears := 14, madeBeforeSummonsIssued := true} == true)

-- plaintiff 13, minor applies (P02): under 14 relative or friend must apply
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.theMinor, minorAgeYears := 13, madeBeforeSummonsIssued := true} == false)

-- plaintiff 13, relative applies (P02): under 14, relative or friend
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.relativeOrFriend, minorAgeYears := 13, madeBeforeSummonsIssued := true} == true)

-- plaintiff 14, relative applies (P02): 14 or older, minor must apply
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.relativeOrFriend, minorAgeYears := 14, madeBeforeSummonsIssued := true} == false)

-- plaintiff 15, minor applies (P02): over 14
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.theMinor, minorAgeYears := 15, madeBeforeSummonsIssued := true} == true)

-- plaintiff after summons (P02): must be made before summons issued
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.theMinor, minorAgeYears := 15, madeBeforeSummonsIssued := false} == false)

-- plaintiff under 14, relative, after summons (P02): must be made before summons issued
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.relativeOrFriend, minorAgeYears := 10, madeBeforeSummonsIssued := false} == false)

-- plaintiff, court on own motion (P02): plaintiff appointments only on application of minor or relative/friend
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.courtOnOwnMotion, minorAgeYears := 10, madeBeforeSummonsIssued := true} == false)

-- plaintiff, other party (P02): not listed for plaintiff
#guard (appointmentProper {party := PartyKind.minorPlaintiff, applicant := Applicant.otherParty, minorAgeYears := 10, madeBeforeSummonsIssued := true} == false)

-- defendant 14, applies day 10 (P03): within 10 days
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 14, daysAfterServiceApplied := 10} == true)

-- defendant 14, applies day 9 (P03): within 10 days
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 14, daysAfterServiceApplied := 9} == true)

-- defendant 14, applies day 11 (P03): beyond 10 days
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 14, daysAfterServiceApplied := 11} == false)

-- defendant 13, minor applies (P03): minor application only if 14 or older
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.theMinor, minorAgeYears := 13, daysAfterServiceApplied := 5} == false)

-- defendant 13, relative (P03): under 14, relative or friend
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.relativeOrFriend, minorAgeYears := 13} == true)

-- defendant 13, other party (P03): under 14, other party
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.otherParty, minorAgeYears := 13} == true)

-- defendant 13, court motion (P03): under 14, court on own motion
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.courtOnOwnMotion, minorAgeYears := 13} == true)

-- defendant 14, relative, minor not neglected (P03): 14 or older and not neglected: minor applies
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.relativeOrFriend, minorAgeYears := 14, minorNeglectedToApply := false} == false)

-- defendant 16, neglected, court motion (P03): minor neglects to apply
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.courtOnOwnMotion, minorAgeYears := 16, minorNeglectedToApply := true} == true)

-- defendant 15, neglected, relative (P03): minor neglects to apply
#guard (appointmentProper {party := PartyKind.minorDefendant, applicant := Applicant.relativeOrFriend, minorAgeYears := 15, minorNeglectedToApply := true} == true)

-- incompetent, relative (P04): relative or friend
#guard (appointmentProper {party := PartyKind.incompetentParty, applicant := Applicant.relativeOrFriend} == true)

-- incompetent, other party (P04): other party
#guard (appointmentProper {party := PartyKind.incompetentParty, applicant := Applicant.otherParty} == true)

-- incompetent, court (P04): court on own motion; age ignored
#guard (appointmentProper {party := PartyKind.incompetentParty, applicant := Applicant.courtOnOwnMotion, minorAgeYears := 40} == true)

end CaliforniaLaw.CCP.S373
