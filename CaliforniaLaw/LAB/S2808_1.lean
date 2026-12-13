/-!
# Labor Code § 2808.1

Status: **passed**

## The law

Stats. 2022, Ch. 562, Sec. 4 (AB 2134, 2021-22 session). In force from 2023-01-01.

**P01** (a) Commencing January 1, 2023, the Department of Industrial Relations shall post on its internet website information regarding abortion and contraception benefits or services that may be available at no cost through the California Reproductive Health Equity Program to employees whose employer-sponsored health coverage does not include coverage for both abortion and contraception.

**P02** (b) For purposes of this section:

**P03** (1) “Abortion” has the same meaning as defined in Section 123464 of the Health and Safety Code.

**P04** (2) “California Reproductive Health Equity Program” means the program established pursuant to Section 127632 of
the Health and Safety Code.

**P05** (3) “Contraception” means the services and contraceptive methods described in paragraph (1) of subdivision (b) of Section 1367.25 of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- The section says the Department must post "information" but gives no deadline other than "commencing January 1, 2023". I read this as: from that date the duty exists if coverage lacks abortion or lacks contraception.
- The definitions of abortion, the program and contraception are in the Health and Safety Code, which is outside this section. The header gives coverage as yes/no facts, so I did not model them.
- The duty is to post general information on a website, not per employee. The header models it per employee's coverage; I followed the header.
-/

/-!
## Points a checker marked as unclear or missing

- P01 is a general website-posting duty of the Department, not a duty owed to each employee. The code models it per employee coverage. That is a fair way to ask whether the posted information is relevant to a given employee.
-/

namespace CaliforniaLaw.LAB.S2808_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2023
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an employee's employer-sponsored health coverage (LAB 2808.1). -/
structure Case where
  /-- The date on which the question is asked (P01: duty commences January 1, 2023). -/
  today : Date := {}
  /-- True if the employer-sponsored coverage includes abortion coverage (P01; abortion as defined in H&S 123464). -/
  coversAbortion : Bool := false
  /-- True if the employer-sponsored coverage includes contraception coverage (P01; as described in H&S 1367.25(b)(1)). -/
  coversContraception : Bool := false
  deriving DecidableEq, Repr

/-- True if the Department of Industrial Relations must have posted on its website information on Reproductive Health Equity Program benefits for this employee: date on or after 2023-01-01 and the coverage lacks abortion or lacks contraception (not both covered). Does NOT cover the content of the information. -/
/- "Commencing January 1, 2023, the Department of Industrial Relations shall post on its internet
   website information ... to employees whose employer-sponsored health coverage does not include
   coverage for both abortion and contraception."
   "Not both" means missing at least one of the two. Dates compare year, then month, then day. -/
def onOrAfterStart (d : Date) : Bool :=
  d.year > 2023 || (d.year == 2023 && (d.month > 1 || (d.month == 1 && d.day >= 1)))

def mustPostInfo (c : Case) : Bool :=
  onOrAfterStart c.today && !(c.coversAbortion && c.coversContraception)

#guard mustPostInfo { today := { year := 2023, month := 1, day := 1 } } = true
#guard mustPostInfo { today := { year := 2022, month := 12, day := 31 } } = false
#guard mustPostInfo { today := { year := 2024, month := 6, day := 15 } } = true
#guard mustPostInfo { coversAbortion := true, coversContraception := true } = false
#guard mustPostInfo { coversAbortion := true, coversContraception := false } = true
#guard mustPostInfo { coversAbortion := false, coversContraception := true } = true
#guard mustPostInfo { coversAbortion := false, coversContraception := false } = true
#guard mustPostInfo { today := { year := 2023, month := 1, day := 2 }, coversAbortion := true } = true
#guard mustPostInfo { today := { year := 2022, month := 12, day := 31 }, coversAbortion := true, coversContraception := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- start day, no coverage (P01): commencing Jan 1 2023, lacks both
#guard (mustPostInfo {today := {year := 2023, month := 1, day := 1}} == true)

-- day before start (P01): before commencement
#guard (mustPostInfo {today := {year := 2022, month := 12, day := 31}} == false)

-- day after start (P01): after commencement
#guard (mustPostInfo {today := {year := 2023, month := 1, day := 2}} == true)

-- both covered 2024 (P01): coverage includes both
#guard (mustPostInfo {today := {year := 2024, month := 6, day := 1}, coversAbortion := true, coversContraception := true} == false)

-- abortion only (P01): does not include both
#guard (mustPostInfo {today := {year := 2024, month := 6, day := 1}, coversAbortion := true, coversContraception := false} == true)

-- contraception only (P01): does not include both
#guard (mustPostInfo {today := {year := 2024, month := 6, day := 1}, coversAbortion := false, coversContraception := true} == true)

-- neither 2026 (P01): lacks both
#guard (mustPostInfo {today := {year := 2026, month := 12, day := 13}} == true)

-- before start, abortion only (P01): before commencement
#guard (mustPostInfo {today := {year := 2022, month := 12, day := 31}, coversAbortion := true} == false)

-- start day, both covered (P01): coverage includes both
#guard (mustPostInfo {today := {year := 2023, month := 1, day := 1}, coversAbortion := true, coversContraception := true} == false)

-- start day, contraception only (P01): lacks abortion
#guard (mustPostInfo {today := {year := 2023, month := 1, day := 1}, coversContraception := true} == true)

-- early 2022 month later than Jan (P01): before commencement
#guard (mustPostInfo {today := {year := 2022, month := 6, day := 15}} == false)

-- late 2023 (P01): after commencement
#guard (mustPostInfo {today := {year := 2023, month := 12, day := 31}} == true)

-- Feb 2023 (P01): after commencement, lacks contraception
#guard (mustPostInfo {today := {year := 2023, month := 2, day := 1}, coversAbortion := true} == true)

-- 2021 both covered (P01): before commencement and covers both
#guard (mustPostInfo {today := {year := 2021, month := 3, day := 3}, coversAbortion := true, coversContraception := true} == false)

end CaliforniaLaw.LAB.S2808_1
