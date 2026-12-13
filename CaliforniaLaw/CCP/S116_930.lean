/-!
# Code of Civil Procedure § 116.930

Status: **passed**

## The law

Stats. 1990, Ch. 1305, Sec. 3 (SB 2627, 1989-90 session). In force from 1991-01-01.

**P01** (a) Each small claims division shall provide in each courtroom in which small claims actions are heard a current copy of a publication describing small claims court law and the procedures that are applicable in the small claims courts, including the law and procedures that apply to the enforcement of judgments.

**P02** The Small Claims Court and Consumer Law California Judge’s Bench Book developed by the California Center for Judicial Education and Research is illustrative of a publication that satisfies the requirement of this subdivision.

**P03** (b) Each small claims division may formulate and distribute to litigants and the public a manual on small claims court rules and procedures.

**P04** The manual shall explain how to complete the necessary forms, how to determine the proper court in which small claims actions may be filed, how to present and defend against claims, how to appeal, how to enforce a judgment, how to protect property that is exempt from execution, and such other matters that the court deems necessary or desirable.

**P05** (c) If the Department of Consumer Affairs determines there are sufficient private or public funds available in addition to the funds available within the department’s current budget, the department, in cooperation with the Judicial Council, shall prepare a manual or information booklet on small claims court rules and procedures.

**P06** The department shall distribute copies to the general public and to each
small claims division.

**P07** (d) If funding is available, the Judicial Council, in cooperation with the Department of Consumer Affairs, shall prepare and distribute to each judge who sits in a small claims court a bench book describing all state and federal consumer protection laws reasonably likely to apply in small claims actions.
-/

/-!
## Choices made where the text is open

- P01 says "a current copy" per courtroom; I assume exactly one copy per courtroom, so the count equals the number of courtrooms.
- P05: it is unclear who decides what counts as "sufficient" funds; I rely on the department's own determination (header flag).
- P07: "If funding is available" does not say who determines availability; the header supplies it as a fact.
- P05 and P07 give no deadline for preparing the manual or bench book; no timing is modelled.
- P05 says the department prepares the manual "in cooperation with the Judicial Council"; the cooperation duty is not modelled separately.
-/

/-!
## Points a checker marked as unclear or missing

- P01 requires a *current* copy, and the publication must cover enforcement of judgments. The code only counts courtrooms. It cannot say whether a given publication satisfies P01.
-/

namespace CaliforniaLaw.CCP.S116_930

/-- Facts about a small claims division and its funding. -/
structure Case where
  /-- Number of courtrooms in which small claims actions are heard. P01 -/
  courtroomsHearingSmallClaims : Nat := 0
  /-- The Department of Consumer Affairs has determined sufficient private or public funds are available beyond its current budget. P05 -/
  deptDeterminedExtraFundsSufficient : Bool := false
  /-- Funding is available for the Judicial Council to prepare the bench book. P07 -/
  fundingAvailableForBenchBook : Bool := false
  deriving DecidableEq, Repr

/-- Number of courtrooms that must have a current copy of a publication on small claims law and procedure (P01). -/
-- P01: "Each small claims division shall provide in each courtroom in which small claims
-- actions are heard a current copy of a publication describing small claims court law and
-- the procedures ..." One copy per such courtroom.
def courtroomsNeedingPublication (c : Case) : Nat :=
  c.courtroomsHearingSmallClaims

/-- Must the Department of Consumer Affairs (with the Judicial Council) prepare and distribute a small claims manual or booklet? true = required (P05, P06). Does not cover the optional division manual of subdivision (b). -/
-- P05: "If the Department of Consumer Affairs determines there are sufficient private or
-- public funds available in addition to the funds available within the department's current
-- budget, the department ... shall prepare a manual or information booklet" and P06: "shall
-- distribute copies". Required only when the department has made that determination.
def deptMustPrepareManual (c : Case) : Bool :=
  c.deptDeterminedExtraFundsSufficient

/-- Must the Judicial Council (with the Department) prepare and distribute a consumer protection bench book to each small claims judge? true = required (P07). -/
-- P07: "If funding is available, the Judicial Council ... shall prepare and distribute to
-- each judge who sits in a small claims court a bench book ..."
def councilMustPrepareBenchBook (c : Case) : Bool :=
  c.fundingAvailableForBenchBook

#guard courtroomsNeedingPublication {} == 0
#guard courtroomsNeedingPublication { courtroomsHearingSmallClaims := 1 } == 1
#guard courtroomsNeedingPublication { courtroomsHearingSmallClaims := 12 } == 12
#guard deptMustPrepareManual {} == false
#guard deptMustPrepareManual { deptDeterminedExtraFundsSufficient := true } == true
#guard deptMustPrepareManual { fundingAvailableForBenchBook := true } == false
#guard councilMustPrepareBenchBook {} == false
#guard councilMustPrepareBenchBook { fundingAvailableForBenchBook := true } == true
#guard councilMustPrepareBenchBook { deptDeterminedExtraFundsSufficient := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no courtrooms (P01): a copy is needed in each courtroom hearing small claims; none here
#guard (courtroomsNeedingPublication {courtroomsHearingSmallClaims := 0} == 0)

-- one courtroom (P01): each courtroom needs a copy
#guard (courtroomsNeedingPublication {courtroomsHearingSmallClaims := 1} == 1)

-- two courtrooms (P01): each courtroom needs a copy
#guard (courtroomsNeedingPublication {courtroomsHearingSmallClaims := 2} == 2)

-- seven courtrooms (P01): each courtroom needs a copy
#guard (courtroomsNeedingPublication {courtroomsHearingSmallClaims := 7} == 7)

-- courtrooms unaffected by funding flags (P01 P05 P07): publication duty in (a) has no funding condition
#guard (courtroomsNeedingPublication {courtroomsHearingSmallClaims := 4, deptDeterminedExtraFundsSufficient := true, fundingAvailableForBenchBook := true} == 4)

-- dept found funds: manual required (P05 P06): if the department determines sufficient funds, it shall prepare the manual
#guard (deptMustPrepareManual {deptDeterminedExtraFundsSufficient := true} == true)

-- dept no funds determination: not required (P05): duty only arises on the department's determination
#guard (deptMustPrepareManual {deptDeterminedExtraFundsSufficient := false} == false)

-- bench book funding does not trigger dept manual (P05 P07): manual depends on the department's own determination
#guard (deptMustPrepareManual {fundingAvailableForBenchBook := true, deptDeterminedExtraFundsSufficient := false} == false)

-- dept manual with many courtrooms but no funds (P05): courtroom count irrelevant to the department duty
#guard (deptMustPrepareManual {courtroomsHearingSmallClaims := 10} == false)

-- bench book funded: required (P07): if funding is available the Judicial Council shall prepare and distribute it
#guard (councilMustPrepareBenchBook {fundingAvailableForBenchBook := true} == true)

-- bench book unfunded: not required (P07): duty conditioned on funding
#guard (councilMustPrepareBenchBook {fundingAvailableForBenchBook := false} == false)

-- dept funds determination does not trigger bench book (P05 P07): bench book depends on its own funding
#guard (councilMustPrepareBenchBook {deptDeterminedExtraFundsSufficient := true, fundingAvailableForBenchBook := false} == false)

-- both funded: both required (P05 P07): each condition met
#guard (deptMustPrepareManual {deptDeterminedExtraFundsSufficient := true, fundingAvailableForBenchBook := true} && councilMustPrepareBenchBook {deptDeterminedExtraFundsSufficient := true, fundingAvailableForBenchBook := true})

end CaliforniaLaw.CCP.S116_930
