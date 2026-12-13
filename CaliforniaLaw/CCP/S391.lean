/-!
# Code of Civil Procedure § 391

Status: **passed**

## The law

Stats. 2022, Ch. 84, Sec. 1 (AB 2391, 2021-22 session). In force from 2023-01-01.

**P01** As used in this title, the following terms have the following meanings:

**P02** (a) “Litigation” means any civil action or proceeding, commenced, maintained or pending in any state or federal court.

**P03** (b) “Vexatious litigant” means a person who does any of the following:

**P04** (1) In the immediately preceding seven-year period has commenced, prosecuted, or maintained in propria persona at least five litigations other than in a small claims court that have been (i) finally determined adversely to the person or (ii) unjustifiably permitted to remain pending at least two years without having been brought to trial or hearing.

**P05** (2) After a litigation has been finally determined against the person, repeatedly relitigates or attempts to relitigate, in propria persona, either (i) the validity of the determination against the same defendant or defendants as to whom the litigation was finally determined or (ii) the cause of action, claim, controversy, or any of the issues of fact or law, determined or concluded by the final determination against the same defendant or defendants as to whom the litigation was finally determined.

**P06** (3) In any litigation while acting in propria persona, repeatedly files unmeritorious motions, pleadings, or other papers, conducts unnecessary discovery, or engages in other tactics that are frivolous or solely intended to cause unnecessary delay.

**P07** (4) Has previously been declared to be a vexatious litigant by any state or
federal court of record in any action or proceeding based upon the same or substantially similar facts, transaction, or occurrence.

**P08** (5) After being restrained pursuant to a restraining order issued after a hearing pursuant to Chapter 1 (commencing with Section 6300) of Part 4 of Division 10 of the Family Code, and while the restraining order is still in place, they commenced, prosecuted, or maintained one or more litigations against a person protected by the restraining order in this or any other court or jurisdiction that are determined to be meritless and caused the person protected by the order to be harassed or intimidated.

**P09** (c) “Security” means an undertaking to assure payment, to the party for whose benefit the undertaking is required to be furnished, of the party’s
reasonable expenses, including attorney’s fees and not limited to taxable costs, incurred in or in connection with a litigation instituted, caused to be instituted, or maintained or caused to be maintained by a vexatious litigant.

**P10** (d) “Plaintiff” means the person who commences, institutes or maintains a litigation or causes it to be commenced, instituted or maintained, including an attorney at law acting in propria persona.

**P11** (e) “Defendant” means a person (including corporation, association, partnership and firm or governmental entity) against whom a litigation is brought or maintained or sought to be brought or maintained.
-/

/-!
## Choices made where the text is open

- P04: "(i) finally determined adversely or (ii) unjustifiably permitted to remain pending": each litigation counts if either holds; a mix of the two kinds adds to the same count of five. Please confirm.
- P04: "in the immediately preceding seven-year period" attaches to commenced, prosecuted, or maintained; modelled by the per-litigation flag withinPrecedingSevenYears.
- P04: "other than in a small claims court" attaches to the litigations; small claims cases are excluded.
- P05: "repeatedly" and "same defendant or defendants" are left to the caller; the header gives two flags and either one suffices.
- P06 "repeatedly", "unmeritorious", "frivolous" are court judgments; modelled as one flag.
- P07: "court of record" and "substantially similar facts" are court judgments; one flag.
- P08: all three of restraining order in place, meritless litigation, and harassment/intimidation are required (joined by "and"). The header does not say whether the litigation must be against the protected person only; assumed covered by the flag.
- The five limbs are read as alternatives ("any of the following").
- The header has no fact for whether a litigation is in a "state or federal court" beyond the per-litigation flag, which is used in the count for P04.
-/

/-!
## Points a checker marked as unclear or missing

- P09-P11 definitions (security, plaintiff, defendant) are not modelled; they decide no outcome here.
-/

namespace CaliforniaLaw.CCP.S391

/-- One litigation in which the person was involved (P02, P04). -/
structure Litigation where
  /-- Civil action or proceeding in a state or federal court (P02). -/
  inStateOrFederalCourt : Bool := true
  /-- The person commenced, prosecuted, or maintained it in propria persona (P04). -/
  inPropriaPersona : Bool := true
  /-- It was in small claims court (P04). -/
  inSmallClaims : Bool := false
  /-- It was commenced, prosecuted, or maintained within the immediately preceding seven-year period (P04). -/
  withinPrecedingSevenYears : Bool := true
  /-- It was finally determined adversely to the person (P04(i)). -/
  finallyDeterminedAdversely : Bool := false
  /-- It was unjustifiably permitted to remain pending at least two years without being brought to trial or hearing (P04(ii)). -/
  unjustifiablyPendingTwoYears : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a person who may be a vexatious litigant (CCP 391). -/
structure Case where
  /-- The person's litigations (P04). -/
  litigations : List Litigation := []
  /-- After a final adverse determination, repeatedly relitigates or tries to relitigate in propria persona the validity of the determination against the same defendant(s) (P05(i)). -/
  relitigatesValidity : Bool := false
  /-- After a final determination, repeatedly relitigates in propria persona the cause of action, claim, controversy, or issues decided, against the same defendant(s) (P05(ii)). -/
  relitigatesIssues : Bool := false
  /-- In any litigation while in propria persona, repeatedly files unmeritorious motions or papers, conducts unnecessary discovery, or uses frivolous or delay-only tactics (P06). -/
  repeatedlyFrivolousTactics : Bool := false
  /-- Previously declared a vexatious litigant by a state or federal court of record in an action based on the same or substantially similar facts, transaction, or occurrence (P07). -/
  previouslyDeclaredOnSimilarFacts : Bool := false
  /-- Was restrained by a restraining order issued after a hearing under Family Code Division 10 Part 4 Chapter 1, still in place (P08). -/
  underHearingRestrainingOrder : Bool := false
  /-- While the order is in place, commenced, prosecuted, or maintained one or more litigations against a protected person that were determined meritless (P08). -/
  meritlessLitigationAgainstProtectedPerson : Bool := false
  /-- That litigation caused the protected person to be harassed or intimidated (P08). -/
  harassedOrIntimidatedProtectedPerson : Bool := false
  deriving DecidableEq, Repr

-- Helper for P04: a litigation counting toward the five: in a state or federal court (P02),
-- in propria persona, not small claims, within seven years, and either (i) finally determined
-- adversely or (ii) unjustifiably pending two years.
def countsTowardFive (l : Litigation) : Bool :=
  l.inStateOrFederalCourt && l.inPropriaPersona && !l.inSmallClaims
  && l.withinPrecedingSevenYears
  && (l.finallyDeterminedAdversely || l.unjustifiablyPendingTwoYears)

/-- True if the person meets the definition of "vexatious litigant" (P03-P08). Does not cover any court order declaring them so or requiring security. -/
-- P03: "'Vexatious litigant' means a person who does any of the following:" (so the five limbs are alternatives)
-- P04 (1): "at least five litigations other than in a small claims court ..."
-- P05 (2): "repeatedly relitigates ... either (i) ... or (ii) ..."
-- P06 (3): "repeatedly files unmeritorious motions ..."
-- P07 (4): "Has previously been declared to be a vexatious litigant ..."
-- P08 (5): restraining order, and litigation meritless, and harassment (all three required).
def isVexatiousLitigant (c : Case) : Bool :=
  ((c.litigations.filter countsTowardFive).length >= 5)
  || c.relitigatesValidity || c.relitigatesIssues
  || c.repeatedlyFrivolousTactics
  || c.previouslyDeclaredOnSimilarFacts
  || (c.underHearingRestrainingOrder && c.meritlessLitigationAgainstProtectedPerson
      && c.harassedOrIntimidatedProtectedPerson)

#guard isVexatiousLitigant ({} : Case) == false
#guard isVexatiousLitigant ({ litigations := List.replicate 5 ({ finallyDeterminedAdversely := true } : Litigation) } : Case) == true
#guard isVexatiousLitigant ({ litigations := List.replicate 4 ({ finallyDeterminedAdversely := true } : Litigation) } : Case) == false
#guard isVexatiousLitigant ({ litigations := List.replicate 5 ({ unjustifiablyPendingTwoYears := true } : Litigation) } : Case) == true
#guard isVexatiousLitigant ({ litigations := List.replicate 5 ({ finallyDeterminedAdversely := true, inSmallClaims := true } : Litigation) } : Case) == false
#guard isVexatiousLitigant ({ litigations := List.replicate 5 ({ finallyDeterminedAdversely := true, inPropriaPersona := false } : Litigation) } : Case) == false
#guard isVexatiousLitigant ({ litigations := List.replicate 5 ({ finallyDeterminedAdversely := true, withinPrecedingSevenYears := false } : Litigation) } : Case) == false
#guard isVexatiousLitigant ({ litigations := List.replicate 5 ({ } : Litigation) } : Case) == false
#guard isVexatiousLitigant ({ litigations := List.replicate 4 ({ finallyDeterminedAdversely := true } : Litigation) ++ [({ unjustifiablyPendingTwoYears := true } : Litigation)] } : Case) == true
#guard isVexatiousLitigant ({ relitigatesValidity := true } : Case) == true
#guard isVexatiousLitigant ({ relitigatesIssues := true } : Case) == true
#guard isVexatiousLitigant ({ repeatedlyFrivolousTactics := true } : Case) == true
#guard isVexatiousLitigant ({ previouslyDeclaredOnSimilarFacts := true } : Case) == true
#guard isVexatiousLitigant ({ underHearingRestrainingOrder := true, meritlessLitigationAgainstProtectedPerson := true, harassedOrIntimidatedProtectedPerson := true } : Case) == true
#guard isVexatiousLitigant ({ underHearingRestrainingOrder := true, meritlessLitigationAgainstProtectedPerson := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P03): no ground met
#guard (isVexatiousLitigant {} == false)

-- five adverse pro per litigations (P04): at least five
#guard (isVexatiousLitigant {litigations := List.replicate 5 ({finallyDeterminedAdversely := true} : Litigation)} == true)

-- four adverse litigations (P04): fewer than five
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation)} == false)

-- six adverse litigations (P04): more than five
#guard (isVexatiousLitigant {litigations := List.replicate 6 ({finallyDeterminedAdversely := true} : Litigation)} == true)

-- mix of adverse and pending (P04): either (i) or (ii) counts
#guard (isVexatiousLitigant {litigations := List.replicate 3 ({finallyDeterminedAdversely := true} : Litigation) ++ List.replicate 2 ({unjustifiablyPendingTwoYears := true} : Litigation)} == true)

-- five pending two years (P04): (ii) unjustifiably pending at least two years
#guard (isVexatiousLitigant {litigations := List.replicate 5 ({unjustifiablyPendingTwoYears := true} : Litigation)} == true)

-- one of five in small claims (P04): small claims excluded
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation) ++ [({finallyDeterminedAdversely := true, inSmallClaims := true} : Litigation)]} == false)

-- one of five not pro per (P04): must be in propria persona
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation) ++ [({finallyDeterminedAdversely := true, inPropriaPersona := false} : Litigation)]} == false)

-- one of five older than seven years (P04): seven-year period
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation) ++ [({finallyDeterminedAdversely := true, withinPrecedingSevenYears := false} : Litigation)]} == false)

-- one of five neither adverse nor pending (P04): must be adverse or unjustifiably pending
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation) ++ [({} : Litigation)]} == false)

-- one of five not in state or federal court (P02 P04): not a litigation as defined
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation) ++ [({finallyDeterminedAdversely := true, inStateOrFederalCourt := false} : Litigation)]} == false)

-- five valid plus one small claims (P04): five qualifying remain
#guard (isVexatiousLitigant {litigations := List.replicate 5 ({finallyDeterminedAdversely := true} : Litigation) ++ [({finallyDeterminedAdversely := true, inSmallClaims := true} : Litigation)]} == true)

-- relitigates validity (P05): ground (2)(i)
#guard (isVexatiousLitigant {relitigatesValidity := true} == true)

-- relitigates issues (P05): ground (2)(ii)
#guard (isVexatiousLitigant {relitigatesIssues := true} == true)

-- frivolous tactics (P06): ground (3)
#guard (isVexatiousLitigant {repeatedlyFrivolousTactics := true} == true)

-- previously declared (P07): ground (4)
#guard (isVexatiousLitigant {previouslyDeclaredOnSimilarFacts := true} == true)

-- restraining order all elements (P08): ground (5)
#guard (isVexatiousLitigant {underHearingRestrainingOrder := true, meritlessLitigationAgainstProtectedPerson := true, harassedOrIntimidatedProtectedPerson := true} == true)

-- restraining order, no harassment (P08): must cause harassment or intimidation
#guard (isVexatiousLitigant {underHearingRestrainingOrder := true, meritlessLitigationAgainstProtectedPerson := true, harassedOrIntimidatedProtectedPerson := false} == false)

-- no restraining order (P08): must be under hearing restraining order
#guard (isVexatiousLitigant {underHearingRestrainingOrder := false, meritlessLitigationAgainstProtectedPerson := true, harassedOrIntimidatedProtectedPerson := true} == false)

-- restraining order, not meritless (P08): litigation must be determined meritless
#guard (isVexatiousLitigant {underHearingRestrainingOrder := true, meritlessLitigationAgainstProtectedPerson := false, harassedOrIntimidatedProtectedPerson := true} == false)

-- four litigations plus frivolous tactics (P04 P06): any one ground suffices
#guard (isVexatiousLitigant {litigations := List.replicate 4 ({finallyDeterminedAdversely := true} : Litigation), repeatedlyFrivolousTactics := true} == true)

end CaliforniaLaw.CCP.S391
