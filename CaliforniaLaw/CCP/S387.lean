/-!
# Code of Civil Procedure § 387

Status: **passed**

## The law

Stats. 2017, Ch. 131, Sec. 1 (AB 1693, 2017-18 session). In force from 2018-01-01.

**P01** (a) For purposes of this section:

**P02** (1) “Defendant” includes a cross-defendant.

**P03** (2) “Plaintiff” includes a cross-complainant.

**P04** (b) An intervention takes place when a nonparty, deemed an intervenor, becomes a party to an action or
proceeding between other persons by doing any of the following:

**P05** (1) Joining a plaintiff in claiming what is sought by the complaint.

**P06** (2) Uniting with a defendant in resisting the claims of a plaintiff.

**P07** (3) Demanding anything adverse to both a plaintiff and a defendant.

**P08** (c) A nonparty shall petition the court for leave to intervene by noticed motion or ex parte application.

**P09** The petition shall include a copy of the proposed complaint in intervention or answer in intervention and set forth the grounds upon which intervention rests.

**P10** (d) (1) The court shall, upon timely application, permit a nonparty to intervene in the action or proceeding if either of the following
conditions is satisfied:

**P11** (A) A provision of law confers an unconditional right to intervene.

**P12** (B) The person seeking intervention claims an interest relating to the property or transaction that is the subject of the action and that person is so situated that the disposition of the action may impair or impede that person’s ability to protect that interest, unless that person’s interest is adequately represented by one or more of the existing parties.

**P13** (2) The court may, upon timely application, permit a nonparty to intervene in the action or proceeding if the person has an interest in the matter in litigation, or in the success of either of the parties, or an interest against both.

**P14** (e) If leave to intervene is granted by the court, the intervenor shall do
both of the following:

**P15** (1) Separately file the complaint in intervention, answer in intervention, or both.

**P16** (2) Serve a copy of the order, or notice of the court’s decision or order, granting leave to intervene and the pleadings in intervention as follows:

**P17** (A) A party to the action or proceeding who has not yet appeared shall be served in the same manner for service of summons pursuant to Article 3 (commencing with Section 415.10) of Chapter 4 of Title 5 of Part 2.

**P18** (B) A party who has appeared in the action or proceeding, whether represented by an attorney or not represented by an attorney, shall be served in the same manner for service of summons pursuant to Article 3 (commencing with Section 415.10) of Chapter 4 of Title 5 of Part 2, or in the manner
provided by Chapter 5 (commencing with Section 1010) of Title 14 of Part 2.

**P19** (f) Within 30 days after service of a complaint in intervention or answer in intervention, a party may move, demur, or otherwise plead to the complaint in intervention or answer in intervention in the same manner as to an original complaint or answer.
-/

/-!
## Choices made where the text is open

- What counts as "timely"? Left to the timely flag; a court decides.
- If the person is adequately represented under (d)(1)(B), the rule still allows discretionary intervention under (d)(2) when they have an interest in the matter. The text does not say (d)(2) is cut off in that case.
- Does the "unless ... adequately represented" clause apply only to (d)(1)(B)? The rule says yes, so an unconditional right (A) is mandatory even when adequately represented.
- The list of facts has no fact for whether the person is a nonparty or has filed a petition under (c) (with the proposed pleading); the rule assumes both.
- "Interest" in (d)(2) is broad; the rule leaves it to hasInterestInMatter.
-/

namespace CaliforniaLaw.CCP.S387

/-- Result of a petition to intervene. -/
inductive Result where
  /-- Court must permit intervention (d)(1). -/
  | mandatory
  /-- Court may permit intervention in its discretion (d)(2). -/
  | discretionary
  /-- Neither basis applies. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a nonparty seeking to intervene (CCP 387). -/
structure Case where
  /-- The application is timely (P10, P13). -/
  timely : Bool := false
  /-- A provision of law confers an unconditional right to intervene (P11). -/
  unconditionalRight : Bool := false
  /-- Person claims an interest relating to the property or transaction that is the subject of the action (P12). -/
  claimsInterestInSubject : Bool := false
  /-- Disposition of the action may impair or impede the person's ability to protect that interest (P12). -/
  mayImpairAbility : Bool := false
  /-- The interest is adequately represented by existing parties (P12). -/
  adequatelyRepresented : Bool := false
  /-- Person has an interest in the matter in litigation, in the success of either party, or against both (P13). -/
  hasInterestInMatter : Bool := false
  deriving DecidableEq, Repr

/-- Whether intervention is mandatory, discretionary or unavailable. Does NOT cover the petition's form, service, or the 30-day response period. -/
-- (d)(1) "The court shall, upon timely application, permit a nonparty to intervene ... if either
-- of the following conditions is satisfied: (A) A provision of law confers an unconditional right
-- to intervene. (B) The person ... claims an interest relating to the property or transaction that
-- is the subject of the action and ... is so situated that the disposition of the action may
-- impair or impede that person's ability to protect that interest, unless that person's interest
-- is adequately represented by one or more of the existing parties."
-- (d)(2) "The court may, upon timely application, permit a nonparty to intervene ... if the person
-- has an interest in the matter in litigation, or in the success of either of the parties, or an
-- interest against both."
-- The "unless" attaches only to (B). If (d)(1) applies, mandatory wins over (d)(2).
def interventionResult (c : Case) : Result :=
  if !c.timely then Result.none
  else if c.unconditionalRight
      || (c.claimsInterestInSubject && c.mayImpairAbility && !c.adequatelyRepresented) then
    Result.mandatory
  else if c.hasInterestInMatter then Result.discretionary
  else Result.none

#guard interventionResult {} == Result.none
#guard interventionResult { unconditionalRight := true } == Result.none
#guard interventionResult { timely := true, unconditionalRight := true } == Result.mandatory
#guard interventionResult { timely := true, claimsInterestInSubject := true, mayImpairAbility := true } == Result.mandatory
#guard interventionResult { timely := true, claimsInterestInSubject := true, mayImpairAbility := true, adequatelyRepresented := true } == Result.none
#guard interventionResult { timely := true, claimsInterestInSubject := true, mayImpairAbility := false } == Result.none
#guard interventionResult { timely := true, claimsInterestInSubject := false, mayImpairAbility := true } == Result.none
#guard interventionResult { timely := true, hasInterestInMatter := true } == Result.discretionary
#guard interventionResult { timely := false, hasInterestInMatter := true } == Result.none
#guard interventionResult { timely := true, hasInterestInMatter := true, claimsInterestInSubject := true, mayImpairAbility := true, adequatelyRepresented := true } == Result.discretionary
#guard interventionResult { timely := true, hasInterestInMatter := true, unconditionalRight := true } == Result.mandatory
#guard interventionResult { timely := true, unconditionalRight := true, adequatelyRepresented := true } == Result.mandatory

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- timely, unconditional right (P10 P11): (d)(1)(A)
#guard (interventionResult {timely := true, unconditionalRight := true} == Result.mandatory)

-- untimely, unconditional right (P10): requires timely application
#guard (interventionResult {timely := false, unconditionalRight := true} == Result.none)

-- timely, impaired interest not represented (P10 P12): (d)(1)(B)
#guard (interventionResult {timely := true, claimsInterestInSubject := true, mayImpairAbility := true, adequatelyRepresented := false} == Result.mandatory)

-- timely, impaired interest but represented (P12): unless adequately represented; no (d)(2) interest flag
#guard (interventionResult {timely := true, claimsInterestInSubject := true, mayImpairAbility := true, adequatelyRepresented := true} == Result.none)

-- represented but interest in matter (P12 P13): falls to (d)(2)
#guard (interventionResult {timely := true, claimsInterestInSubject := true, mayImpairAbility := true, adequatelyRepresented := true, hasInterestInMatter := true} == Result.discretionary)

-- interest but no impairment (P12): impairment needed for (B)
#guard (interventionResult {timely := true, claimsInterestInSubject := true, mayImpairAbility := false} == Result.none)

-- impairment without claimed interest (P12): claimed interest needed for (B)
#guard (interventionResult {timely := true, claimsInterestInSubject := false, mayImpairAbility := true} == Result.none)

-- timely, interest in matter (P13): (d)(2)
#guard (interventionResult {timely := true, hasInterestInMatter := true} == Result.discretionary)

-- untimely, interest in matter (P13): (d)(2) requires timely
#guard (interventionResult {timely := false, hasInterestInMatter := true} == Result.none)

-- unconditional right and represented (P11 P12): representation exception only in (B)
#guard (interventionResult {timely := true, unconditionalRight := true, adequatelyRepresented := true} == Result.mandatory)

-- unconditional right plus interest in matter (P11 P13): court shall permit
#guard (interventionResult {timely := true, unconditionalRight := true, hasInterestInMatter := true} == Result.mandatory)

-- untimely, (B) met (P10 P12): requires timely application
#guard (interventionResult {timely := false, claimsInterestInSubject := true, mayImpairAbility := true, adequatelyRepresented := false} == Result.none)

-- timely, nothing (P10 P13): no basis
#guard (interventionResult {timely := true} == Result.none)

end CaliforniaLaw.CCP.S387
