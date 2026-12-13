/-!
# Vehicle Code § 23614

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) In addition to the requirements of Section 23612, a person who chooses to submit to a breath test shall be advised before or after the test that the breath-testing equipment does not retain any sample of the breath and that no breath sample will be available after the test which could be analyzed later by that person or any other person.

**P02** (b) The person shall also be advised that, because no breath sample is
retained, the person will be given an opportunity to provide a blood or urine sample that will be retained at no cost to the person so that there will be something retained that may be subsequently analyzed for the alcoholic content of the person’s blood.

**P03** If the person completes a breath test and wishes to provide a blood or urine sample to be retained, the sample shall be collected and retained in the same manner as if the person had chosen a blood or urine test initially.

**P04** (c) The person shall also be advised that the blood or urine sample may be tested by either party in any criminal prosecution.

**P05** The failure of either party to perform this test shall place neither a duty upon the opposing party to perform the test nor affect the admissibility of any other evidence of the alcoholic content of the blood of the person arrested.

**P06** (d) No failure or omission to advise pursuant to this
section shall affect the admissibility of any evidence of the alcoholic content of the blood of the person arrested.
-/

/-!
## Choices made where the text is open

- Do the advisements in (b) and (c) apply only to a person who chose a breath test? I read "the person" in (b) and (c) as the person in (a).
- The section does not say whether advising is required when the person chose no test or a blood or urine test; I treat it as not required here.
-/

/-!
## Points a checker marked as unclear or missing

- P03 (a person who completes a breath test and wishes to give a blood/urine sample must have it collected and retained as if chosen initially) is not modelled; no field for completion or the wish.
- P05 (one party's failure to test creates no duty for the other and does not affect admissibility of other evidence) is not modelled.
- timing of the P01 advisement (before or after the test) and no-cost retention (P02) are not expressible.
-/

namespace CaliforniaLaw.VEH.S23614

/-- Which chemical test the arrested person chose (P01). -/
inductive TestChoice where
  /-- Chose a breath test (P01). -/
  | breath
  /-- Chose a blood test. -/
  | blood
  /-- Chose a urine test. -/
  | urine
  /-- Chose no test. -/
  | none
  deriving DecidableEq, Repr

/-- An arrested person offered a chemical test (P01-P06). -/
structure Case where
  /-- The test the person chose (P01). -/
  choice : TestChoice := TestChoice.none
  /-- True if the officers failed to give any advisement required here (P06). -/
  advisementOmitted : Bool := false
  deriving DecidableEq, Repr

/-- Number of separate advisements this section requires be given to the person: 3 if they chose a breath test (no sample retained, P01; opportunity for a retained blood or urine sample at no cost, P02; sample may be tested by either party, P04), else 0. Does not cover Section 23612 advisements. -/
/- "a person who chooses to submit to a breath test shall be advised ... that the breath-testing equipment does not retain any sample of the breath ..." (a)
   "The person shall also be advised that, because no breath sample is retained, the person will be given an opportunity to provide a blood or urine sample ..." (b)
   "The person shall also be advised that the blood or urine sample may be tested by either party ..." (c)
   Reading: (b) and (c) "the person" refers to the person who chose a breath test in (a). -/
def advisementsRequired (c : Case) : Nat :=
  match c.choice with
  | TestChoice.breath => 3
  | _ => 0

/-- 1 if an omitted advisement affects admissibility of evidence of blood alcohol content, else 0. Per P06 this is always 0; the fields do not change it. -/
/- "No failure or omission to advise pursuant to this section shall affect the admissibility of any evidence of the alcoholic content of the blood of the person arrested." -/
def omissionAffectsAdmissibility (c : Case) : Nat :=
  0

#guard advisementsRequired { choice := TestChoice.breath } = 3
#guard advisementsRequired { choice := TestChoice.blood } = 0
#guard advisementsRequired { choice := TestChoice.urine } = 0
#guard advisementsRequired { choice := TestChoice.none } = 0
#guard advisementsRequired {} = 0
#guard omissionAffectsAdmissibility { choice := TestChoice.breath, advisementOmitted := true } = 0
#guard omissionAffectsAdmissibility { choice := TestChoice.breath, advisementOmitted := false } = 0
#guard omissionAffectsAdmissibility { choice := TestChoice.blood, advisementOmitted := true } = 0
#guard omissionAffectsAdmissibility {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- breath: 3 advisements (P01 P02 P04): three advisements for breath test
#guard (advisementsRequired {choice := TestChoice.breath} == 3)

-- breath, advisement omitted: still 3 (P01 P02 P04 P06): omission does not change requirement
#guard (advisementsRequired {choice := TestChoice.breath, advisementOmitted := true} == 3)

-- blood: 0 (P01): applies to breath test
#guard (advisementsRequired {choice := TestChoice.blood} == 0)

-- urine: 0 (P01): applies to breath test
#guard (advisementsRequired {choice := TestChoice.urine} == 0)

-- no test: 0 (P01): applies to breath test
#guard (advisementsRequired {choice := TestChoice.none} == 0)

-- default: 0 (P01): no test chosen
#guard (advisementsRequired {} == 0)

-- blood, omitted: 0 (P01): applies to breath test
#guard (advisementsRequired {choice := TestChoice.blood, advisementOmitted := true} == 0)

-- breath omitted: no effect on admissibility (P06): no failure affects admissibility
#guard (omissionAffectsAdmissibility {choice := TestChoice.breath, advisementOmitted := true} == 0)

-- breath not omitted (P06): always 0
#guard (omissionAffectsAdmissibility {choice := TestChoice.breath} == 0)

-- blood omitted (P06): always 0
#guard (omissionAffectsAdmissibility {choice := TestChoice.blood, advisementOmitted := true} == 0)

-- urine omitted (P06): always 0
#guard (omissionAffectsAdmissibility {choice := TestChoice.urine, advisementOmitted := true} == 0)

-- no test omitted (P06): always 0
#guard (omissionAffectsAdmissibility {choice := TestChoice.none, advisementOmitted := true} == 0)

-- default (P06): always 0
#guard (omissionAffectsAdmissibility {} == 0)

end CaliforniaLaw.VEH.S23614
