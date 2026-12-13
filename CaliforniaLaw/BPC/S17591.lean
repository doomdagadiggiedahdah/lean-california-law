/-!
# Business and Professions Code § 17591

Status: **passed**

## The law

Stats. 2003, Ch. 779, Sec. 2 (SB 33, 2003-04 session). In force from 2004-01-01.

**P01** It is unlawful for any person to do any of the following: using the “do not call” list for any purpose other than to comply with this article or applicable federal laws; denying or interfering in any way, directly or indirectly, with a subscriber’s right to place a California telephone number on the “do not call” list; causing a subscriber to participate in and be included on the “do not call” list without the subscriber’s knowledge or consent; selling or leasing the “do not call” list to a person other than a telephone solicitor; selling or leasing by a
telephone solicitor of the “do not call” list; charging a fee to place a California telephone number on the “do not call” list; and a telephone solicitor, either directly or indirectly, persuading a subscriber with whom it has an established business relationship to place his or her telephone number on the “do not call” list, if the solicitation has the effect of preventing competitors from contacting that solicitor’s customers.
-/

/-!
## Choices made where the text is open

- P01: "selling or leasing ... to a person other than a telephone solicitor" and "selling or leasing by a telephone solicitor" are read as two separate prohibitions, so a sale is unlawful if the seller is a solicitor or the buyer is not one. Is that right?
- P01: the persuade item is read as unlawful only when the person is a telephone solicitor AND there is an established business relationship AND the effect on competitors exists. The text leaves open whether the effect must be intended.
- P01: the final "and" is read as joining a list of separate prohibitions, not requiring all at once.
-/

/-!
## Points a checker marked as unclear or missing

- Item 7 requires that the solicitor 'persuad[ed]' the subscriber. Choosing act := persuadeSubscriber is taken to mean persuasion happened. Whether an attempt that fails counts cannot be expressed.
- The list's joining word is 'and'. The code reads it as listing separate prohibitions, any one of which is unlawful. That is the natural reading of 'any of the following'.
- The third item is unlawful only 'without the subscriber's knowledge or consent'. The Case has no field for knowledge or consent, so isUnlawful with act := enrollWithoutConsent is always true. That includes a subscriber who knew and consented, which the words make lawful. The act's name builds the condition in, but the facts cannot express that it is not met.
- Items 2 and 6 (interfering with placement, charging a fee) are about a 'California telephone number'. Nothing records whether the number is a California one, so isUnlawful is always true for those acts.
-/

namespace CaliforniaLaw.BPC.S17591

/-- The act being considered (P01). -/
inductive Act where
  /-- Using the "do not call" list for a purpose other than complying with this article or applicable federal laws. -/
  | misuseList
  /-- Denying or interfering, directly or indirectly, with a subscriber's right to place a California number on the list. -/
  | interfereWithPlacing
  /-- Causing a subscriber to be included on the list without their knowledge or consent. -/
  | enrollWithoutConsent
  /-- Selling or leasing the list. -/
  | sellOrLeaseList
  /-- Charging a fee to place a California number on the list. -/
  | chargeFee
  /-- A telephone solicitor persuading a subscriber to place their number on the list. -/
  | persuadeSubscriber
  deriving DecidableEq, Repr

/-- Facts about one act. -/
structure Case where
  /-- Which act was done. -/
  act : Act := .misuseList
  /-- Use of the list was to comply with this article or applicable federal laws (misuseList). -/
  useWasToComply : Bool := false
  /-- The person doing the act is a telephone solicitor (sellOrLeaseList, persuadeSubscriber). -/
  actorIsTelephoneSolicitor : Bool := false
  /-- The person receiving the list (buyer or lessee) is a telephone solicitor (sellOrLeaseList). -/
  recipientIsTelephoneSolicitor : Bool := false
  /-- The solicitor has an established business relationship with the subscriber (persuadeSubscriber). -/
  hasEstablishedBusinessRelationship : Bool := false
  /-- The solicitation has the effect of preventing competitors from contacting the solicitor's customers (persuadeSubscriber). -/
  preventsCompetitors : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is unlawful under this section. Selling or leasing is unlawful when done by a telephone solicitor
or to a non-solicitor. Does NOT cover penalties or other sections. -/
-- "It is unlawful for any person to do any of the following: using the 'do not call' list for any
--  purpose other than to comply with this article or applicable federal laws; denying or interfering
--  ...; causing a subscriber to participate ... without the subscriber's knowledge or consent;
--  selling or leasing the 'do not call' list to a person other than a telephone solicitor; selling or
--  leasing by a telephone solicitor of the 'do not call' list; charging a fee ...; and a telephone
--  solicitor ... persuading a subscriber with whom it has an established business relationship to
--  place his or her telephone number on the 'do not call' list, if the solicitation has the effect of
--  preventing competitors from contacting that solicitor's customers."
-- The "and" before the last item joins a list of separate prohibitions: any one is unlawful.
-- Sell/lease: unlawful if the seller is a telephone solicitor, OR the recipient is not one.
-- Persuade: unlawful only for a telephone solicitor, with an established relationship, and the effect.
def isUnlawful (c : Case) : Bool :=
  match c.act with
  | Act.misuseList => !c.useWasToComply
  | Act.interfereWithPlacing => true
  | Act.enrollWithoutConsent => true
  | Act.sellOrLeaseList => c.actorIsTelephoneSolicitor || !c.recipientIsTelephoneSolicitor
  | Act.chargeFee => true
  | Act.persuadeSubscriber =>
    c.actorIsTelephoneSolicitor && c.hasEstablishedBusinessRelationship && c.preventsCompetitors

#guard isUnlawful {} == true
#guard isUnlawful { useWasToComply := true } == false
#guard isUnlawful { act := Act.interfereWithPlacing } == true
#guard isUnlawful { act := Act.enrollWithoutConsent } == true
#guard isUnlawful { act := Act.chargeFee } == true
#guard isUnlawful { act := Act.sellOrLeaseList } == true
#guard isUnlawful { act := Act.sellOrLeaseList, recipientIsTelephoneSolicitor := true } == false
#guard isUnlawful { act := Act.sellOrLeaseList, recipientIsTelephoneSolicitor := true, actorIsTelephoneSolicitor := true } == true
#guard isUnlawful { act := Act.sellOrLeaseList, actorIsTelephoneSolicitor := true } == true
#guard isUnlawful { act := Act.persuadeSubscriber } == false
#guard isUnlawful { act := Act.persuadeSubscriber, actorIsTelephoneSolicitor := true, hasEstablishedBusinessRelationship := true, preventsCompetitors := true } == true
#guard isUnlawful { act := Act.persuadeSubscriber, actorIsTelephoneSolicitor := true, hasEstablishedBusinessRelationship := true } == false
#guard isUnlawful { act := Act.persuadeSubscriber, actorIsTelephoneSolicitor := true, preventsCompetitors := true } == false
#guard isUnlawful { act := Act.persuadeSubscriber, hasEstablishedBusinessRelationship := true, preventsCompetitors := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- misuse of list (P01): use for other purpose
#guard (isUnlawful {act := Act.misuseList} == true)

-- use to comply (P01): use to comply is allowed
#guard (isUnlawful {act := Act.misuseList, useWasToComply := true} == false)

-- interfere with placing (P01): listed act
#guard (isUnlawful {act := Act.interfereWithPlacing} == true)

-- enroll without consent (P01): listed act
#guard (isUnlawful {act := Act.enrollWithoutConsent} == true)

-- charge fee (P01): listed act
#guard (isUnlawful {act := Act.chargeFee} == true)

-- non-solicitor sells to solicitor (P01): selling to a telephone solicitor by non-solicitor not listed
#guard (isUnlawful {act := Act.sellOrLeaseList, recipientIsTelephoneSolicitor := true} == false)

-- non-solicitor sells to non-solicitor (P01): sale to a person other than a telephone solicitor
#guard (isUnlawful {act := Act.sellOrLeaseList} == true)

-- solicitor sells to solicitor (P01): selling by a telephone solicitor
#guard (isUnlawful {act := Act.sellOrLeaseList, actorIsTelephoneSolicitor := true, recipientIsTelephoneSolicitor := true} == true)

-- solicitor sells to non-solicitor (P01): both prongs
#guard (isUnlawful {act := Act.sellOrLeaseList, actorIsTelephoneSolicitor := true} == true)

-- persuade, EBR, blocks competitors (P01): all elements met
#guard (isUnlawful {act := Act.persuadeSubscriber, actorIsTelephoneSolicitor := true, hasEstablishedBusinessRelationship := true, preventsCompetitors := true} == true)

-- persuade, no competitive effect (P01): must prevent competitors
#guard (isUnlawful {act := Act.persuadeSubscriber, actorIsTelephoneSolicitor := true, hasEstablishedBusinessRelationship := true} == false)

-- persuade, no EBR (P01): must be subscriber with established business relationship
#guard (isUnlawful {act := Act.persuadeSubscriber, actorIsTelephoneSolicitor := true, preventsCompetitors := true} == false)

-- persuade by non-solicitor (P01): applies to telephone solicitor
#guard (isUnlawful {act := Act.persuadeSubscriber, hasEstablishedBusinessRelationship := true, preventsCompetitors := true} == false)

end CaliforniaLaw.BPC.S17591
