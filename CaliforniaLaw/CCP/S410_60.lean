/-!
# Code of Civil Procedure § 410.60

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** In an action against a corporation which has forfeited its charter or right to do business, or has dissolved, the court in which the action is pending has jurisdiction over all the trustees of such corporation and of its stockholders or members from the time summons is served on one of the trustees as provided by Chapter 4 (commencing with Section 413.10).
-/

/-!
## Choices made where the text is open

- "All the trustees of such corporation and of its stockholders or members": does this mean (a) the corporation's trustees, plus its stockholders and members, or (b) the trustees of the corporation and the trustees of its stockholders or members? I followed the header's reading (a).
- "Forfeited its charter or right to do business, or has dissolved": read as any one of the three conditions suffices.
- Jurisdiction is modelled as arising only once summons has been served on one trustee; the "from the time" timing is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'all the trustees of such corporation and of its stockholders or members' - the code reads this as trustees, stockholders and members. The words could also mean only the trustees, who in turn bind the stockholders and members. The code's reading is a fair one.
-/

namespace CaliforniaLaw.CCP.S410_60

/-- Facts about an action against a corporation and service of summons (P01). -/
structure Case where
  /-- The action is against a corporation (P01). -/
  actionAgainstCorporation : Bool := false
  /-- The corporation has forfeited its charter (P01). -/
  forfeitedCharter : Bool := false
  /-- The corporation has forfeited its right to do business (P01). -/
  forfeitedRightToDoBusiness : Bool := false
  /-- The corporation has dissolved (P01). -/
  dissolved : Bool := false
  /-- Summons has been served on one of the corporation's trustees as provided by Chapter 4 (commencing with Section 413.10). Whether that service was valid is this one yes/no field (P01). -/
  summonsServedOnOneTrusteeUnderCh4 : Bool := false
  /-- The person asked about is a trustee of the corporation, or one of its stockholders or members (P01). -/
  personIsTrusteeStockholderOrMember : Bool := false
  deriving DecidableEq, Repr

/-- True if the court in which the action is pending has jurisdiction over the person asked about (a trustee, stockholder or member) under this section. False means this section gives no such jurisdiction; it does not decide jurisdiction by other law. -/
/- "In an action against a corporation which has forfeited its charter or right to do
business, or has dissolved, the court in which the action is pending has jurisdiction over
all the trustees of such corporation and of its stockholders or members from the time
summons is served on one of the trustees as provided by Chapter 4 ..."
Reading: "forfeited its charter or right to do business, or has dissolved" is any one of the
three. "Trustees ... and of its stockholders or members" is read, as the header does, as
trustees, stockholders and members. Jurisdiction runs from service, so service is required. -/
def courtHasJurisdiction (c : Case) : Bool :=
  c.actionAgainstCorporation
    && (c.forfeitedCharter || c.forfeitedRightToDoBusiness || c.dissolved)
    && c.summonsServedOnOneTrusteeUnderCh4
    && c.personIsTrusteeStockholderOrMember

-- Tests
#guard courtHasJurisdiction { actionAgainstCorporation := true, forfeitedCharter := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true }
#guard courtHasJurisdiction { actionAgainstCorporation := true, forfeitedRightToDoBusiness := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true }
#guard courtHasJurisdiction { actionAgainstCorporation := true, dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true }
#guard !courtHasJurisdiction { actionAgainstCorporation := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true }
#guard !courtHasJurisdiction { actionAgainstCorporation := true, dissolved := true, personIsTrusteeStockholderOrMember := true }
#guard !courtHasJurisdiction { actionAgainstCorporation := true, dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true }
#guard !courtHasJurisdiction { dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true }
#guard !courtHasJurisdiction {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- forfeited charter, served (P01): all conditions
#guard (courtHasJurisdiction {actionAgainstCorporation := true, forfeitedCharter := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == true)

-- forfeited right to do business (P01): forfeited right to do business
#guard (courtHasJurisdiction {actionAgainstCorporation := true, forfeitedRightToDoBusiness := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == true)

-- dissolved (P01): dissolved
#guard (courtHasJurisdiction {actionAgainstCorporation := true, dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == true)

-- active corporation (P01): not forfeited or dissolved
#guard (courtHasJurisdiction {actionAgainstCorporation := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == false)

-- not yet served (P01): only from time summons served
#guard (courtHasJurisdiction {actionAgainstCorporation := true, dissolved := true, personIsTrusteeStockholderOrMember := true} == false)

-- not against corporation (P01): action must be against corporation
#guard (courtHasJurisdiction {dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == false)

-- person is outsider (P01): only trustees, stockholders, members
#guard (courtHasJurisdiction {actionAgainstCorporation := true, dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true} == false)

-- all three statuses (P01): any one suffices
#guard (courtHasJurisdiction {actionAgainstCorporation := true, forfeitedCharter := true, forfeitedRightToDoBusiness := true, dissolved := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == true)

-- nothing (P01): no facts
#guard (courtHasJurisdiction {} == false)

-- served on trustee but corporation active, outsider (P01): missing status and person
#guard (courtHasJurisdiction {actionAgainstCorporation := true, summonsServedOnOneTrusteeUnderCh4 := true} == false)

-- forfeited, served, not against corporation (P01): action must be against corporation
#guard (courtHasJurisdiction {forfeitedCharter := true, summonsServedOnOneTrusteeUnderCh4 := true, personIsTrusteeStockholderOrMember := true} == false)

-- forfeited right, not served (P01): service required
#guard (courtHasJurisdiction {actionAgainstCorporation := true, forfeitedRightToDoBusiness := true, personIsTrusteeStockholderOrMember := true} == false)

end CaliforniaLaw.CCP.S410_60
