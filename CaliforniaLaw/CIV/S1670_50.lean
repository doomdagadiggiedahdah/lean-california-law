/-!
# Civil Code § 1670.50

Status: **passed**

## The law

Stats. 2024, Ch. 516, Sec. 2 (AB 2992, 2023-24 session). In force from 2025-01-01.

**P01** (a) A buyer-broker representation agreement shall be executed between a buyer’s agent and a buyer as soon as practicable, but no later than the execution of the buyer’s offer to purchase real property.

**P02** (b) The buyer-broker representation agreement shall include, but not be limited to, terms related to all of the following:

**P03** (1) Compensation of the real estate broker.

**P04** (2) Services to be rendered.

**P05** (3) When compensation is due.

**P06** (4) Contract termination.

**P07** (c) Prior to execution of a buyer-broker representation agreement between the buyer and the buyers’s agent, the buyer’s agent shall provide the disclosure form required by Section 2079.14 to the buyer.

**P08** (d) (1) A buyer-broker representation agreement shall not last longer than three months from the date the agreement was made.

**P09** This paragraph shall not apply to a buyer-broker representation agreement entered into between a real estate broker and a corporation, limited liability company, or partnership.

**P10** (2) A buyer-broker representation agreement shall not renew automatically, and a renewal of a buyer-broker representation agreement shall be in writing and be dated and signed by all parties to the agreement.

**P11** A renewal of a buyer-broker representation agreement subject to paragraph (1) shall not last
longer than three months from the date the renewal was made.

**P12** (3) A buyer-broker representation agreement that is made in violation of this subdivision is void and unenforceable.

**P13** (e) A person licensed pursuant to Division 4 (commencing with Section 10000) of the Business and Professions Code who violates this section shall be deemed to have violated that person’s licensing law.

**P14** (f) For the purposes of this section, “buyer-broker representation agreement” means the same as it is defined in subdivision (p) of Section 2079.13.
-/

/-!
## Choices made where the text is open

- A term or renewal with no fixed end date (non-entity party) is treated as longer than three months, since it cannot be shown to end within three months. Please confirm.
- "Three months from the date made" is read as the same day of the month three months later, with that day inclusive and no clamping of short months.
- P11 says a renewal "subject to paragraph (1)" is capped at three months; we read that as renewals of non-entity agreements. The renewal's writing/dated/signed rule applies to all parties.
- If the agreement is not a buyer-broker agreement (per Section 2079.13(p)), we treat the section as not applying (not void, no violation).
- A void agreement for a non-licensee: isVoid does not depend on licensure. (d)(3) "void" is assumed to cover renewals as well as the original agreement.
- "As soon as practicable" is a given fact (executedAsSoonAsPracticable); a court decides it.
- An end date exactly three calendar months after the made date (e.g. made 2025-01-01, ends 2025-04-01): whether the end date is inclusive, making it slightly longer than three months.
- An agreement or renewal with no fixed end date (endDate none): whether it "lasts longer than three months" when it may end sooner by event or termination.
-/

/-!
## Points a checker marked as unclear or missing

- threeMonthsAfter does not clamp short months. For example, 2025-11-30 plus three months becomes '2026-02-30', so an end date of 2026-03-01 is a violation. Whether three months from Nov 30 ends Feb 28 or early March is a fair calendar question the text does not settle.
- an agreement or renewal with no fixed end date (endDate = none) is treated as lasting longer than three months. This is a defensible reading of 'shall not last longer than three months'.
- a defective renewal makes the original agreement void under isVoid. P12 says an agreement 'made in violation of this subdivision' is void, so tying renewal defects to the original agreement is one fair reading.
- P13 applies to any licensee who violates the section, not only the buyer's agent. The single agentIsLicensee field cannot express a violation by a different licensed person.
-/

namespace CaliforniaLaw.CIV.S1670_50

/-- A calendar date. -/
structure Date where
  year : Nat := 2025
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A renewal of a buyer-broker representation agreement (P10, P11). -/
structure Renewal where
  /-- Date the renewal was made (P11). -/
  madeDate : Date := {}
  /-- Date the renewal period ends; none if the renewal has no fixed end date and runs until terminated or until some event (P11). -/
  endDate : Option Date := none
  /-- The renewal is in writing, dated, and signed by all parties (P10). -/
  writtenDatedSignedByAll : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one buyer-broker representation agreement. -/
structure Case where
  /-- It is a "buyer-broker representation agreement" as defined in Section 2079.13(p); left to that section (P14). -/
  isBuyerBrokerAgreement : Bool := true
  /-- Date the agreement was executed/made (P01, P08). -/
  executionDate : Date := {}
  /-- The agreement was executed no later than the execution of the buyer's offer to purchase, judged by actual order including time of day when both are on the same day. True also if no offer has yet been executed (P01). -/
  executedNoLaterThanOffer : Bool := true
  /-- The agreement was executed as soon as practicable (P01). A separate requirement from the offer deadline. -/
  executedAsSoonAsPracticable : Bool := true
  /-- Date the agreement's term ends; none if it has no fixed end date (for example it runs until the buyer buys a home or until terminated) (P08). -/
  endDate : Option Date := none
  /-- The other party to the agreement with the broker is a corporation, LLC, or partnership (P09). -/
  partyIsEntity : Bool := false
  /-- Agreement includes terms on compensation of the broker (P03). -/
  hasCompensationTerm : Bool := true
  /-- Agreement includes terms on services to be rendered (P04). -/
  hasServicesTerm : Bool := true
  /-- Agreement includes terms on when compensation is due (P05). -/
  hasCompensationDueTerm : Bool := true
  /-- Agreement includes terms on contract termination (P06). -/
  hasTerminationTerm : Bool := true
  /-- Buyer's agent gave the buyer the Section 2079.14 disclosure form before the agreement was executed (P07). -/
  disclosureGivenBeforeExecution : Bool := true
  /-- The agreement renews automatically (P10). -/
  autoRenews : Bool := false
  /-- Renewals of the agreement (P10, P11). -/
  renewals : List Renewal := []
  /-- The buyer's agent is licensed under Division 4 (commencing with Section 10000) of the Business and Professions Code (P13). -/
  agentIsLicensee : Bool := true
  deriving DecidableEq, Repr

/-- Helper: sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: the same day of the month, three calendar months later (no clamping of short months). -/
def threeMonthsAfter (d : Date) : Date :=
  if d.month > 9 then { year := d.year + 1, month := d.month - 9, day := d.day }
  else { d with month := d.month + 3 }

/-- Helper: a period starting at `start` with end `e` lasts no longer than three months. No end date counts as longer (see the open points above). -/
def withinThreeMonths (start : Date) (e : Option Date) : Bool :=
  match e with
  | none => false
  | some x => decide (dateKey x ≤ dateKey (threeMonthsAfter start))

/-- Helper: a renewal violates (d)(2) or (d)(1)'s renewal limit. The three-month cap applies only to non-entity parties (P09, P11). -/
def renewalViolates (partyIsEntity : Bool) (r : Renewal) : Bool :=
  !r.writtenDatedSignedByAll
    || (!partyIsEntity && !withinThreeMonths r.madeDate r.endDate)

/-- Helper: any violation of subdivision (d). -/
def violatesSubdivisionD (c : Case) : Bool :=
  (!c.partyIsEntity && !withinThreeMonths c.executionDate c.endDate)
    || c.autoRenews
    || c.renewals.any (renewalViolates c.partyIsEntity)

/-- True if the agreement is void and unenforceable because it was made in violation of subdivision (d): term over three months (unless party is an entity), automatic renewal, renewal not in writing/dated/signed, or renewal over three months (P08-P12). Does not cover violations of subdivisions (a)-(c). -/
/- "(d)(1) A buyer-broker representation agreement shall not last longer than three months from the date the agreement was made. This paragraph shall not apply to a buyer-broker representation agreement entered into between a real estate broker and a corporation, limited liability company, or partnership.
   (2) ... shall not renew automatically, and a renewal ... shall be in writing and be dated and signed by all parties to the agreement. A renewal ... subject to paragraph (1) shall not last longer than three months from the date the renewal was made.
   (3) A buyer-broker representation agreement that is made in violation of this subdivision is void and unenforceable." -/
def isVoid (c : Case) : Bool :=
  c.isBuyerBrokerAgreement && violatesSubdivisionD c

/-- True if a licensed agent is deemed to have violated their licensing law because this section was violated in any subdivision (a)-(d), including the timing rule and as-soon-as-practicable rule of (a) (P01, P13). False if the agent is not a licensee. -/
/- "(a) ... shall be executed ... as soon as practicable, but no later than the execution of the buyer's offer to purchase real property.
   (b) ... shall include ... compensation; services; when compensation is due; contract termination.
   (c) Prior to execution ... the buyer's agent shall provide the disclosure form required by Section 2079.14 to the buyer.
   (e) A person licensed ... who violates this section shall be deemed to have violated that person's licensing law." -/
def violatesLicensingLaw (c : Case) : Bool :=
  c.agentIsLicensee && c.isBuyerBrokerAgreement &&
    (!c.executedAsSoonAsPracticable
      || !c.executedNoLaterThanOffer
      || !c.hasCompensationTerm
      || !c.hasServicesTerm
      || !c.hasCompensationDueTerm
      || !c.hasTerminationTerm
      || !c.disclosureGivenBeforeExecution
      || violatesSubdivisionD c)

-- Tests. Default case: executed 2025-01-01, no end date (violates (d)(1) as non-entity).
#guard isVoid { endDate := some { year := 2025, month := 4, day := 1 } } == false
#guard isVoid { endDate := some { year := 2025, month := 4, day := 2 } } == true
#guard isVoid { endDate := some { year := 2025, month := 3, day := 31 } } == false
#guard isVoid {} == true
#guard isVoid { partyIsEntity := true } == false
#guard isVoid { partyIsEntity := true, autoRenews := true } == true
#guard isVoid { endDate := some { year := 2025, month := 4, day := 1 }, renewals := [{ madeDate := { year := 2025, month := 4, day := 1 }, endDate := some { year := 2025, month := 7, day := 1 }, writtenDatedSignedByAll := true }] } == false
#guard isVoid { endDate := some { year := 2025, month := 4, day := 1 }, renewals := [{ madeDate := { year := 2025, month := 4, day := 1 }, endDate := some { year := 2025, month := 7, day := 2 }, writtenDatedSignedByAll := true }] } == true
#guard isVoid { endDate := some { year := 2025, month := 4, day := 1 }, renewals := [{ madeDate := { year := 2025, month := 4, day := 1 }, endDate := some { year := 2025, month := 5, day := 1 }, writtenDatedSignedByAll := false }] } == true
#guard isVoid { partyIsEntity := true, renewals := [{ madeDate := { year := 2025, month := 4, day := 1 }, writtenDatedSignedByAll := true }] } == false
#guard isVoid { executionDate := { year := 2025, month := 11, day := 30 }, endDate := some { year := 2026, month := 2, day := 28 } } == false
#guard isVoid { isBuyerBrokerAgreement := false } == false
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 1 } } == false
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 1 }, executedNoLaterThanOffer := false } == true
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 1 }, executedAsSoonAsPracticable := false } == true
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 1 }, hasTerminationTerm := false } == true
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 1 }, disclosureGivenBeforeExecution := false } == true
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 2 } } == true
#guard violatesLicensingLaw { endDate := some { year := 2025, month := 4, day := 2 }, agentIsLicensee := false } == false
#guard violatesLicensingLaw { partyIsEntity := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ends 3-31 from 1-1 (P08): within three months of January 1
#guard (isVoid {endDate := some ⟨2025, 3, 31⟩} == false)

-- ends 4-2 from 1-1 (P08 P12): more than three months from January 1
#guard (isVoid {endDate := some ⟨2025, 4, 2⟩} == true)

-- ends 6-30 (P08 P12): six months
#guard (isVoid {endDate := some ⟨2025, 6, 30⟩} == true)

-- entity one year (P09): paragraph (1) does not apply to entity agreements
#guard (isVoid {endDate := some ⟨2025, 12, 31⟩, partyIsEntity := true} == false)

-- entity auto-renew (P09 P10 P12): entity exemption only covers paragraph (1); auto-renewal barred
#guard (isVoid {endDate := some ⟨2025, 3, 1⟩, partyIsEntity := true, autoRenews := true} == true)

-- auto-renew (P10 P12): shall not renew automatically
#guard (isVoid {endDate := some ⟨2025, 3, 1⟩, autoRenews := true} == true)

-- good renewal (P10 P11): written renewal within three months
#guard (isVoid {endDate := some ⟨2025, 3, 31⟩, renewals := [{madeDate := ⟨2025, 4, 1⟩, endDate := some ⟨2025, 6, 30⟩, writtenDatedSignedByAll := true}]} == false)

-- long renewal (P11 P12): renewal longer than three months
#guard (isVoid {endDate := some ⟨2025, 3, 31⟩, renewals := [{madeDate := ⟨2025, 4, 1⟩, endDate := some ⟨2025, 7, 2⟩, writtenDatedSignedByAll := true}]} == true)

-- unwritten renewal (P10 P12): renewal must be written, dated and signed
#guard (isVoid {endDate := some ⟨2025, 3, 31⟩, renewals := [{madeDate := ⟨2025, 4, 1⟩, endDate := some ⟨2025, 5, 1⟩, writtenDatedSignedByAll := false}]} == true)

-- entity long written renewal (P09 P11): renewal limit applies only to renewals subject to paragraph (1)
#guard (isVoid {endDate := some ⟨2025, 12, 31⟩, partyIsEntity := true, renewals := [{madeDate := ⟨2026, 1, 1⟩, endDate := some ⟨2026, 12, 31⟩, writtenDatedSignedByAll := true}]} == false)

-- entity unwritten renewal (P09 P10 P12): writing requirement applies to entities
#guard (isVoid {endDate := some ⟨2025, 12, 31⟩, partyIsEntity := true, renewals := [{madeDate := ⟨2026, 1, 1⟩, endDate := some ⟨2026, 2, 1⟩, writtenDatedSignedByAll := false}]} == true)

-- not a buyer-broker agreement (P14): section only covers buyer-broker representation agreements
#guard (isVoid {isBuyerBrokerAgreement := false, endDate := some ⟨2026, 1, 1⟩} == false)

-- disclosure missing does not void (P07 P12): voidness only for subdivision (d) violations
#guard (isVoid {endDate := some ⟨2025, 3, 1⟩, disclosureGivenBeforeExecution := false} == false)

-- license: no violation (P13): all requirements met
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩} == false)

-- license: no compensation term (P03 P13): required term missing
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩, hasCompensationTerm := false} == true)

-- license: no termination term (P06 P13): required term missing
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩, hasTerminationTerm := false} == true)

-- license: no disclosure (P07 P13): disclosure required before execution
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩, disclosureGivenBeforeExecution := false} == true)

-- license: not ASAP (P01 P13): must execute as soon as practicable
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩, executedAsSoonAsPracticable := false} == true)

-- license: after offer (P01 P13): must execute no later than offer
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩, executedNoLaterThanOffer := false} == true)

-- license: not licensee (P13): only licensees
#guard (violatesLicensingLaw {endDate := some ⟨2025, 3, 1⟩, disclosureGivenBeforeExecution := false, agentIsLicensee := false} == false)

-- license: six-month term (P08 P13): subdivision (d) violated
#guard (violatesLicensingLaw {endDate := some ⟨2025, 6, 30⟩} == true)

-- license: entity six months (P09 P13): no violation for entity
#guard (violatesLicensingLaw {endDate := some ⟨2025, 6, 30⟩, partyIsEntity := true} == false)

end CaliforniaLaw.CIV.S1670_50
