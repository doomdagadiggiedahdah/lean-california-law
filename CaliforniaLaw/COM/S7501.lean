/-!
# Commercial Code § 7501

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) The following rules apply to a negotiable tangible document of title:

**P02** (1) If the document’s original terms run to the order of a named person, the document is negotiated by the named person’s indorsement and delivery.

**P03** After the named person’s indorsement in blank or to bearer, any person may negotiate the document by delivery alone.

**P04** (2) If the document’s original terms run to bearer, it is negotiated by delivery alone.

**P05** (3) If the document’s original terms run to the order of a named person and it is delivered to the named person, the effect is the same as if the document had been negotiated.

**P06** (4) Negotiation of the document after it has been indorsed to a named person requires indorsement by the named person and
delivery.

**P07** (5) A document is duly negotiated if it is negotiated in the manner stated in this subdivision to a holder that purchases it in good faith, without notice of any defense against or claim to it on the part of any person, and for value, unless it is established that the negotiation is not in the regular course of business or financing or involves receiving the document in settlement or payment of a monetary obligation.

**P08** (b) The following rules apply to a negotiable electronic document of title:

**P09** (1) If the document’s original terms run to the order of a named person or to bearer, the document is negotiated by delivery of the document to another person.

**P10** Indorsement by the named person is not required to negotiate the document.

**P11** (2) If the document’s original terms run to the order of a named person and the named person has control of the document, the effect is the same as if the document had
been negotiated.

**P12** (3) A document is duly negotiated if it is negotiated in the manner stated in this subdivision to a holder that purchases it in good faith, without notice of any defense against or claim to it on the part of any person, and for value, unless it is established that the negotiation is not in the regular course of business or financing or involves taking delivery of the document in settlement or payment of a monetary obligation.

**P13** (c) Indorsement of a nonnegotiable document of title neither makes it negotiable nor adds to the transferee’s rights.

**P14** (d) The naming in a negotiable bill of lading of a person to be notified of the arrival of the goods does not limit the negotiability of the bill or constitute notice to a purchaser of the bill of any interest of that person in the goods.
-/

/-!
## Choices made where the text is open

- (a)(5) says "receiving the document in settlement" and (b)(3) says "taking delivery of the document in settlement". I treat these as the same single header fact. They may differ.
- Where the document runs to a named person and is delivered to that person ((a)(3), (b)(2)), I count it as negotiated, so it can also be duly negotiated if the other conditions hold. The text says only "the same as if", so this is the plainest reading.
- The section requires a "holder" who purchases. I assumed the header facts goodFaith, withoutNotice and forValue stand in for that, and did not model separate holder status.
- The header has no separate fact for the electronic case where the document is delivered to the named person himself or herself. I treat "delivered" as delivery to another person.
- For the "unless it is established" clause, I treat the header facts notRegularCourse and inSettlementOfMoneyObligation as already established. Who bears the burden of proof is not modelled.
- Subdivision (d), on a person named to be notified in a bill of lading, is not modelled. The header has no fact for it.
- Whether a document that only has "the same effect as if negotiated" (P05 delivery to the named person; P11 named person's control) can be "duly negotiated" as "negotiated in the manner stated in this subdivision"; omitted from due-negotiation tests.
-/

/-!
## Points a checker marked as unclear or missing

- P05/P11 - delivery to the named person (tangible) or the named person's control (electronic) has 'the same effect as if negotiated'. The code treats these as negotiation for due-negotiation purposes too, which is a fair reading.
- P06 - (a)(4) says that once a tangible document has been indorsed to a named person, negotiation requires that person's indorsement and delivery. This holds even if its original terms ran to bearer. No fact records a special indorsement on a bearer document, and the code negotiates any delivered bearer document by delivery alone.
- P14 - the notify-party rule for bills of lading is not modeled.
-/

namespace CaliforniaLaw.COM.S7501

/-- Kind of document of title. -/
inductive DocKind where
  /-- A negotiable tangible (paper) document (subdivision (a)). -/
  | negotiableTangible
  /-- A negotiable electronic document (subdivision (b)). -/
  | negotiableElectronic
  /-- A nonnegotiable document (subdivision (c)). -/
  | nonnegotiable
  deriving DecidableEq, Repr

/-- To whom the document's original terms run. -/
inductive Terms where
  /-- To the order of a named person. -/
  | toOrderOfNamedPerson
  /-- To bearer. -/
  | toBearer
  deriving DecidableEq, Repr

/-- Facts about the negotiation of a document of title (COM 7501). -/
structure Case where
  /-- P01/P08/P13: kind of document. -/
  kind : DocKind := DocKind.negotiableTangible
  /-- P02/P04/P09: original terms of the document. -/
  terms : Terms := Terms.toOrderOfNamedPerson
  /-- P02/P03/P06: (tangible only) the indorsement needed has been made: by the original named person, or, if the document was indorsed to another named person, by that person; or the named person indorsed in blank or to bearer. -/
  requiredIndorsementMade : Bool := false
  /-- P02-P04/P09: the document was delivered (transferred) to another person. -/
  delivered : Bool := false
  /-- P05: (tangible) the document was delivered to the named person it runs to the order of. -/
  deliveredToNamedPerson : Bool := false
  /-- P11: (electronic) the named person it runs to the order of has control of the document. -/
  namedPersonHasControl : Bool := false
  /-- P07/P12: the transferee is a holder who purchases in good faith. -/
  goodFaith : Bool := false
  /-- P07/P12: the holder purchases without notice of any defense against or claim to it by any person. -/
  withoutNotice : Bool := false
  /-- P07/P12: the holder gave value. -/
  forValue : Bool := false
  /-- P07/P12: it is established that the negotiation is not in the regular course of business or financing. -/
  notRegularCourse : Bool := false
  /-- P07/P12: the document was received or taken in settlement or payment of a monetary obligation. -/
  inSettlementOfMoneyObligation : Bool := false
  deriving DecidableEq, Repr

/-- P02-P11/P13: 1 if the document has been negotiated in the manner stated (tangible: indorsement and delivery for order paper, delivery alone for bearer, or delivery to the named person; electronic: delivery, or named person's control); 0 otherwise, always 0 for nonnegotiable. Does NOT cover due negotiation. -/
/- Tangible: "(2) If the document's original terms run to bearer, it is negotiated by delivery alone."
   "(1) If the document's original terms run to the order of a named person, the document is negotiated by
   the named person's indorsement and delivery. After the named person's indorsement in blank or to bearer,
   any person may negotiate the document by delivery alone." "(4) Negotiation of the document after it has
   been indorsed to a named person requires indorsement by the named person and delivery."
   "(3) If the document's original terms run to the order of a named person and it is delivered to the named
   person, the effect is the same as if the document had been negotiated."
   Electronic: "(1) If the document's original terms run to the order of a named person or to bearer, the
   document is negotiated by delivery of the document to another person. Indorsement ... is not required."
   "(2) ... the named person has control of the document, the effect is the same as if the document had
   been negotiated."
   "(c) Indorsement of a nonnegotiable document of title neither makes it negotiable nor adds to the
   transferee's rights." -/
def isNegotiated (c : Case) : Nat :=
  match c.kind with
  | DocKind.nonnegotiable => 0
  | DocKind.negotiableTangible =>
    match c.terms with
    | Terms.toBearer => if c.delivered then 1 else 0
    | Terms.toOrderOfNamedPerson =>
      if (c.requiredIndorsementMade && c.delivered) || c.deliveredToNamedPerson then 1 else 0
  | DocKind.negotiableElectronic =>
    match c.terms with
    | Terms.toBearer => if c.delivered then 1 else 0
    | Terms.toOrderOfNamedPerson =>
      if c.delivered || c.namedPersonHasControl then 1 else 0

/-- P07/P12: 1 if the document is duly negotiated: negotiated, to a holder in good faith, without notice, for value, and not shown to be outside the regular course or taken in settlement of a monetary obligation; 0 otherwise. -/
/- "A document is duly negotiated if it is negotiated in the manner stated in this subdivision to a holder
   that purchases it in good faith, without notice of any defense against or claim to it on the part of any
   person, and for value, unless it is established that the negotiation is not in the regular course of
   business or financing or involves receiving the document in settlement or payment of a monetary
   obligation."
   All three of good faith, no notice, value are needed; either "unless" ground defeats it. -/
def isDulyNegotiated (c : Case) : Nat :=
  if isNegotiated c = 1 && c.goodFaith && c.withoutNotice && c.forValue
      && !c.notRegularCourse && !c.inSettlementOfMoneyObligation then 1 else 0

#guard isNegotiated { terms := Terms.toBearer, delivered := true } = 1
#guard isNegotiated { terms := Terms.toBearer, delivered := false } = 0
#guard isNegotiated { requiredIndorsementMade := true, delivered := true } = 1
#guard isNegotiated { requiredIndorsementMade := false, delivered := true } = 0
#guard isNegotiated { requiredIndorsementMade := true, delivered := false } = 0
#guard isNegotiated { deliveredToNamedPerson := true } = 1
#guard isNegotiated { kind := DocKind.negotiableElectronic, delivered := true } = 1
#guard isNegotiated { kind := DocKind.negotiableElectronic, namedPersonHasControl := true } = 1
#guard isNegotiated { kind := DocKind.negotiableElectronic } = 0
#guard isNegotiated { kind := DocKind.nonnegotiable, terms := Terms.toBearer, delivered := true, requiredIndorsementMade := true } = 0
#guard isDulyNegotiated { terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := true } = 1
#guard isDulyNegotiated { terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := false } = 0
#guard isDulyNegotiated { terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := false, forValue := true } = 0
#guard isDulyNegotiated { terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := true, notRegularCourse := true } = 0
#guard isDulyNegotiated { terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := true, inSettlementOfMoneyObligation := true } = 0
#guard isDulyNegotiated { terms := Terms.toBearer, delivered := false, goodFaith := true, withoutNotice := true, forValue := true } = 0
#guard isDulyNegotiated { kind := DocKind.negotiableElectronic, delivered := true, goodFaith := true, withoutNotice := true, forValue := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tangible order, indorsed and delivered (P02): indorsement and delivery
#guard (isNegotiated {requiredIndorsementMade := true, delivered := true} == 1)

-- tangible order, delivered without indorsement (P02): order paper needs indorsement
#guard (isNegotiated {delivered := true} == 0)

-- tangible order, indorsed not delivered (P02): needs delivery
#guard (isNegotiated {requiredIndorsementMade := true} == 0)

-- tangible bearer, delivered (P04): bearer paper by delivery alone
#guard (isNegotiated {terms := Terms.toBearer, delivered := true} == 1)

-- tangible bearer, not delivered (P04): no delivery
#guard (isNegotiated {terms := Terms.toBearer} == 0)

-- tangible order, delivered to named person (P05): same effect as negotiation
#guard (isNegotiated {deliveredToNamedPerson := true} == 1)

-- electronic order, delivered without indorsement (P09 P10): indorsement not required
#guard (isNegotiated {kind := DocKind.negotiableElectronic, delivered := true} == 1)

-- electronic bearer, delivered (P09): delivery
#guard (isNegotiated {kind := DocKind.negotiableElectronic, terms := Terms.toBearer, delivered := true} == 1)

-- electronic order, named person has control (P11): same effect as negotiation
#guard (isNegotiated {kind := DocKind.negotiableElectronic, namedPersonHasControl := true} == 1)

-- electronic, nothing done (P09): no delivery or control
#guard (isNegotiated {kind := DocKind.negotiableElectronic} == 0)

-- nonnegotiable indorsed and delivered (P13): indorsement does not make it negotiable
#guard (isNegotiated {kind := DocKind.nonnegotiable, requiredIndorsementMade := true, delivered := true} == 0)

-- duly negotiated tangible bearer (P04 P07): all elements
#guard (isDulyNegotiated {terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := true} == 1)

-- duly negotiated tangible order (P02 P07): all elements
#guard (isDulyNegotiated {requiredIndorsementMade := true, delivered := true, goodFaith := true, withoutNotice := true, forValue := true} == 1)

-- not regular course (P07): established outside regular course
#guard (isDulyNegotiated {terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := true, notRegularCourse := true} == 0)

-- settlement of money obligation (P07): received in settlement of monetary obligation
#guard (isDulyNegotiated {terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true, forValue := true, inSettlementOfMoneyObligation := true} == 0)

-- no good faith (P07): needs good faith
#guard (isDulyNegotiated {terms := Terms.toBearer, delivered := true, withoutNotice := true, forValue := true} == 0)

-- with notice (P07): needs no notice
#guard (isDulyNegotiated {terms := Terms.toBearer, delivered := true, goodFaith := true, forValue := true} == 0)

-- no value (P07): needs value
#guard (isDulyNegotiated {terms := Terms.toBearer, delivered := true, goodFaith := true, withoutNotice := true} == 0)

-- order paper without indorsement, otherwise good (P02 P07): not negotiated
#guard (isDulyNegotiated {delivered := true, goodFaith := true, withoutNotice := true, forValue := true} == 0)

-- duly negotiated electronic (P09 P12): all elements
#guard (isDulyNegotiated {kind := DocKind.negotiableElectronic, delivered := true, goodFaith := true, withoutNotice := true, forValue := true} == 1)

-- electronic in settlement (P12): taken in settlement of monetary obligation
#guard (isDulyNegotiated {kind := DocKind.negotiableElectronic, delivered := true, goodFaith := true, withoutNotice := true, forValue := true, inSettlementOfMoneyObligation := true} == 0)

-- nonnegotiable all good (P13): not negotiable
#guard (isDulyNegotiated {kind := DocKind.nonnegotiable, terms := Terms.toBearer, requiredIndorsementMade := true, delivered := true, goodFaith := true, withoutNotice := true, forValue := true} == 0)

end CaliforniaLaw.COM.S7501
