/-!
# Civil Code § 1952.2

Status: **passed**

## The law

Stats. 1970, Ch. 89. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Sections 1951 to 1952, inclusive, do not apply to:

**P02** (a) Any lease executed before July 1, 1971.

**P03** (b) Any lease executed on or after July 1, 1971, if the terms of the lease were fixed by a lease, option, or other agreement executed before July 1, 1971.
-/

namespace CaliforniaLaw.CIV.S1952_2

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a lease under CIV 1952.2. -/
structure Case where
  /-- Date the lease was executed (P02, P03). -/
  leaseExecuted : Date := {}
  /-- If the lease's terms were fixed by a lease, option or other agreement, the date that agreement was executed; none otherwise (P03). -/
  fixingAgreementExecuted : Option Date := none
  deriving DecidableEq, Repr

/-- True if Sections 1951 to 1952 apply to the lease. False if the lease was executed before 1971-07-01, or its terms were fixed by an agreement executed before 1971-07-01. -/
-- P02: "Sections 1951 to 1952, inclusive, do not apply to: (a) Any lease executed before July 1, 1971."
-- P03: "(b) Any lease executed on or after July 1, 1971, if the terms of the lease were fixed by a lease, option, or other agreement executed before July 1, 1971."
def sectionsApply (c : Case) : Bool :=
  !(decide (c.leaseExecuted.year * 10000 + c.leaseExecuted.month * 100 + c.leaseExecuted.day < 19710701))
  && (match c.fixingAgreementExecuted with
      | none => true
      | some d => !(decide (d.year * 10000 + d.month * 100 + d.day < 19710701)))

#guard sectionsApply {} = false
#guard sectionsApply { leaseExecuted := { year := 1971, month := 7, day := 1 } } = true
#guard sectionsApply { leaseExecuted := { year := 1971, month := 6, day := 30 } } = false
#guard sectionsApply { leaseExecuted := { year := 1980, month := 1, day := 1 } } = true
#guard sectionsApply { leaseExecuted := { year := 1980, month := 1, day := 1 }, fixingAgreementExecuted := some { year := 1971, month := 6, day := 30 } } = false
#guard sectionsApply { leaseExecuted := { year := 1980, month := 1, day := 1 }, fixingAgreementExecuted := some { year := 1971, month := 7, day := 1 } } = true
#guard sectionsApply { leaseExecuted := { year := 1971, month := 7, day := 1 }, fixingAgreementExecuted := some { year := 1970, month := 12, day := 31 } } = false
#guard sectionsApply { leaseExecuted := { year := 1970, month := 12, day := 31 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lease June 30 1971 (P02): executed before July 1 1971
#guard (sectionsApply {leaseExecuted := {year := 1971, month := 6, day := 30}} == false)

-- lease July 1 1971 (P02 P03): on the date, no fixing agreement
#guard (sectionsApply {leaseExecuted := {year := 1971, month := 7, day := 1}} == true)

-- lease July 2 1971 (P02): after the date
#guard (sectionsApply {leaseExecuted := {year := 1971, month := 7, day := 2}} == true)

-- terms fixed June 30 1971 (P03): fixing agreement before July 1 1971
#guard (sectionsApply {leaseExecuted := {year := 1980, month := 1, day := 1}, fixingAgreementExecuted := some {year := 1971, month := 6, day := 30}} == false)

-- terms fixed July 1 1971 (P03): fixing agreement not before
#guard (sectionsApply {leaseExecuted := {year := 1980, month := 1, day := 1}, fixingAgreementExecuted := some {year := 1971, month := 7, day := 1}} == true)

-- terms fixed July 2 1971 (P03): after the date
#guard (sectionsApply {leaseExecuted := {year := 1980, month := 1, day := 1}, fixingAgreementExecuted := some {year := 1971, month := 7, day := 2}} == true)

-- lease July 1 1971, fixed June 30 1971 (P03): both limits meet
#guard (sectionsApply {leaseExecuted := {year := 1971, month := 7, day := 1}, fixingAgreementExecuted := some {year := 1971, month := 6, day := 30}} == false)

-- lease 1960 (P02): old lease
#guard (sectionsApply {leaseExecuted := {year := 1960, month := 5, day := 5}} == false)

-- lease before, fixing after (P02): lease itself before date
#guard (sectionsApply {leaseExecuted := {year := 1971, month := 6, day := 30}, fixingAgreementExecuted := some {year := 1971, month := 7, day := 1}} == false)

-- lease 2000 (P02): modern lease
#guard (sectionsApply {leaseExecuted := {year := 2000, month := 1, day := 1}, fixingAgreementExecuted := (none : Option Date)} == true)

-- lease Dec 1971 fixed 1970 (P03): option before date
#guard (sectionsApply {leaseExecuted := {year := 1971, month := 12, day := 31}, fixingAgreementExecuted := some {year := 1970, month := 1, day := 1}} == false)

-- lease and fixing 1972 (P03): both after
#guard (sectionsApply {leaseExecuted := {year := 1972, month := 1, day := 1}, fixingAgreementExecuted := some {year := 1972, month := 1, day := 1}} == true)

end CaliforniaLaw.CIV.S1952_2
