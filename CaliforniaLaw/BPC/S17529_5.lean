/-!
# Business and Professions Code § 17529.5

Status: **passed**

## The law

Stats. 2005, Ch. 247, Sec. 1 (SB 97, 2005-06 session). In force from 2006-01-01.

**P01** (a) It is unlawful for any person or entity to advertise in a commercial e-mail advertisement either sent from California or sent to a California electronic mail address under any of the following circumstances:

**P02** (1) The e-mail advertisement contains or is accompanied by a third-party’s domain name without the permission of the third party.

**P03** (2) The e-mail advertisement contains or is accompanied by falsified,
misrepresented, or forged header information.

**P04** This paragraph does not apply to truthful information used by a third party who has been lawfully authorized by the advertiser to use that information.

**P05** (3) The e-mail advertisement has a subject line that a person knows would be likely to mislead a recipient, acting reasonably under the circumstances, about a material fact regarding the contents or subject matter of the message.

**P06** (b) (1) (A) In addition to any other remedies provided by any other provision of law, the following may bring an action against a person or entity that violates any provision of this section:

**P07** (i) The Attorney General.

**P08** (ii) An electronic mail service provider.

**P09** (iii) A recipient of an unsolicited commercial e-mail advertisement, as defined in Section 17529.1.

**P10** (B) A person or entity bringing an action pursuant to subparagraph (A) may recover either or both of the following:

**P11** (i) Actual damages.
(ii) Liquidated damages of one thousand dollars ($1,000) for each unsolicited commercial e-mail advertisement transmitted in violation of this section, up to one million dollars ($1,000,000) per incident.

**P12** (C) The recipient, an electronic mail service provider, or the Attorney General, if the prevailing plaintiff, may also recover reasonable attorney’s fees and costs.

**P13** (D) However, there shall not
be a cause of action under this section against an electronic mail service provider that is only involved in the routine transmission of the e-mail advertisement over its computer network.

**P14** (2) If the court finds that the defendant established and implemented, with due care, practices and procedures reasonably designed to effectively prevent unsolicited commercial e-mail advertisements that are in violation of this section, the court shall reduce the liquidated damages recoverable under paragraph (1) to a maximum of one hundred dollars ($100) for each unsolicited commercial e-mail advertisement, or a maximum of one hundred thousand dollars ($100,000) per incident.

**P15** (3) (A) A person who has brought an action against a party under this section shall not bring an action against that party under Section 17529.8 or 17538.45 for the same commercial e-mail
advertisement, as defined in subdivision (c) of Section 17529.1.

**P16** (B) A person who has brought an action against a party under Section 17529.8 or 17538.45 shall not bring an action against that party under this section for the same commercial e-mail advertisement, as defined in subdivision (c) of Section 17529.1.

**P17** (c) A violation of this section is a misdemeanor, punishable by a fine of not more than one thousand dollars ($1,000), imprisonment in a county jail for not more than six months, or both that fine and imprisonment.
-/

/-!
## Choices made where the text is open

- "Either or both" of actual and liquidated damages: I add them to get the maximum. A court might bar double recovery for the same loss.
- The due-care reduction says "a maximum of $100 for each advertisement, or a maximum of $100,000 per incident"; I apply both caps, as for the $1,000 and $1,000,000 pair.
- Subdivision (a)(3): "a person knows" is read as the sender's knowledge (knowsSubjectMisleading) and the "reasonable recipient" test as subjectLineLikelyMisleading; both are needed.
- The header's mayBringCivilAction takes isUnlawful as a requirement. The text lets the listed plaintiffs sue "a person or entity that violates"; I treat that as requiring a violation of (a).
- The routine-transmission bar in (D) is read as applying only when the defendant is an e-mail service provider only routinely transmitting, which is what the header field states.
- Whether the prior-action bar in (3) covers a prior action brought by a different plaintiff is not decided; the header field is about "the plaintiff" only.
- Whether liquidated damages are owed for e-mails that were not "unsolicited" (P11 speaks of unsolicited advertisements, P01 of commercial ones); not tested.
- Whether the $1,000,000 / $100,000 cap applies before or after adding actual damages is read here as liquidated-only, but combinations of actual damages with an over-cap count are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P12 attorney's fees and costs for a prevailing plaintiff and the P17 jail term are not modeled.
-/

namespace CaliforniaLaw.BPC.S17529_5

/-- Who is bringing an action under subdivision (b) (P06-P09). -/
inductive Plaintiff where
  /-- The Attorney General (P07). -/
  | attorneyGeneral
  /-- An electronic mail service provider (P08). -/
  | emailServiceProvider
  /-- A recipient of an unsolicited commercial e-mail advertisement as defined in Section 17529.1 (P09). -/
  | recipient
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one incident of commercial e-mail advertisements and a claim over it. Money in cents. -/
structure Case where
  /-- The e-mail is a commercial e-mail advertisement sent from California or to a California electronic mail address (P01). -/
  californiaCommercialEmail : Bool := false
  /-- The advertisement contains or is accompanied by a third party's domain name (P02). -/
  usesThirdPartyDomain : Bool := false
  /-- The third party gave permission for that use (P02). -/
  thirdPartyPermission : Bool := false
  /-- The advertisement contains or is accompanied by falsified, misrepresented, or forged header information (P03). -/
  headerFalsified : Bool := false
  /-- The header information is truthful information used by a third party lawfully authorized by the advertiser (P04). -/
  headerTruthfulAuthorizedThirdParty : Bool := false
  /-- The subject line is one that would be likely to mislead a recipient, acting reasonably, about a material fact regarding the contents or subject matter (P05). -/
  subjectLineLikelyMisleading : Bool := false
  /-- The person knows the subject line would likely mislead (P05). -/
  knowsSubjectMisleading : Bool := false
  /-- Who brings the civil action (P06-P09). -/
  plaintiff : Plaintiff := Plaintiff.other
  /-- The defendant is an electronic mail service provider only involved in routine transmission of the advertisement over its network (P13). -/
  defendantOnlyRoutineTransmission : Bool := false
  /-- Number of unsolicited commercial e-mail advertisements transmitted in violation in this incident (P11). -/
  emailsInIncident : Nat := 0
  /-- Actual damages proved, in cents (P11). -/
  actualDamagesCents : Nat := 0
  /-- The court found the defendant established and implemented, with due care, practices and procedures reasonably designed to effectively prevent violating unsolicited advertisements (P14). -/
  dueCarePracticesFound : Bool := false
  /-- The plaintiff already brought an action against this same party for the same commercial e-mail advertisement under Section 17529.8 or 17538.45 (P15, P16). -/
  priorActionUnderOtherSectionSameEmail : Bool := false
  deriving DecidableEq, Repr

/-- Whether the advertisement is unlawful under subdivision (a): a California commercial e-mail and any of (1) third-party domain without permission, (2) falsified header (unless truthful information used by an authorized third party), or (3) subject line likely to mislead that the person knows is so (P01-P05). Does NOT cover remedies. -/
/- "It is unlawful for any person or entity to advertise in a commercial e-mail advertisement either sent from California or sent to a California electronic mail address under any of the following circumstances: (1) ... third-party's domain name without the permission of the third party. (2) ... falsified, misrepresented, or forged header information. This paragraph does not apply to truthful information used by a third party who has been lawfully authorized by the advertiser ... (3) ... a subject line that a person knows would be likely to mislead a recipient ..." -/
def isUnlawful (c : Case) : Bool :=
  c.californiaCommercialEmail
    && ((c.usesThirdPartyDomain && !c.thirdPartyPermission)
        || (c.headerFalsified && !c.headerTruthfulAuthorizedThirdParty)
        || (c.subjectLineLikelyMisleading && c.knowsSubjectMisleading))

/-- Whether this plaintiff may bring a civil action under subdivision (b) over this advertisement: the e-mail is unlawful, the plaintiff is the Attorney General, an e-mail service provider, or a recipient, the defendant is not a provider only routinely transmitting, and no prior action under 17529.8 or 17538.45 was brought for the same advertisement (P06-P09, P13, P15, P16). -/
/- "the following may bring an action against a person or entity that violates any provision of this section: (i) The Attorney General. (ii) An electronic mail service provider. (iii) A recipient of an unsolicited commercial e-mail advertisement ..."; "there shall not be a cause of action under this section against an electronic mail service provider that is only involved in the routine transmission"; and the two bars in paragraph (3) on suing under both this section and 17529.8 or 17538.45 for the same advertisement. -/
def mayBringCivilAction (c : Case) : Bool :=
  isUnlawful c
    && (c.plaintiff == Plaintiff.attorneyGeneral
        || c.plaintiff == Plaintiff.emailServiceProvider
        || c.plaintiff == Plaintiff.recipient)
    && !c.defendantOnlyRoutineTransmission
    && !c.priorActionUnderOtherSectionSameEmail

/-- Maximum total damages in cents recoverable in the civil action: actual damages plus liquidated damages of $1,000 per e-mail capped at $1,000,000 per incident, or $100 per e-mail capped at $100,000 per incident if due-care practices were found (P11, P14). 0 if no action may be brought. Does NOT include attorney's fees and costs (P12). -/
/- "may recover either or both of the following: (i) Actual damages. (ii) Liquidated damages of one thousand dollars ($1,000) for each unsolicited commercial e-mail advertisement transmitted in violation of this section, up to one million dollars ($1,000,000) per incident." and "the court shall reduce the liquidated damages ... to a maximum of one hundred dollars ($100) for each unsolicited commercial e-mail advertisement, or a maximum of one hundred thousand dollars ($100,000) per incident." -/
def maxDamagesCents (c : Case) : Nat :=
  if mayBringCivilAction c then
    c.actualDamagesCents
      + (if c.dueCarePracticesFound
         then Nat.min (c.emailsInIncident * 10000) 10000000
         else Nat.min (c.emailsInIncident * 100000) 100000000)
  else 0

/-- Maximum criminal fine in cents for a violation (misdemeanor, P17): 100000 cents ($1,000) if the e-mail is unlawful, else 0. Does NOT cover the up-to-six-months jail term. -/
/- "A violation of this section is a misdemeanor, punishable by a fine of not more than one thousand dollars ($1,000), imprisonment in a county jail for not more than six months, or both that fine and imprisonment." -/
def maxCriminalFineCents (c : Case) : Nat :=
  if isUnlawful c then 100000 else 0

-- Tests
#guard isUnlawful { californiaCommercialEmail := true, usesThirdPartyDomain := true } == true
#guard isUnlawful { californiaCommercialEmail := true, usesThirdPartyDomain := true, thirdPartyPermission := true } == false
#guard isUnlawful { californiaCommercialEmail := true, headerFalsified := true } == true
#guard isUnlawful { californiaCommercialEmail := true, headerFalsified := true, headerTruthfulAuthorizedThirdParty := true } == false
#guard isUnlawful { californiaCommercialEmail := true, subjectLineLikelyMisleading := true, knowsSubjectMisleading := false } == false
#guard isUnlawful { californiaCommercialEmail := true, subjectLineLikelyMisleading := true, knowsSubjectMisleading := true } == true
#guard isUnlawful { californiaCommercialEmail := false, headerFalsified := true } == false
#guard mayBringCivilAction { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient } == true
#guard mayBringCivilAction { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.other } == false
#guard mayBringCivilAction { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.attorneyGeneral, defendantOnlyRoutineTransmission := true } == false
#guard mayBringCivilAction { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.emailServiceProvider, priorActionUnderOtherSectionSameEmail := true } == false
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient, emailsInIncident := 3, actualDamagesCents := 500 } == 300500
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient, emailsInIncident := 1000, actualDamagesCents := 0 } == 100000000
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient, emailsInIncident := 1001, actualDamagesCents := 0 } == 100000000
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient, emailsInIncident := 999, actualDamagesCents := 0 } == 99900000
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient, emailsInIncident := 1000, dueCarePracticesFound := true } == 10000000
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.recipient, emailsInIncident := 999, dueCarePracticesFound := true } == 9990000
#guard maxDamagesCents { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.other, emailsInIncident := 5 } == 0
#guard maxCriminalFineCents { californiaCommercialEmail := true, headerFalsified := true } == 100000
#guard maxCriminalFineCents { californiaCommercialEmail := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01): no circumstance of (a) present
#guard (isUnlawful {} == false)

-- third-party domain without permission (P01 P02): (a)(1)
#guard (isUnlawful { californiaCommercialEmail := true, usesThirdPartyDomain := true } == true)

-- third-party domain with permission (P01 P02): permission given
#guard (isUnlawful { californiaCommercialEmail := true, usesThirdPartyDomain := true, thirdPartyPermission := true } == false)

-- not a California e-mail (P01 P02): must be sent from or to California
#guard (isUnlawful { californiaCommercialEmail := false, usesThirdPartyDomain := true } == false)

-- falsified header (P01 P03): (a)(2)
#guard (isUnlawful { californiaCommercialEmail := true, headerFalsified := true } == true)

-- header truthful info by authorized third party (P03 P04): P04 exception
#guard (isUnlawful { californiaCommercialEmail := true, headerFalsified := true, headerTruthfulAuthorizedThirdParty := true } == false)

-- misleading subject not known (P05): requires knowledge
#guard (isUnlawful { californiaCommercialEmail := true, subjectLineLikelyMisleading := true, knowsSubjectMisleading := false } == false)

-- misleading subject known (P05): (a)(3)
#guard (isUnlawful { californiaCommercialEmail := true, subjectLineLikelyMisleading := true, knowsSubjectMisleading := true } == true)

-- recipient may sue (P06 P09): recipient listed
#guard (mayBringCivilAction { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient } == true)

-- Attorney General may sue (P06 P07): AG listed
#guard (mayBringCivilAction { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.attorneyGeneral } == true)

-- service provider may sue (P06 P08): ESP listed
#guard (mayBringCivilAction { californiaCommercialEmail := true, headerFalsified := true, plaintiff := Plaintiff.emailServiceProvider } == true)

-- other person may not sue (P06): not in list
#guard (mayBringCivilAction { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.other } == false)

-- lawful e-mail no action (P06): no violation
#guard (mayBringCivilAction { californiaCommercialEmail := true, plaintiff := Plaintiff.recipient } == false)

-- routine transmission defendant (P13): no cause of action against routine transmitter
#guard (mayBringCivilAction { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, defendantOnlyRoutineTransmission := true } == false)

-- prior action under 17529.8 (P16): barred by P16
#guard (mayBringCivilAction { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, priorActionUnderOtherSectionSameEmail := true } == false)

-- 999 emails just under cap (P11): 999 x $1,000 = $999,000
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 999 } == 99900000)

-- 1000 emails at cap (P11): $1,000,000
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 1000 } == 100000000)

-- 1001 emails over cap (P11): capped at $1,000,000
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 1001 } == 100000000)

-- actual plus liquidated (P10 P11): either or both: $50 + $2,000
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 2, actualDamagesCents := 5000 } == 205000)

-- due care 999 emails (P14): 999 x $100
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 999, dueCarePracticesFound := true } == 9990000)

-- due care 1001 emails (P14): capped at $100,000
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 1001, dueCarePracticesFound := true } == 10000000)

-- due care with actual damages (P11 P14): $50 actual + 3 x $100; only liquidated reduced
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.recipient, emailsInIncident := 3, dueCarePracticesFound := true, actualDamagesCents := 5000 } == 35000)

-- no action no damages (P06 P11): other person cannot bring action
#guard (maxDamagesCents { californiaCommercialEmail := true, usesThirdPartyDomain := true, plaintiff := Plaintiff.other, emailsInIncident := 5, actualDamagesCents := 5000 } == 0)

-- criminal fine unlawful (P17): $1,000 max fine; none if lawful
#guard (maxCriminalFineCents { californiaCommercialEmail := true, headerFalsified := true } == 100000 && maxCriminalFineCents {} == 0)

end CaliforniaLaw.BPC.S17529_5
