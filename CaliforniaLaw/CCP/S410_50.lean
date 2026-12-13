/-!
# Code of Civil Procedure § 410.50

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** (a) Except as otherwise provided by statute, the court in which an action is pending has jurisdiction over a party from the time summons is served on him as provided by Chapter 4 (commencing with Section 413.10).

**P02** A general appearance by a party is equivalent to personal service of summons on such party.

**P03** (b) Jurisdiction of the court over the parties and the subject matter of an action continues throughout subsequent proceedings in the action.
-/

/-!
## Choices made where the text is open

- Does "except as otherwise provided by statute" also cut off the continuing jurisdiction in (b)? The header says "false if a statute provides otherwise"; the text attaches the exception to (a) only. We applied it to (a) (service and general appearance) only, so a continuing jurisdiction from (b) stays true.
- Whether the earlier jurisdiction was validly acquired is given as a fact, not decided here.
- General appearance when a statute provides otherwise: the statute exception is in the sentence of (a) about service; whether it also cuts off jurisdiction from a general appearance (P02) is not stated directly.
- Continuing jurisdiction (P03, subdivision (b)) when a statute provides otherwise: the "except as otherwise provided by statute" clause is only in subdivision (a).
-/

/-!
## Points a checker marked as unclear or missing

- 'Except as otherwise provided by statute' is applied only to subdivision (a), so continuing jurisdiction under (b) survives even when `statuteProvidesOtherwise` is set. That is a fair reading of the structure.
- The code treats 'statute provides otherwise' as meaning no jurisdiction under (a). Another statute might instead set a different time or way for jurisdiction to attach. The single flag cannot tell these apart.
- The time jurisdiction attaches ('from the time summons is served') is not modelled; the output is only yes or no. Also not modelled: that the action is pending in this court, and that the appearance is general rather than special (this is folded into the flag).
-/

namespace CaliforniaLaw.CCP.S410_50

/-- Facts about one party in a pending action (CCP 410.50). -/
structure Case where
  /-- True if summons has been served on the party as provided by Chapter 4 (commencing with Section 413.10) (P01). -/
  summonsServedPerChapter4 : Bool := false
  /-- True if the party has made a general appearance (P02). -/
  generalAppearance : Bool := false
  /-- True if another statute provides otherwise as to jurisdiction over this party (P01 "except as otherwise provided by statute"). -/
  statuteProvidesOtherwise : Bool := false
  /-- True if the court already had jurisdiction over the party and the parties/subject matter in an earlier stage of this action and the question concerns a subsequent proceeding in it (P03). -/
  jurisdictionAlreadyAcquiredInAction : Bool := false
  deriving DecidableEq, Repr

/-- True if the court in which the action is pending has jurisdiction over the party under this section: by service of summons or general appearance (P01, P02), or continuing from earlier in the action (P03). False if a statute provides otherwise. Does not cover other bases of jurisdiction. -/
/- "(a) Except as otherwise provided by statute, the court in which an action is pending has jurisdiction over a party from the time summons is served on him as provided by Chapter 4 ... A general appearance by a party is equivalent to personal service of summons on such party.
   (b) Jurisdiction of the court over the parties and the subject matter of an action continues throughout subsequent proceedings in the action."
   Reading: the "except" opens subdivision (a) only (service and appearance); (b) is separate and not subject to it. See the open points above. -/
def courtHasJurisdictionOverParty (c : Case) : Bool :=
  (!c.statuteProvidesOtherwise && (c.summonsServedPerChapter4 || c.generalAppearance))
    || c.jurisdictionAlreadyAcquiredInAction

#guard courtHasJurisdictionOverParty { summonsServedPerChapter4 := true } == true
#guard courtHasJurisdictionOverParty { generalAppearance := true } == true
#guard courtHasJurisdictionOverParty {} == false
#guard courtHasJurisdictionOverParty { summonsServedPerChapter4 := true, statuteProvidesOtherwise := true } == false
#guard courtHasJurisdictionOverParty { generalAppearance := true, statuteProvidesOtherwise := true } == false
#guard courtHasJurisdictionOverParty { jurisdictionAlreadyAcquiredInAction := true } == true
#guard courtHasJurisdictionOverParty { jurisdictionAlreadyAcquiredInAction := true, statuteProvidesOtherwise := true } == true
#guard courtHasJurisdictionOverParty { summonsServedPerChapter4 := true, generalAppearance := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing: no jurisdiction (P01): no service, no appearance, no prior jurisdiction
#guard (courtHasJurisdictionOverParty {} == false)

-- summons served (P01): jurisdiction from time summons served
#guard (courtHasJurisdictionOverParty {summonsServedPerChapter4 := true} == true)

-- general appearance (P02): general appearance equivalent to personal service
#guard (courtHasJurisdictionOverParty {generalAppearance := true} == true)

-- continuing jurisdiction (P03): jurisdiction continues through subsequent proceedings
#guard (courtHasJurisdictionOverParty {jurisdictionAlreadyAcquiredInAction := true} == true)

-- served and appeared (P01 P02): either suffices
#guard (courtHasJurisdictionOverParty {summonsServedPerChapter4 := true, generalAppearance := true} == true)

-- all three grounds (P01 P02 P03): any ground suffices
#guard (courtHasJurisdictionOverParty {summonsServedPerChapter4 := true, generalAppearance := true, jurisdictionAlreadyAcquiredInAction := true} == true)

-- served but statute provides otherwise (P01): except as otherwise provided by statute
#guard (courtHasJurisdictionOverParty {summonsServedPerChapter4 := true, statuteProvidesOtherwise := true} == false)

-- statute otherwise, nothing else (P01): no ground at all
#guard (courtHasJurisdictionOverParty {statuteProvidesOtherwise := true} == false)

-- appearance after earlier jurisdiction (P02 P03): either ground suffices
#guard (courtHasJurisdictionOverParty {generalAppearance := true, jurisdictionAlreadyAcquiredInAction := true} == true)

-- served and earlier jurisdiction (P01 P03): either ground suffices
#guard (courtHasJurisdictionOverParty {summonsServedPerChapter4 := true, jurisdictionAlreadyAcquiredInAction := true} == true)

-- later proceeding, no new service or appearance (P03): jurisdiction continues throughout subsequent proceedings
#guard (courtHasJurisdictionOverParty {summonsServedPerChapter4 := false, generalAppearance := false, jurisdictionAlreadyAcquiredInAction := true} == true)

-- service needed: appearance flag false, service false (P01 P02): no ground
#guard (courtHasJurisdictionOverParty {generalAppearance := false, summonsServedPerChapter4 := false, jurisdictionAlreadyAcquiredInAction := false} == false)

end CaliforniaLaw.CCP.S410_50
