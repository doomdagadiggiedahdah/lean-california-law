/-!
# Code of Civil Procedure § 413.10

Status: **passed**

## The law

Stats. 1984, Ch. 191, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Except as otherwise provided by statute, a summons shall be served on a person:

**P02** (a) Within this state, as provided in this chapter.

**P03** (b) Outside this state but within the United States, as provided in this chapter or as prescribed by the law of the place where the person is served.

**P04** (c) Outside the United States, as provided in this chapter or as directed by the court in which the action is pending, or, if the court before or after service finds that the
service is reasonably calculated to give actual notice, as prescribed by the law of the place where the person is served or as directed by the foreign authority in response to a letter rogatory.

**P05** These rules are subject to the provisions of the Convention on the “Service Abroad of Judicial and Extrajudicial Documents” in Civil or Commercial Matters (Hague Service Convention).
-/

/-!
## Choices made where the text is open

- (c) the court finding "reasonably calculated to give actual notice": read as required for both place-law service and foreign-authority-directed service; it could be read as applying to only one.
- P05 "subject to the Convention": read as requiring Convention compliance whenever it applies (not only abroad). Whether it displaces or merely adds to this section is for a court.
- When another statute provides otherwise the function returns false, as the header says, though the other statute might allow service.
- Exact in-force date of the 1984 text is not in the files.
- Whether service complying with the Hague Service Convention but by none of the manners in (a)-(c) is permitted by this section.
-/

/-!
## Points a checker marked as unclear or missing

- When another statute provides otherwise, the code returns false (the section does not decide). Under P01 this section then yields to that statute. Returning false rather than 'permitted under the other statute' is a documented modelling choice, since this section gives no answer.
- P05 'subject to' the Hague Convention is modelled as requiring compliance whenever the Convention applies. The section gives no further detail, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S413_10

/-- Where the person is served (P02-P04). -/
inductive Place where
  /-- Within this state (P02). -/
  | inState
  /-- Outside this state but within the United States (P03). -/
  | otherUS
  /-- Outside the United States (P04). -/
  | outsideUS
  deriving DecidableEq, Repr

/-- Facts about one service of a summons. -/
structure Case where
  /-- Where the person is served (P02-P04). -/
  place : Place := Place.inState
  /-- Another statute provides otherwise for this service (P01). -/
  otherStatuteProvides : Bool := false
  /-- Service was made as provided in this chapter (P02-P04). -/
  asChapterProvides : Bool := false
  /-- Service was made as prescribed by the law of the place where the person is served (P03, P04). -/
  asPlaceLawPrescribes : Bool := false
  /-- Service was made as directed by the court in which the action is pending (P04). -/
  asCourtDirected : Bool := false
  /-- The court, before or after service, found that the service is reasonably calculated to give actual notice (P04). -/
  courtFoundReasonablyCalculated : Bool := false
  /-- Service was made as directed by the foreign authority in response to a letter rogatory (P04). -/
  asForeignAuthorityDirected : Bool := false
  /-- The Hague Service Convention applies to this service (P05). -/
  hagueApplies : Bool := false
  /-- The service complies with the Hague Service Convention (P05). -/
  hagueComplied : Bool := false
  deriving DecidableEq, Repr

-- Helper: the manner allowed by (a), (b) or (c), before the Convention.
def mannerByPlace (c : Case) : Bool :=
  match c.place with
  | Place.inState => c.asChapterProvides
  | Place.otherUS => c.asChapterProvides || c.asPlaceLawPrescribes
  | Place.outsideUS =>
      c.asChapterProvides || c.asCourtDirected
        || (c.courtFoundReasonablyCalculated
            && (c.asPlaceLawPrescribes || c.asForeignAuthorityDirected))

/-- Whether the manner of service is permitted by this section (P01-P05), assuming no other statute provides otherwise; if another statute provides otherwise, this section does not decide and the answer is false. Does NOT cover whether service was otherwise proper. -/
-- "Except as otherwise provided by statute, a summons shall be served on a person: (a) Within this state, as provided in this chapter. (b) Outside this state but within the United States, as provided in this chapter or as prescribed by the law of the place where the person is served. (c) Outside the United States, as provided in this chapter or as directed by the court ..., or, if the court before or after service finds that the service is reasonably calculated to give actual notice, as prescribed by the law of the place ... or as directed by the foreign authority in response to a letter rogatory. These rules are subject to the provisions of the Convention ..."
-- Reading: the court finding qualifies both place law and foreign authority direction; when the Convention applies, compliance is also required.
def serviceMannerPermitted (c : Case) : Bool :=
  if c.otherStatuteProvides then false
  else mannerByPlace c && (!c.hagueApplies || c.hagueComplied)

#guard serviceMannerPermitted { place := Place.inState, asChapterProvides := true } = true
#guard serviceMannerPermitted { place := Place.inState, asPlaceLawPrescribes := true } = false
#guard serviceMannerPermitted { place := Place.otherUS, asPlaceLawPrescribes := true } = true
#guard serviceMannerPermitted { place := Place.otherUS, asChapterProvides := true } = true
#guard serviceMannerPermitted { place := Place.otherUS, asCourtDirected := true } = false
#guard serviceMannerPermitted { place := Place.outsideUS, asCourtDirected := true } = true
#guard serviceMannerPermitted { place := Place.outsideUS, asPlaceLawPrescribes := true } = false
#guard serviceMannerPermitted { place := Place.outsideUS, asPlaceLawPrescribes := true, courtFoundReasonablyCalculated := true } = true
#guard serviceMannerPermitted { place := Place.outsideUS, asForeignAuthorityDirected := true, courtFoundReasonablyCalculated := true } = true
#guard serviceMannerPermitted { place := Place.outsideUS, asForeignAuthorityDirected := true } = false
#guard serviceMannerPermitted { place := Place.outsideUS, asChapterProvides := true, hagueApplies := true } = false
#guard serviceMannerPermitted { place := Place.outsideUS, asChapterProvides := true, hagueApplies := true, hagueComplied := true } = true
#guard serviceMannerPermitted { place := Place.inState, asChapterProvides := true, otherStatuteProvides := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- in state per chapter (P01 P02): (a)
#guard (serviceMannerPermitted {place := Place.inState, asChapterProvides := true} == true)

-- in state place law only (P02): in state only the chapter
#guard (serviceMannerPermitted {place := Place.inState, asPlaceLawPrescribes := true} == false)

-- in state court directed only (P02): in state only the chapter
#guard (serviceMannerPermitted {place := Place.inState, asCourtDirected := true} == false)

-- in state nothing (P02): no permitted manner
#guard (serviceMannerPermitted {place := Place.inState} == false)

-- other statute provides (P01): except as otherwise provided; per header false
#guard (serviceMannerPermitted {place := Place.inState, asChapterProvides := true, otherStatuteProvides := true} == false)

-- other US per chapter (P03): (b)
#guard (serviceMannerPermitted {place := Place.otherUS, asChapterProvides := true} == true)

-- other US place law (P03): (b)
#guard (serviceMannerPermitted {place := Place.otherUS, asPlaceLawPrescribes := true} == true)

-- other US court directed only (P03): (b) does not allow court direction
#guard (serviceMannerPermitted {place := Place.otherUS, asCourtDirected := true} == false)

-- outside US per chapter (P04): (c)
#guard (serviceMannerPermitted {place := Place.outsideUS, asChapterProvides := true} == true)

-- outside US court directed (P04): (c)
#guard (serviceMannerPermitted {place := Place.outsideUS, asCourtDirected := true} == true)

-- outside US place law without finding (P04): needs finding
#guard (serviceMannerPermitted {place := Place.outsideUS, asPlaceLawPrescribes := true} == false)

-- outside US place law with finding (P04): (c)
#guard (serviceMannerPermitted {place := Place.outsideUS, asPlaceLawPrescribes := true, courtFoundReasonablyCalculated := true} == true)

-- outside US letter rogatory without finding (P04): needs finding
#guard (serviceMannerPermitted {place := Place.outsideUS, asForeignAuthorityDirected := true} == false)

-- outside US letter rogatory with finding (P04): (c)
#guard (serviceMannerPermitted {place := Place.outsideUS, asForeignAuthorityDirected := true, courtFoundReasonablyCalculated := true} == true)

-- outside US finding but no manner (P04): no manner used
#guard (serviceMannerPermitted {place := Place.outsideUS, courtFoundReasonablyCalculated := true} == false)

-- Hague applies and complied (P04 P05): chapter manner and Convention satisfied
#guard (serviceMannerPermitted {place := Place.outsideUS, asChapterProvides := true, hagueApplies := true, hagueComplied := true} == true)

-- Hague applies not complied (P04 P05): rules subject to the Convention
#guard (serviceMannerPermitted {place := Place.outsideUS, asChapterProvides := true, hagueApplies := true, hagueComplied := false} == false)

-- Hague not applicable (P04 P05): Convention not in play
#guard (serviceMannerPermitted {place := Place.outsideUS, asCourtDirected := true, hagueApplies := false} == true)

end CaliforniaLaw.CCP.S413_10
