/-!
# Labor Code § 921

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Every promise made after August 21, 1933, between any employee or prospective employee and his employer, prospective employer or any other person is contrary to public policy if either party thereto promises any of the following:

**P02** (a) To join or to remain a member of a labor organization or to join or remain a member of an employer organization,

**P03** (b) Not to join or not to remain a member of a labor organization or of an employer organization,

**P04** (c) To withdraw from an employment relation in the event that he joins or remains a member of a labor organization or of an employer organization.

**P05** Such promise shall not afford any basis for the granting of legal or equitable relief by any court against a party to such promise, or against any other persons who advise, urge, or induce, without fraud or violence or threat thereof, either party thereto to act in disregard of such promise.
-/

/-!
## Choices made where the text is open

- P01 says "either party thereto promises"; I read it as the flag being set when any listed promise is made by either side, with no need to know which party made it.
- P05 bars relief against persons who advise, urge or induce "without fraud or violence or threat thereof"; the header excludes this, so the function only says whether the promise is contrary to policy. A person must decide how the fraud/violence exception is handled elsewhere.
- Whether a promise dated exactly August 21, 1933 is covered: I read "after" as strictly after, so no.
- The header has no field for whether the promise is covered by "labor organization" vs "employer organization" distinctions; I treated all three kinds as covering both.
-/

/-!
## Points a checker marked as unclear or missing

- P05's protection of third persons who advise, urge or induce disregard of the promise, and its loss when they use fraud, violence or threats, is not modelled. There are no facts about inducers.
- Date fields are not validated. For example, month 13 of 1933 is treated as after August 21, 1933.
-/

namespace CaliforniaLaw.LAB.S921

/-- A calendar date. -/
structure Date where
  year : Nat := 0
  month : Nat := 0
  day : Nat := 0
  deriving DecidableEq, Repr

/-- What was promised (P02-P04). -/
inductive PromiseKind where
  /-- To join or remain a member of a labor or employer organization (P02). -/
  | joinOrRemain
  /-- Not to join or not to remain a member of a labor or employer organization (P03). -/
  | notJoinOrRemain
  /-- To withdraw from employment if joining or remaining a member of such an organization (P04). -/
  | withdrawIfMember
  /-- Any other promise. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one promise (P01). -/
structure Case where
  /-- Date the promise was made (P01: after August 21, 1933). -/
  madeOn : Date := {}
  /-- The promise is between an employee or prospective employee and an employer, prospective employer or any other person (P01). -/
  betweenEmploymentParties : Bool := false
  /-- What was promised by either party. -/
  kind : PromiseKind := PromiseKind.other
  deriving DecidableEq, Repr

-- "Every promise made after August 21, 1933" : strictly after that date.
def afterAug21_1933 (d : Date) : Bool :=
  decide (d.year > 1933) ||
    (d.year == 1933 && (decide (d.month > 8) || (d.month == 8 && decide (d.day > 21))))

-- "(a) To join or to remain ... (b) Not to join ... (c) To withdraw ..." : the three listed kinds.
def isCoveredKind : PromiseKind → Bool
  | PromiseKind.other => false
  | _ => true

/-- Whether the promise is contrary to public policy under P01 and so affords no basis for legal or equitable relief (P05): 1 yes, 0 no.
It does NOT cover the exceptions for fraud or violence by those who advise a party. -/
-- "Every promise made after August 21, 1933, between any employee or prospective employee and his
-- employer, prospective employer or any other person is contrary to public policy if either party
-- thereto promises any of the following: (a) ... (b) ... (c) ..."
-- "Such promise shall not afford any basis for the granting of legal or equitable relief by any court"
def contraryToPublicPolicy (c : Case) : Nat :=
  if afterAug21_1933 c.madeOn && c.betweenEmploymentParties && isCoveredKind c.kind then 1 else 0

def t (y m d : Nat) (b : Bool) (k : PromiseKind) : Case :=
  { madeOn := { year := y, month := m, day := d }, betweenEmploymentParties := b, kind := k }

#guard contraryToPublicPolicy (t 1933 8 22 true PromiseKind.joinOrRemain) = 1
#guard contraryToPublicPolicy (t 1933 8 21 true PromiseKind.joinOrRemain) = 0
#guard contraryToPublicPolicy (t 1933 8 20 true PromiseKind.joinOrRemain) = 0
#guard contraryToPublicPolicy (t 1933 9 1 true PromiseKind.notJoinOrRemain) = 1
#guard contraryToPublicPolicy (t 1934 1 1 true PromiseKind.withdrawIfMember) = 1
#guard contraryToPublicPolicy (t 1932 12 31 true PromiseKind.joinOrRemain) = 0
#guard contraryToPublicPolicy (t 1940 1 1 false PromiseKind.joinOrRemain) = 0
#guard contraryToPublicPolicy (t 1940 1 1 true PromiseKind.other) = 0
#guard contraryToPublicPolicy {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day after cutoff, join promise (P01 P02 P05): made after August 21, 1933, promise to join
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 8, day := 22}, betweenEmploymentParties := true, kind := PromiseKind.joinOrRemain} == 1)

-- exactly on cutoff date (P01): must be made after August 21, 1933, not on it
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 8, day := 21}, betweenEmploymentParties := true, kind := PromiseKind.joinOrRemain} == 0)

-- day before cutoff (P01): before the cutoff
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 8, day := 20}, betweenEmploymentParties := true, kind := PromiseKind.notJoinOrRemain} == 0)

-- month before cutoff (P01): July 30, 1933 is before August 21, 1933
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 7, day := 30}, betweenEmploymentParties := true, kind := PromiseKind.withdrawIfMember} == 0)

-- next month after cutoff, lower day (P01 P03): September 1, 1933 is after the cutoff
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 9, day := 1}, betweenEmploymentParties := true, kind := PromiseKind.notJoinOrRemain} == 1)

-- year before cutoff (P01): 1932 is before the cutoff
#guard (contraryToPublicPolicy {madeOn := {year := 1932, month := 12, day := 31}, betweenEmploymentParties := true, kind := PromiseKind.joinOrRemain} == 0)

-- later year, not-join promise (P01 P03): promise not to join
#guard (contraryToPublicPolicy {madeOn := {year := 1950, month := 1, day := 1}, betweenEmploymentParties := true, kind := PromiseKind.notJoinOrRemain} == 1)

-- withdraw if member (P01 P04): promise to withdraw from employment if joining
#guard (contraryToPublicPolicy {madeOn := {year := 1940, month := 5, day := 10}, betweenEmploymentParties := true, kind := PromiseKind.withdrawIfMember} == 1)

-- other promise (P01): not one of the listed promises
#guard (contraryToPublicPolicy {madeOn := {year := 1940, month := 5, day := 10}, betweenEmploymentParties := true, kind := PromiseKind.other} == 0)

-- not between employment parties (P01): must be between an employee/prospective employee and employer or other person
#guard (contraryToPublicPolicy {madeOn := {year := 1940, month := 5, day := 10}, betweenEmploymentParties := false, kind := PromiseKind.joinOrRemain} == 0)

-- not between parties at cutoff+1 (P01): date fine but parties wrong
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 8, day := 22}, betweenEmploymentParties := false, kind := PromiseKind.withdrawIfMember} == 0)

-- other promise before cutoff (P01): fails both date and kind
#guard (contraryToPublicPolicy {madeOn := {year := 1930, month := 1, day := 1}, betweenEmploymentParties := true, kind := PromiseKind.other} == 0)

-- day after cutoff, withdraw promise (P01 P04): after cutoff, listed promise
#guard (contraryToPublicPolicy {madeOn := {year := 1933, month := 8, day := 22}, betweenEmploymentParties := true, kind := PromiseKind.withdrawIfMember} == 1)

end CaliforniaLaw.LAB.S921
