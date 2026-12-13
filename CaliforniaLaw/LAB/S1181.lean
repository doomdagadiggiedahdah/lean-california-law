/-!
# Labor Code § 1181

Status: **passed**

## The law

Stats. 2002, Ch. 784, Sec. 523 (SB 1316, 2001-02 session). In force from 2003-01-01.

**P01** Upon the fixing of the time and place for the holding of a hearing for the purpose of considering and acting upon the proposed regulations or any matters referred to in Sections 1176 to 1180, inclusive, the commission shall:

**P02** (a) Give public notice thereof by advertisement in at least one newspaper published in each of the cities of Los Angeles, Oakland, Sacramento, San Jose, Fresno, Eureka, San Diego, Long Beach, Alameda, Berkeley, Stockton, San Bernardino, and San Francisco.

**P03** (b) Mail a copy of the notice and the proposed regulations to the clerk of the superior court of each county in the state to be posted at the courthouse; to each association of employers or employees which, in the opinion of the commission, would be affected by the hearing; and to any person or organization within this state filing with the commission a written request for notice of such hearing.

**P04** Failure to mail such notice shall not invalidate any order of the commission issued after such hearing.

**P05** The notice shall also state the time and place fixed for the hearing, which shall not be less than 30 days from the date of publication and mailing of such notices.
-/

/-!
## Choices made where the text is open

- "not less than 30 days from the date of publication and mailing" is read as 30 days after publication and also 30 days after mailing (each separately); it could mean the later of the two.
- "association ... which, in the opinion of the commission, would be affected" depends on the commission's judgment; the header takes it as a given fact.
- P04 shields the order only from failure to mail; whether the mailing duty itself still counts as unmet (it does in `noticeDutiesMet`) is assumed.
- Whether the 13 listed cities need a newspaper "published in" that city, as opposed to merely circulated there, is taken from the header count as given.
-/

namespace CaliforniaLaw.LAB.S1181

/-- A commission hearing on proposed regulations or matters under Sections 1176 to 1180, after time and place are fixed (P01). -/
structure Case where
  /-- Number of the 13 listed cities (Los Angeles, Oakland, Sacramento, San Jose, Fresno, Eureka, San Diego, Long Beach, Alameda, Berkeley, Stockton, San Bernardino, San Francisco) in which notice was advertised in at least one newspaper published there; 0 to 13 (P02). -/
  listedCitiesAdvertised : Nat := 0
  /-- Notice and proposed regulations were mailed to the clerk of the superior court of each county (P03). -/
  mailedToAllCountyClerks : Bool := false
  /-- Notice and proposed regulations were mailed to each employer or employee association the commission thought would be affected (P03). -/
  mailedToAffectedAssociations : Bool := false
  /-- Notice and proposed regulations were mailed to every person or organization in the state that filed a written request for notice (P03). -/
  mailedToRequesters : Bool := false
  /-- The notice states the time and place of the hearing (P05). -/
  noticeStatesTimeAndPlace : Bool := false
  /-- Days from the date of publication to the hearing (P05). -/
  daysPublicationToHearing : Nat := 0
  /-- Days from the date of mailing to the hearing (P05). -/
  daysMailingToHearing : Nat := 0
  deriving DecidableEq, Repr

/-- True if every notice duty of this section was met: publication in all 13 cities, all three mailings, notice stating time and place, and hearing at least 30 days after publication and mailing. Does NOT cover validity of the order. -/
-- "(a) Give public notice thereof by advertisement in at least one newspaper published in each of
-- the cities of ..." (all 13); "(b) Mail a copy of the notice and the proposed regulations to the
-- clerk of the superior court of each county ...; to each association ...; and to any person or
-- organization ... filing ... a written request"; "The notice shall also state the time and place
-- fixed for the hearing, which shall not be less than 30 days from the date of publication and
-- mailing of such notices."
-- Reading: the hearing must be at least 30 days after publication AND at least 30 days after mailing.
def noticeDutiesMet (c : Case) : Bool :=
  decide (c.listedCitiesAdvertised = 13)
  && c.mailedToAllCountyClerks
  && c.mailedToAffectedAssociations
  && c.mailedToRequesters
  && c.noticeStatesTimeAndPlace
  && decide (30 ≤ c.daysPublicationToHearing)
  && decide (30 ≤ c.daysMailingToHearing)

/-- True if the failure to mail notice (any of the mailings in P03) alone invalidates an order issued after the hearing. Per P04 this is never so; it does NOT cover invalidity from other defects such as failure to publish. -/
-- "Failure to mail such notice shall not invalidate any order of the commission issued after such hearing."
def mailingFailureInvalidatesOrder (c : Case) : Bool := false

def fullCase : Case :=
  { listedCitiesAdvertised := 13, mailedToAllCountyClerks := true,
    mailedToAffectedAssociations := true, mailedToRequesters := true,
    noticeStatesTimeAndPlace := true, daysPublicationToHearing := 30,
    daysMailingToHearing := 30 }

#guard noticeDutiesMet fullCase
#guard !(noticeDutiesMet { fullCase with listedCitiesAdvertised := 12 })
#guard !(noticeDutiesMet { fullCase with daysPublicationToHearing := 29 })
#guard !(noticeDutiesMet { fullCase with daysMailingToHearing := 29 })
#guard noticeDutiesMet { fullCase with daysPublicationToHearing := 31, daysMailingToHearing := 45 }
#guard !(noticeDutiesMet { fullCase with mailedToAllCountyClerks := false })
#guard !(noticeDutiesMet { fullCase with mailedToAffectedAssociations := false })
#guard !(noticeDutiesMet { fullCase with mailedToRequesters := false })
#guard !(noticeDutiesMet { fullCase with noticeStatesTimeAndPlace := false })
#guard !(mailingFailureInvalidatesOrder { fullCase with mailedToRequesters := false })
#guard !(mailingFailureInvalidatesOrder {})

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met at 30 days (P02 P03 P05): not less than 30 days
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 30, daysMailingToHearing := 30} == true)

-- publication 29 days (P05): less than 30 from publication
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 29, daysMailingToHearing := 30} == false)

-- mailing 29 days (P05): less than 30 from mailing
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 30, daysMailingToHearing := 29} == false)

-- 31 days both (P05): over 30
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 31, daysMailingToHearing := 31} == true)

-- 12 cities (P02): must publish in each listed city
#guard (noticeDutiesMet {listedCitiesAdvertised := 12, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- no county clerk mailing (P03): duty to mail clerks
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := false, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- no association mailing (P03): duty to mail associations
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := false, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- no requester mailing (P03): duty to mail requesters
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := false, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- notice omits time/place (P05): notice shall state time and place
#guard (noticeDutiesMet {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := false, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- defaults (P02 P03 P05): nothing done
#guard (noticeDutiesMet {} == false)

-- 0 cities, rest fine (P02): no publication
#guard (noticeDutiesMet {listedCitiesAdvertised := 0, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- invalidation: no mailing at all (P04): failure to mail does not invalidate
#guard (mailingFailureInvalidatesOrder {listedCitiesAdvertised := 13, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 40, daysMailingToHearing := 40} == false)

-- invalidation: defaults (P04): never invalidates
#guard (mailingFailureInvalidatesOrder {} == false)

-- invalidation: all met (P04): never invalidates
#guard (mailingFailureInvalidatesOrder {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := true, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 30, daysMailingToHearing := 30} == false)

-- invalidation: only requesters missed (P04): failure to mail does not invalidate
#guard (mailingFailureInvalidatesOrder {listedCitiesAdvertised := 13, mailedToAllCountyClerks := true, mailedToAffectedAssociations := true, mailedToRequesters := false, noticeStatesTimeAndPlace := true, daysPublicationToHearing := 30, daysMailingToHearing := 30} == false)

end CaliforniaLaw.LAB.S1181
