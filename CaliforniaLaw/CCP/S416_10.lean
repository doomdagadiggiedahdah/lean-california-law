/-!
# Code of Civil Procedure § 416.10

Status: **passed**

## The law

Stats. 2006, Ch. 567, Sec. 7 (AB 2303, 2005-06 session). In force from 2007-01-01.

**P01** A summons may be served on a corporation by delivering a copy of the summons and the complaint by any of the following methods:

**P02** (a) To the person designated as agent for service of process as provided by any provision in Section 202, 1502, 2105, or 2107 of the Corporations Code (or Sections 3301 to 3303, inclusive, or Sections 6500 to 6504, inclusive, of the Corporations Code, as in effect on December 31, 1976, with respect to corporations to which they remain applicable).

**P03** (b) To the president, chief executive officer, or other head of the corporation, a vice president, a secretary or assistant secretary, a treasurer or assistant treasurer, a controller or chief financial officer, a general manager, or a person authorized by the corporation to receive service of process.

**P04** (c) If the corporation is a bank, to a cashier or assistant cashier or to a person specified in subdivision (a) or (b).

**P05** (d) If authorized by any provision in Section 1701, 1702, 2110, or 2111 of the Corporations Code (or Sections 3301 to 3303, inclusive, or Sections 6500 to 6504, inclusive, of the Corporations Code, as in effect on December 31, 1976, with respect to corporations to which they remain applicable), as provided by that provision.
-/

/-!
## Choices made where the text is open

- P03: "a secretary or assistant secretary" and "a treasurer or assistant treasurer": I merged each pair into one fact as the header does. Whether "general manager" and "controller" cover similar titles is left to a court.
- P02/P05: Whether a delivery is a valid agent or authorized under the listed Corporations Code sections is decided outside this section; taken as given facts.
- P01: "may be served" is read as permissive; other methods of service outside this section are not excluded.
-/

namespace CaliforniaLaw.CCP.S416_10

/-- Facts about delivery of summons to a corporation. -/
structure Case where
  /-- A copy of both the summons and the complaint was delivered (P01). -/
  deliveredSummonsAndComplaint : Bool := true
  /-- Delivered to the person designated as agent for service of process under Corporations Code 202, 1502, 2105 or 2107 (or the 1976 sections 3301-3303, 6500-6504 where still applicable) (P02). -/
  toDesignatedAgent : Bool := false
  /-- Delivered to the president, CEO or other head of the corporation (P03). -/
  toPresidentOrHead : Bool := false
  /-- Delivered to a vice president (P03). -/
  toVicePresident : Bool := false
  /-- Delivered to a secretary or assistant secretary (P03). -/
  toSecretary : Bool := false
  /-- Delivered to a treasurer or assistant treasurer (P03). -/
  toTreasurer : Bool := false
  /-- Delivered to a controller or chief financial officer (P03). -/
  toControllerOrCFO : Bool := false
  /-- Delivered to a general manager (P03). -/
  toGeneralManager : Bool := false
  /-- Delivered to a person authorized by the corporation to receive service of process (P03). -/
  toAuthorizedPerson : Bool := false
  /-- The corporation is a bank (P04). -/
  corpIsBank : Bool := false
  /-- Delivered to a cashier or assistant cashier (P04). -/
  toCashier : Bool := false
  /-- Delivered in a manner authorized by Corporations Code 1701, 1702, 2110 or 2111 (or the 1976 sections where still applicable), as that provision provides (P05). -/
  authorizedByCorpCodeProvision : Bool := false
  deriving DecidableEq, Repr

/-- Whether service of the summons on the corporation is valid under this section (true = yes) (P01-P05). Does NOT cover other methods of service outside this section. -/
-- P01: "A summons may be served on a corporation by delivering a copy of the summons and the
-- complaint by any of the following methods:"
-- P02: "(a) To the person designated as agent for service of process ..."
-- P03: "(b) To the president, chief executive officer, or other head of the corporation, a vice
-- president, a secretary or assistant secretary, a treasurer or assistant treasurer, a
-- controller or chief financial officer, a general manager, or a person authorized by the
-- corporation to receive service of process."
-- P04: "(c) If the corporation is a bank, to a cashier or assistant cashier or to a person
-- specified in subdivision (a) or (b)."
-- P05: "(d) If authorized by any provision in Section 1701, 1702, 2110, or 2111 ..., as provided
-- by that provision."
-- Any one method suffices; (c)'s reference to (a) or (b) adds nothing beyond them.
def serviceValid (c : Case) : Bool :=
  c.deliveredSummonsAndComplaint &&
    (c.toDesignatedAgent
      || (c.toPresidentOrHead || c.toVicePresident || c.toSecretary || c.toTreasurer
          || c.toControllerOrCFO || c.toGeneralManager || c.toAuthorizedPerson)
      || (c.corpIsBank && c.toCashier)
      || c.authorizedByCorpCodeProvision)

#guard serviceValid {} = false
#guard serviceValid { toDesignatedAgent := true } = true
#guard serviceValid { toPresidentOrHead := true } = true
#guard serviceValid { toVicePresident := true } = true
#guard serviceValid { toSecretary := true } = true
#guard serviceValid { toTreasurer := true } = true
#guard serviceValid { toControllerOrCFO := true } = true
#guard serviceValid { toGeneralManager := true } = true
#guard serviceValid { toAuthorizedPerson := true } = true
#guard serviceValid { toCashier := true } = false
#guard serviceValid { toCashier := true, corpIsBank := true } = true
#guard serviceValid { corpIsBank := true } = false
#guard serviceValid { authorizedByCorpCodeProvision := true } = true
#guard serviceValid { toDesignatedAgent := true, deliveredSummonsAndComplaint := false } = false
#guard serviceValid { corpIsBank := true, toCashier := true, deliveredSummonsAndComplaint := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no recipient (P01): no listed method
#guard (serviceValid {} == false)

-- designated agent (P02): (a)
#guard (serviceValid {toDesignatedAgent := true} == true)

-- president (P03): (b)
#guard (serviceValid {toPresidentOrHead := true} == true)

-- vice president (P03): (b)
#guard (serviceValid {toVicePresident := true} == true)

-- secretary (P03): (b)
#guard (serviceValid {toSecretary := true} == true)

-- treasurer (P03): (b)
#guard (serviceValid {toTreasurer := true} == true)

-- CFO (P03): (b)
#guard (serviceValid {toControllerOrCFO := true} == true)

-- general manager (P03): (b)
#guard (serviceValid {toGeneralManager := true} == true)

-- authorized person (P03): (b)
#guard (serviceValid {toAuthorizedPerson := true} == true)

-- bank cashier (P04): (c)
#guard (serviceValid {corpIsBank := true, toCashier := true} == true)

-- cashier of non-bank (P04): cashier only for banks
#guard (serviceValid {toCashier := true} == false)

-- bank, no recipient (P04): no listed person
#guard (serviceValid {corpIsBank := true} == false)

-- bank, president (P04): (c) allows person in (b)
#guard (serviceValid {corpIsBank := true, toPresidentOrHead := true} == true)

-- Corp Code authorized (P05): (d)
#guard (serviceValid {authorizedByCorpCodeProvision := true} == true)

-- president, not delivered (P01): copies must be delivered
#guard (serviceValid {deliveredSummonsAndComplaint := false, toPresidentOrHead := true} == false)

-- bank cashier, not delivered (P01): copies must be delivered
#guard (serviceValid {deliveredSummonsAndComplaint := false, corpIsBank := true, toCashier := true} == false)

end CaliforniaLaw.CCP.S416_10
