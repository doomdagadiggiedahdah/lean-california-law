/-!
# Code of Civil Procedure § 460.7

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 64 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** (a) In any action by a candidate or former candidate for elective public office against a holder of elective public office or an opposing candidate for libel or slander that is alleged to have occurred during the course of an election campaign, the court shall order that the time to respond to the complaint is 20 days after the service of summons on the defendant.

**P02** The order shall direct the clerk to endorse the summons to show that the time to respond has been shortened pursuant to this section.

**P03** A copy of the affidavit and order shall be
served with the summons.

**P04** (b) In any action described in subdivision (a), unless otherwise ordered by the court for good cause shown, the time allowed the defendant to respond to the complaint or amend the answer under Section 586 shall not exceed 10 days.

**P05** (c) The court shall give any action described in subdivision (a) precedence over all other civil actions, except actions to which special precedence is given by law, in the matter of the setting of the case of hearing or trial, and in hearing the case, to the end that all actions described in subdivision (a) shall be quickly heard and determined.

**P06** Except for good cause shown, the court shall not grant a continuance in excess of 10 days without the consent of the adverse party.
-/

/-!
## Choices made where the text is open

- P01 sets 20 days to respond to the complaint, but P04 says the time to "respond to the complaint or amend the answer under Section 586" shall not exceed 10 days. How do these fit together? I did not model P04 (the header says responseDays excludes it).
- P06: "Except for good cause shown ... without the consent of the adverse party". I read it as: over 10 days is allowed with consent OR with good cause. Could it mean good cause and consent are both needed?
- P01 mentions an "affidavit" that the text does not otherwise describe. Not modelled.
- Header: "goodCauseLongerResponse" has no rule in the two functions given, so it is unused.
- Whether `goodCauseLongerResponse` (or the 10-day limit in P04) should change `responseDays` in an action meeting P01: P01 orders 20 days to respond to the complaint while P04 says the time to respond to the complaint "shall not exceed 10 days" unless ordered otherwise for good cause, so the two pieces conflict.
-/

/-!
## Points a checker marked as unclear or missing

- The P04 10-day cap on responding to the complaint or amending the answer (unless the court orders otherwise for good cause) is not modelled, even though goodCauseLongerResponse is a field.
- P05 precedence in setting cases is not modelled.
-/

namespace CaliforniaLaw.CCP.S460_7

/-- Facts about a libel/slander action and a procedural question (P01-P06). -/
structure Case where
  /-- True if plaintiff is a candidate or former candidate for elective public office (P01). -/
  plaintiffIsCandidate : Bool := false
  /-- True if defendant is a holder of elective public office or an opposing candidate (P01). -/
  defendantIsOfficeholderOrOpponent : Bool := false
  /-- True if the action is for libel or slander (P01). -/
  isLibelOrSlander : Bool := false
  /-- True if the alleged libel/slander occurred during the course of an election campaign (P01). -/
  duringCampaign : Bool := false
  /-- True if the court found good cause to allow the defendant longer than 10 days to respond to the complaint or amend the answer (P04). -/
  goodCauseLongerResponse : Bool := false
  /-- Days of continuance sought (P06). -/
  continuanceDays : Nat := 0
  /-- True if the adverse party consents to the continuance (P06). -/
  adversePartyConsents : Bool := false
  /-- True if good cause is shown for a continuance exceeding 10 days (P06). -/
  goodCauseContinuance : Bool := false
  deriving DecidableEq, Repr

-- "In any action by a candidate or former candidate for elective public office against a holder of
-- elective public office or an opposing candidate for libel or slander that is alleged to have occurred
-- during the course of an election campaign" -- all four conditions.
def actionDescribed (c : Case) : Bool :=
  c.plaintiffIsCandidate && c.defendantIsOfficeholderOrOpponent && c.isLibelOrSlander && c.duringCampaign

/-- Days after service of summons within which the defendant must respond to the complaint (P01); none if the section does not apply. Does NOT cover the 10-day limit on later pleadings. -/
-- "the court shall order that the time to respond to the complaint is 20 days after the service of
-- summons on the defendant."
def responseDays (c : Case) : Option Nat :=
  if actionDescribed c then some 20 else none

/-- Whether the requested continuance may be granted (P06): in an action described in P01, one over 10 days needs the adverse party's consent or good cause. True when the section does not apply. -/
-- "Except for good cause shown, the court shall not grant a continuance in excess of 10 days without the
-- consent of the adverse party." Reading: over 10 days is allowed with consent or with good cause.
def continuanceAllowed (c : Case) : Bool :=
  !actionDescribed c
  || decide (c.continuanceDays ≤ 10)
  || c.adversePartyConsents
  || c.goodCauseContinuance

def full : Case :=
  { plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true,
    isLibelOrSlander := true, duringCampaign := true }

#guard responseDays full == some 20
#guard responseDays { full with plaintiffIsCandidate := false } == none
#guard responseDays { full with defendantIsOfficeholderOrOpponent := false } == none
#guard responseDays { full with isLibelOrSlander := false } == none
#guard responseDays { full with duringCampaign := false } == none
#guard continuanceAllowed { full with continuanceDays := 10 } == true
#guard continuanceAllowed { full with continuanceDays := 11 } == false
#guard continuanceAllowed { full with continuanceDays := 11, adversePartyConsents := true } == true
#guard continuanceAllowed { full with continuanceDays := 11, goodCauseContinuance := true } == true
#guard continuanceAllowed { continuanceDays := 30 } == true
#guard continuanceAllowed { full with continuanceDays := 9 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met: 20 days (P01): candidate v. opponent, libel/slander during campaign: court shall order 20 days
#guard (responseDays ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true} : Case) == some 20)

-- plaintiff not a candidate (P01): section only applies to candidate or former candidate plaintiffs
#guard (responseDays ({plaintiffIsCandidate := false, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true} : Case) == (none : Option Nat))

-- defendant not officeholder or opponent (P01): defendant must be officeholder or opposing candidate
#guard (responseDays ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := false, isLibelOrSlander := true, duringCampaign := true} : Case) == (none : Option Nat))

-- not libel or slander (P01): action must be for libel or slander
#guard (responseDays ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := false, duringCampaign := true} : Case) == (none : Option Nat))

-- not during campaign (P01): must be alleged to have occurred during an election campaign
#guard (responseDays ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := false} : Case) == (none : Option Nat))

-- nothing set (P01): no condition met
#guard (responseDays ({} : Case) == (none : Option Nat))

-- continuance exactly 10 days (P01 P06): only continuances in excess of 10 days are restricted
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 10} : Case) == true)

-- continuance 9 days (P01 P06): under 10 days, not restricted
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 9} : Case) == true)

-- continuance 11 days, no consent or cause (P01 P06): in excess of 10 days without consent or good cause
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 11} : Case) == false)

-- continuance 11 days with consent (P01 P06): adverse party consent permits it
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 11, adversePartyConsents := true} : Case) == true)

-- continuance 11 days with good cause (P01 P06): except for good cause shown
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 11, goodCauseContinuance := true} : Case) == true)

-- continuance 30 days, consent and cause (P01 P06): either suffices
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 30, adversePartyConsents := true, goodCauseContinuance := true} : Case) == true)

-- continuance 0 days (P01 P06): not in excess of 10
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 0} : Case) == true)

-- section not applicable, 30-day continuance (P01 P06): restriction only applies to actions described in (a)
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := false, continuanceDays := 30} : Case) == true)

-- not libel, 11-day continuance (P01 P06): section does not apply
#guard (continuanceAllowed ({plaintiffIsCandidate := true, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := false, duringCampaign := true, continuanceDays := 11} : Case) == true)

-- non-candidate plaintiff, 11-day continuance (P01 P06): section does not apply
#guard (continuanceAllowed ({plaintiffIsCandidate := false, defendantIsOfficeholderOrOpponent := true, isLibelOrSlander := true, duringCampaign := true, continuanceDays := 11} : Case) == true)

end CaliforniaLaw.CCP.S460_7
