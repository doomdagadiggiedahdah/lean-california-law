/-!
# Code of Civil Procedure § 415.50

Status: **passed**

## The law

Stats. 2003, Ch. 449, Sec. 8 (AB 1712, 2003-04 session). In force from 2004-01-01.

**P01** (a) A summons may be served by publication if upon affidavit it appears to the satisfaction of the court in which the action is pending that the party to be served cannot with reasonable diligence be served in another manner specified in this article and that either:

**P02** (1) A cause of action exists against the party upon whom service is to be made or he or she is a necessary or proper party to the action.

**P03** (2) The party to be served has or claims an interest in real or personal property in this state that is subject to the jurisdiction of the court or the relief demanded in the action consists wholly or in part in excluding the party from any interest in the property.

**P04** (b) The court shall order the summons to be published in a named newspaper, published in this state, that is most likely to give actual notice to the party to be served.

**P05** If the party to be served resides or is located out of this state, the court may also order the summons to be published in a named newspaper outside this state that is most likely to give actual notice to that party.

**P06** The order shall direct that a copy of the summons, the complaint, and the order for publication be forthwith mailed to the party if his or her address is ascertained before expiration of the time prescribed for publication of the summons.

**P07** Except as otherwise provided by statute, the
publication shall be made as provided by Section 6064 of the Government Code unless the court, in its discretion, orders publication for a longer period.

**P08** (c) Service of a summons in this manner is deemed complete as provided in Section 6064 of the Government Code.

**P09** (d) Notwithstanding an order for publication of the summons, a summons may be served in another manner authorized by this chapter, in which event the service shall supersede any published summons.

**P10** (e) As a condition of establishing that the party to be served cannot with reasonable diligence be served in another manner specified in this article, the court may not require that a search be conducted of public databases where access by a registered process server to residential addresses is prohibited by law or by published policy of the agency providing the
database, including, but not limited to, voter registration rolls and records of the Department of Motor Vehicles.
-/

/-!
## Choices made where the text is open

- Subdivision (a) refers to another manner specified "in this article", and subdivision (d) refers to another manner authorized by "this chapter". They may differ in scope. I used the header's single yes/no fact for each. Please confirm.
- outOfStatePublicationPermitted looks only at partyOutOfState, as the header says it assumes publication is otherwise allowed. It does not check publicationAllowed. Please confirm.
- Whether the affidavit satisfies the court, and what counts as reasonable diligence, are left to the court. I took cannotBeServedOtherwise as given. Subdivision (e) (no required search of restricted databases) is not checked separately.
- Header gap: no fact for the newspaper, mailing, publication period (only extraDaysOrdered, unused) or completion of service. I did not model them.
- outOfStatePublicationPermitted when publication itself is not allowed: the function assumes it is allowed; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P05 - outOfStatePublicationPermitted does not check whether publication is allowed at all. It is documented as assuming that, which is fair for a function that only answers the out-of-state question.
- P01, P10 - the affidavit, the court's satisfaction, and the rule that the court may not require searches of restricted databases are all folded into cannotBeServedOtherwise. The code cannot show a court wrongly requiring such a search.
- P04, P06-P08 - the in-state newspaper, the mailing duty, the 6064 period (extraDaysOrdered is unused) and when service is complete are not modeled.
-/

namespace CaliforniaLaw.CCP.S415_50

/-- Facts for service of summons by publication. -/
structure Case where
  /-- P01: affidavit shows to the court's satisfaction that the party cannot with reasonable diligence be served in another manner specified in the article. -/
  cannotBeServedOtherwise : Bool := false
  /-- P02: a cause of action exists against the party, or the party is a necessary or proper party. -/
  causeOfActionOrProperParty : Bool := false
  /-- P03: the party has or claims an interest in real or personal property in this state subject to the court's jurisdiction, or the relief demanded consists wholly or partly of excluding the party from an interest in property. -/
  propertyInterestInState : Bool := false
  /-- P05: the party resides or is located outside this state. -/
  partyOutOfState : Bool := false
  /-- P09: the summons was later served in another manner authorized by the chapter. -/
  servedOtherwiseAfterOrder : Bool := false
  /-- P07: days of publication ordered by the court beyond the default under Government Code 6064 (0 if none). -/
  extraDaysOrdered : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the court may authorize service by publication (P01-P03, P10): 1 yes, 0 no. Does NOT cover the newspaper chosen, the publication period, or when service is complete. -/
-- "(a) A summons may be served by publication if upon affidavit it appears to the satisfaction of
-- the court ... that the party to be served cannot with reasonable diligence be served in another
-- manner specified in this article and that either: (1) A cause of action exists against the party
-- ... or he or she is a necessary or proper party to the action. (2) The party to be served has or
-- claims an interest in real or personal property in this state ..."
-- Reading: (cannot be served otherwise) AND (ground 1 OR ground 2).
-- (e) the court may not require a search of restricted public databases; this is taken to be
-- already reflected in cannotBeServedOtherwise.
def publicationAllowed (c : Case) : Nat :=
  if c.cannotBeServedOtherwise && (c.causeOfActionOrProperParty || c.propertyInterestInState) then 1 else 0

/-- Whether the court may also order publication in a named newspaper outside California (P05): 1 yes, 0 no. Assumes publication is otherwise allowed. -/
-- "If the party to be served resides or is located out of this state, the court may also order the
-- summons to be published in a named newspaper outside this state"
def outOfStatePublicationPermitted (c : Case) : Nat :=
  if c.partyOutOfState then 1 else 0

/-- Whether the published summons remains the operative service (P09): 1 if it stands, 0 if superseded by other service. -/
-- "Notwithstanding an order for publication of the summons, a summons may be served in another
-- manner authorized by this chapter, in which event the service shall supersede any published summons."
def publishedSummonsStands (c : Case) : Nat :=
  if c.servedOtherwiseAfterOrder then 0 else 1

#guard publicationAllowed { cannotBeServedOtherwise := true, causeOfActionOrProperParty := true } == 1
#guard publicationAllowed { cannotBeServedOtherwise := true, propertyInterestInState := true } == 1
#guard publicationAllowed { cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, propertyInterestInState := true } == 1
#guard publicationAllowed { cannotBeServedOtherwise := true } == 0
#guard publicationAllowed { causeOfActionOrProperParty := true } == 0
#guard publicationAllowed { propertyInterestInState := true, causeOfActionOrProperParty := true } == 0
#guard publicationAllowed {} == 0
#guard outOfStatePublicationPermitted { partyOutOfState := true } == 1
#guard outOfStatePublicationPermitted { partyOutOfState := false } == 0
#guard publishedSummonsStands {} == 1
#guard publishedSummonsStands { servedOtherwiseAfterOrder := true } == 0
#guard publishedSummonsStands { extraDaysOrdered := 7 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- diligence plus cause and property (P01 P02 P03): both grounds
#guard (publicationAllowed {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, propertyInterestInState := true} == 1)

-- diligence plus cause (P01 P02): either ground suffices
#guard (publicationAllowed {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true} == 1)

-- diligence plus property (P01 P03): either ground suffices
#guard (publicationAllowed {cannotBeServedOtherwise := true, propertyInterestInState := true} == 1)

-- diligence only (P01): needs (1) or (2)
#guard (publicationAllowed {cannotBeServedOtherwise := true} == 0)

-- grounds but could be served otherwise (P01): must show cannot be served otherwise
#guard (publicationAllowed {causeOfActionOrProperParty := true, propertyInterestInState := true} == 0)

-- nothing (P01): no showing
#guard (publicationAllowed {} == 0)

-- extra days irrelevant (P01 P07): longer period does not affect authorization
#guard (publicationAllowed {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, extraDaysOrdered := 30} == 1)

-- out of state party (P05): court may also order out-of-state publication
#guard (outOfStatePublicationPermitted {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, partyOutOfState := true} == 1)

-- in-state party (P05): only if party resides or is located out of state
#guard (outOfStatePublicationPermitted {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, partyOutOfState := false} == 0)

-- published, not served otherwise (P09): nothing supersedes
#guard (publishedSummonsStands {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, servedOtherwiseAfterOrder := false} == 1)

-- later served otherwise (P09): other service supersedes published summons
#guard (publishedSummonsStands {cannotBeServedOtherwise := true, causeOfActionOrProperParty := true, servedOtherwiseAfterOrder := true} == 0)

-- out-of-state party later served otherwise (P05 P09): superseded regardless of location
#guard (publishedSummonsStands {cannotBeServedOtherwise := true, propertyInterestInState := true, partyOutOfState := true, servedOtherwiseAfterOrder := true} == 0)

end CaliforniaLaw.CCP.S415_50
