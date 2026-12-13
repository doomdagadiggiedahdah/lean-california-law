/-!
# Code of Civil Procedure § 430.40

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) A person against whom a complaint or cross-complaint has been filed may, within 30 days after service of the complaint or cross-complaint, demur to the complaint or cross-complaint.

**P02** (b) A party who has filed a complaint or cross-complaint may, within 10 days after service of the answer to his pleading, demur to the answer.
-/

/-!
## Choices made where the text is open

- "Within 30 days after service" and "within 10 days after service": I count the demurrer as timely when the days elapsed are at most 30 (or 10), so the 30th/10th day still counts. How days are counted (service day, weekends, method of service) is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- Who may demur (P01: the person against whom the complaint or cross-complaint was filed; P02: the party who filed the pleading the answer responds to) is not modeled. The code only computes timeliness by demurrer kind.
-/

namespace CaliforniaLaw.CCP.S430_40

/-- Which demurrer is being considered (CCP 430.40). -/
inductive DemurrerKind where
  /-- P01: a person against whom a complaint or cross-complaint was filed demurs to it. -/
  | toComplaint
  /-- P02: the party who filed the complaint or cross-complaint demurs to the answer. -/
  | toAnswer
  deriving DecidableEq, Repr

/-- Facts about a demurrer. -/
structure Case where
  /-- P01-P02: which demurrer. -/
  kind : DemurrerKind := DemurrerKind.toComplaint
  /-- P01-P02: days elapsed from service of the pleading (complaint, cross-complaint or answer) to the demurrer being filed. -/
  daysAfterService : Nat := 0
  deriving DecidableEq, Repr

/-- Number of days after service within which the demurrer may be made: 30 for a demurrer to a complaint or cross-complaint (P01), 10 for a demurrer to an answer (P02). Does not cover extensions. -/
/- "may, within 30 days after service of the complaint or cross-complaint, demur" (a); "may, within 10 days after service of the answer to his pleading, demur to the answer" (b). -/
def demurrerDeadlineDays (c : Case) : Nat :=
  match c.kind with
  | DemurrerKind.toComplaint => 30
  | DemurrerKind.toAnswer => 10

/-- 1 if the demurrer is made within the time allowed, 0 otherwise. Does not cover grounds for demurrer or extensions. -/
/- "within 30 days after service" / "within 10 days after service": the last day (day 30 or day 10) is still within time. -/
def demurrerTimely (c : Case) : Nat :=
  if c.daysAfterService ≤ demurrerDeadlineDays c then 1 else 0

#guard demurrerDeadlineDays { kind := DemurrerKind.toComplaint } == 30
#guard demurrerDeadlineDays { kind := DemurrerKind.toAnswer } == 10
#guard demurrerTimely { kind := DemurrerKind.toComplaint, daysAfterService := 30 } == 1
#guard demurrerTimely { kind := DemurrerKind.toComplaint, daysAfterService := 31 } == 0
#guard demurrerTimely { kind := DemurrerKind.toComplaint, daysAfterService := 29 } == 1
#guard demurrerTimely { kind := DemurrerKind.toComplaint, daysAfterService := 0 } == 1
#guard demurrerTimely { kind := DemurrerKind.toAnswer, daysAfterService := 10 } == 1
#guard demurrerTimely { kind := DemurrerKind.toAnswer, daysAfterService := 11 } == 0
#guard demurrerTimely { kind := DemurrerKind.toAnswer, daysAfterService := 9 } == 1
#guard demurrerTimely { kind := DemurrerKind.toAnswer, daysAfterService := 30 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline complaint (P01): 30 days
#guard (demurrerDeadlineDays {kind := DemurrerKind.toComplaint} == 30)

-- deadline answer (P02): 10 days
#guard (demurrerDeadlineDays {kind := DemurrerKind.toAnswer} == 10)

-- deadline answer ignores days (P02): 10 days
#guard (demurrerDeadlineDays {kind := DemurrerKind.toAnswer, daysAfterService := 50} == 10)

-- complaint day 30 (P01): within 30 days
#guard (demurrerTimely {kind := DemurrerKind.toComplaint, daysAfterService := 30} == 1)

-- complaint day 29 (P01): within 30 days
#guard (demurrerTimely {kind := DemurrerKind.toComplaint, daysAfterService := 29} == 1)

-- complaint day 31 (P01): past 30 days
#guard (demurrerTimely {kind := DemurrerKind.toComplaint, daysAfterService := 31} == 0)

-- complaint day 0 (P01): within 30 days
#guard (demurrerTimely {kind := DemurrerKind.toComplaint, daysAfterService := 0} == 1)

-- answer day 10 (P02): within 10 days
#guard (demurrerTimely {kind := DemurrerKind.toAnswer, daysAfterService := 10} == 1)

-- answer day 9 (P02): within 10 days
#guard (demurrerTimely {kind := DemurrerKind.toAnswer, daysAfterService := 9} == 1)

-- answer day 11 (P02): past 10 days
#guard (demurrerTimely {kind := DemurrerKind.toAnswer, daysAfterService := 11} == 0)

-- answer day 20 (P02): answer limit is 10, not 30
#guard (demurrerTimely {kind := DemurrerKind.toAnswer, daysAfterService := 20} == 0)

-- complaint day 20 (P01): complaint limit is 30
#guard (demurrerTimely {kind := DemurrerKind.toComplaint, daysAfterService := 20} == 1)

-- complaint day 100 (P01): past 30 days
#guard (demurrerTimely {kind := DemurrerKind.toComplaint, daysAfterService := 100} == 0)

end CaliforniaLaw.CCP.S430_40
