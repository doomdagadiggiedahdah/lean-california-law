/-!
# Labor Code § 1164.5

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 18 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) Within 30 days after the order of the board takes effect, a party may petition for a writ of review in the court of appeal or the California Supreme Court.

**P02** If the writ issues, it shall be made returnable at a time and place specified by court order and shall direct the board to certify its record in the case to the court within the time specified.

**P03** The petition for review shall be served personally upon the executive director of the board and the nonappealing party personally or by service.

**P04** (b) The review by the court shall not extend further than to determine, on the basis of the entire record, whether any of the following occurred:

**P05** (1) The board acted
without, or in excess of, its powers or jurisdiction.

**P06** (2) The board has not proceeded in the manner required by law.

**P07** (3) The order or decision of the board was procured by fraud or was an abuse of discretion.

**P08** (4) The order or decision of the board violates any right of the petitioner under the Constitution of the United States or the California Constitution.

**P09** (c) Nothing in this section shall be construed to permit the court to hold a trial de novo, to take evidence other than as specified by the California Rules of Court, or to exercise its independent judgment on the evidence.

**P10** (d) An employer who seeks
review of a final order of the board pursuant to this chapter ordering into effect the terms of a mediator’s report establishing the terms of a collective bargaining agreement between the employer and a labor organization, or who otherwise appeals, petitions, or seeks to overturn or stay or modify any order of the board pursuant to this chapter, shall first post a bond with the board in the amount of the entire economic value of the contract as determined by the board as a condition to filing a petition for a writ of review or other court filing to ensure that employees or the labor organization receive the economic benefits of the contract if the employer does not prevail.

**P11** The employer shall post the bond with the board within 30 days after the order of the board takes effect.

**P12** The court shall dismiss any petition for a writ of review or other court filing where the petitioning employer did not timely comply with this subdivision.

**P13** For purposes of this subdivision, the “entire economic value of the contract”
means the difference between the employees’ existing wages and economic benefits and those set forth in the contract.

**P14** (e) The bond required under subdivision (d) shall consist of an appeal bond issued by a licensed surety or a cash deposit with the board in the amount specified in subdivision (d).

**P15** The employer shall provide written notification to the labor organization of the posting of the bond and shall also provide notice to the court at the time of the filing of the petition for a writ of review or other court filing.

**P16** The bond shall be on the condition that, if the petition or other court filing is withdrawn, dismissed, or denied or if judgment is otherwise entered against the employer, the employer shall pay the amount owed pursuant to the board’s order or the judgment of the court if in a different amount, unless the employer and
labor organization have executed a settlement agreement for payment of some other amount, in which case the employer shall pay the amount that the employer is obligated to pay under the terms of the settlement agreement.

**P17** If the employer fails to pay the amount owed within 10 days of finality of the review proceeding or the execution of a settlement agreement, a portion of the bond equal to the amount owed, or the entire bond if the amount owed exceeds the bond, is forfeited to the board for appropriate distribution.
-/

/-!
## Choices made where the text is open

- P10 "in the amount of the entire economic value": I accept a bond equal to or larger than the required amount and treat a smaller one as non-compliant. Must it be exactly equal?
- P10 vs P11: the bond must be posted before filing and also within 30 days of the order taking effect. I require both. Does a bond posted before filing but after day 30 (late filing) fail? I say yes.
- If the board-determined value is 0, I still require a bond to have been posted in time (bondPostedAfterDays must be present). Confirm.
- P15: the employer's written notice to the labor organization and to the court is not treated as a condition of dismissal, since P12 refers only to "this subdivision" (d). It could be argued either way.
- P01: the 30 days apply to a writ petition by any party; I do not apply it to "other court filings" in P10.
- P12 "timely comply": I treat timeliness as the 30-day posting and the before-filing rule only.
- A bond larger than the board-determined value: "in the amount of the entire economic value" may mean exactly that amount or at least that amount.
- A bond not in an allowed form (not surety/cash): P12 requires dismissal for noncompliance with "this subdivision" (d), while the form rule is in subdivision (e), so it is unclear if a wrong-form bond forces dismissal under P12.
- A petition filed on day 0 (the day the order takes effect): whether that is "within 30 days after" the order takes effect.
-/

/-!
## Points a checker marked as unclear or missing

- the code also dismisses when the bond is posted within 30 days but after the court filing. That follows 'shall first post a bond ... as a condition to filing', which is a fair reading of 'timely comply with this subdivision'.
- the code dismisses when the bond is not a surety bond or a cash deposit. The form rule is in subdivision (e), while P12 refers to 'this subdivision', meaning (d). It is a fair reading that a bond of the wrong form is not 'a bond' under (d).
- if the board-determined value is 0, an employer that posts nothing (bondPostedAfterDays = none) is dismissed. Whether a zero bond must be formally posted is not addressed.
- the scope of review (P04-P09), the notice duties (P15), the bond condition and settlement exception (P16), and forfeiture of min(amount owed, bond) after 10 days (P17) are not modelled.
-/

namespace CaliforniaLaw.LAB.S1164_5

/-- Facts about a party's court challenge to a board order (LAB 1164.5). Money in cents. -/
structure Case where
  /-- The petitioner is an employer seeking review of or otherwise challenging a board order under this chapter (P10). -/
  petitionerIsEmployer : Bool := false
  /-- Days from when the board's order took effect to the filing of the writ petition or other court filing (P01). -/
  daysOrderToPetition : Nat := 0
  /-- The entire economic value of the contract, in cents, as determined by the board: the difference between the employees' existing wages and economic benefits and those set forth in the contract (P10, P13). Use the board's figure. -/
  boardDeterminedValueCents : Nat := 0
  /-- Days after the order took effect when the employer posted the bond with the board; none if never posted (P11). -/
  bondPostedAfterDays : Option Nat := none
  /-- The bond was posted before the petition or other court filing was filed (P10, "first post a bond"). A bond posted the same day but after filing is false. -/
  bondPostedBeforeFiling : Bool := false
  /-- Amount of the bond posted, cents (P10, P14). -/
  bondPostedCents : Nat := 0
  /-- The bond is an appeal bond from a licensed surety or a cash deposit with the board (P14). -/
  bondIsSuretyOrCash : Bool := true
  deriving DecidableEq, Repr

-- P01: "Within 30 days after the order of the board takes effect, a party may petition for a writ
-- of review in the court of appeal or the California Supreme Court."
/-- Whether a petition for a writ of review is filed within 30 days after the order takes effect (P01). -/
def writPetitionTimely (c : Case) : Bool :=
  decide (c.daysOrderToPetition ≤ 30)

-- P10: "shall first post a bond with the board in the amount of the entire economic value of the
-- contract as determined by the board"; P13: "'entire economic value of the contract' means the
-- difference between the employees' existing wages and economic benefits and those set forth in
-- the contract."
/-- Bond in cents an employer must post: the board-determined entire economic value of the contract (P10, P13). 0 if the petitioner is not an employer. -/
def requiredBondCents (c : Case) : Nat :=
  if c.petitionerIsEmployer then c.boardDeterminedValueCents else 0

-- P11: "The employer shall post the bond with the board within 30 days after the order of the
-- board takes effect."
def bondPostedInTime (c : Case) : Bool :=
  match c.bondPostedAfterDays with
  | some d => decide (d ≤ 30)
  | none => false

-- P10 "first post a bond ... as a condition to filing"; P14: "an appeal bond issued by a licensed
-- surety or a cash deposit with the board in the amount specified in subdivision (d)."
-- Amount: at least the required amount (see the open points above).
def bondCompliant (c : Case) : Bool :=
  bondPostedInTime c && c.bondPostedBeforeFiling
    && decide (c.bondPostedCents ≥ requiredBondCents c) && c.bondIsSuretyOrCash

-- P12: "The court shall dismiss any petition for a writ of review or other court filing where the
-- petitioning employer did not timely comply with this subdivision."
/-- Whether the court must dismiss the employer's petition or filing for failing to timely comply with the bond requirement: the bond must be posted before filing, within 30 days after the order takes effect, in the required amount, in an allowed form (P10-P14). False for non-employers. Does NOT cover other grounds for dismissal or forfeiture. -/
def mustDismissForBond (c : Case) : Bool :=
  c.petitionerIsEmployer && !bondCompliant c

def goodBond : Case :=
  { petitionerIsEmployer := true, boardDeterminedValueCents := 100000, bondPostedAfterDays := some 30,
    bondPostedBeforeFiling := true, bondPostedCents := 100000 }

#guard writPetitionTimely { daysOrderToPetition := 30 } = true
#guard writPetitionTimely { daysOrderToPetition := 31 } = false
#guard writPetitionTimely { daysOrderToPetition := 0 } = true
#guard requiredBondCents { petitionerIsEmployer := true, boardDeterminedValueCents := 5000 } == 5000
#guard requiredBondCents { boardDeterminedValueCents := 5000 } == 0
#guard mustDismissForBond goodBond = false
#guard mustDismissForBond { goodBond with bondPostedAfterDays := some 31 } = true
#guard mustDismissForBond { goodBond with bondPostedAfterDays := none } = true
#guard mustDismissForBond { goodBond with bondPostedCents := 99999 } = true
#guard mustDismissForBond { goodBond with bondPostedCents := 100001 } = false
#guard mustDismissForBond { goodBond with bondPostedBeforeFiling := false } = true
#guard mustDismissForBond { goodBond with bondIsSuretyOrCash := false } = true
#guard mustDismissForBond { goodBond with petitionerIsEmployer := false, bondPostedAfterDays := none } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- petition day 30 (P01): within 30 days
#guard (writPetitionTimely {daysOrderToPetition := 30} == true)

-- petition day 29 (P01): within 30 days
#guard (writPetitionTimely {daysOrderToPetition := 29} == true)

-- petition day 31 (P01): beyond 30 days
#guard (writPetitionTimely {daysOrderToPetition := 31} == false)

-- employer petition day 40 (P01): beyond 30 days regardless of bond
#guard (writPetitionTimely {petitionerIsEmployer := true, daysOrderToPetition := 40, boardDeterminedValueCents := 500000, bondPostedAfterDays := some 5, bondPostedBeforeFiling := true, bondPostedCents := 500000} == false)

-- bond amount employer (P10 P13): entire economic value as determined by board
#guard (requiredBondCents {petitionerIsEmployer := true, boardDeterminedValueCents := 12345678} == 12345678)

-- bond amount non-employer (P10): bond duty is on employers
#guard (requiredBondCents {petitionerIsEmployer := false, boardDeterminedValueCents := 12345678} == 0)

-- bond posted day 30 before filing, full (P10 P11 P12): posted within 30 days, before filing, full amount
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 30, boardDeterminedValueCents := 100000000, bondPostedAfterDays := some 30, bondPostedBeforeFiling := true, bondPostedCents := 100000000} == false)

-- bond posted day 29 (P10 P11 P12): timely
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 29, boardDeterminedValueCents := 100000000, bondPostedAfterDays := some 29, bondPostedBeforeFiling := true, bondPostedCents := 100000000} == false)

-- bond posted day 31 (P11 P12): bond posted after 30 days
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 31, boardDeterminedValueCents := 100000000, bondPostedAfterDays := some 31, bondPostedBeforeFiling := true, bondPostedCents := 100000000} == true)

-- no bond (P10 P12): no bond posted
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 10, boardDeterminedValueCents := 100000000, bondPostedAfterDays := none, bondPostedBeforeFiling := false, bondPostedCents := 0} == true)

-- bond after filing (P10 P12): must first post a bond
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 10, boardDeterminedValueCents := 100000000, bondPostedAfterDays := some 10, bondPostedBeforeFiling := false, bondPostedCents := 100000000} == true)

-- bond one cent short (P10 P12): bond must be entire economic value
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 10, boardDeterminedValueCents := 100000000, bondPostedAfterDays := some 5, bondPostedBeforeFiling := true, bondPostedCents := 99999999} == true)

-- non-employer no bond (P10 P12): bond duty only on employers
#guard (mustDismissForBond {petitionerIsEmployer := false, daysOrderToPetition := 10, boardDeterminedValueCents := 100000000} == false)

-- bond timely, petition late (P10 P11 P12): bond rule itself was complied with
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 40, boardDeterminedValueCents := 500000, bondPostedAfterDays := some 5, bondPostedBeforeFiling := true, bondPostedCents := 500000} == false)

-- cash/surety full bond day 1 (P10 P11 P14): complied
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 2, boardDeterminedValueCents := 750000, bondPostedAfterDays := some 1, bondPostedBeforeFiling := true, bondPostedCents := 750000, bondIsSuretyOrCash := true} == false)

-- bond late and short (P10 P11 P12): late and short
#guard (mustDismissForBond {petitionerIsEmployer := true, daysOrderToPetition := 45, boardDeterminedValueCents := 750000, bondPostedAfterDays := some 45, bondPostedBeforeFiling := true, bondPostedCents := 1000} == true)

end CaliforniaLaw.LAB.S1164_5
