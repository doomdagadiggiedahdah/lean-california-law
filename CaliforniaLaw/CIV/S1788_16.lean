/-!
# Civil Code § 1788.16

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 10 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** It is unlawful, with respect to attempted collection of a covered debt, for a debt collector, creditor, or an attorney to send a communication that simulates legal or judicial process or that gives the appearance of being authorized, issued, or approved by a governmental agency or attorney when it is not.

**P02** Any violation of the provisions of this section is a misdemeanor punishable by imprisonment in the county jail not exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500) or by both.
-/

/-!
## Choices made where the text is open

- "when it is not" could attach to both limbs or only to the appearance limb; I read it as only the appearance limb (simulating legal process alone is a violation).
- "covered debt" is not defined in this section; I take it as given by the header field.
- Whether "when it is not" also limits "simulates legal or judicial process": a communication that simulates process while actually being authorized/issued by the agency or attorney could be read either way.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies 'when it is not' only to the appearance-of-authorization limb, so simulating legal or judicial process is enough by itself. The phrase could also be read as qualifying the simulation limb, but simulating process implies that it is not real process, so the code's reading is fair.
-/

namespace CaliforniaLaw.CIV.S1788_16

/-- Facts about one communication sent in attempting to collect a debt (CIV 1788.16). -/
structure Case where
  /-- P01: the communication was sent with respect to attempted collection of a covered debt. -/
  attemptedCollectionOfCoveredDebt : Bool := false
  /-- P01: the sender is a debt collector, a creditor, or an attorney. -/
  senderIsCollectorCreditorOrAttorney : Bool := false
  /-- P01: the communication simulates legal or judicial process. -/
  simulatesLegalOrJudicialProcess : Bool := false
  /-- P01: the communication gives the appearance of being authorized, issued, or approved by a governmental agency or an attorney. -/
  appearsAuthorizedByAgencyOrAttorney : Bool := false
  /-- P01: the communication actually was authorized, issued, or approved by that governmental agency or attorney (the "when it is not" condition). -/
  actuallyAuthorizedByAgencyOrAttorney : Bool := false
  deriving DecidableEq, Repr

/-- True if sending the communication is unlawful under P01 (and so a misdemeanor under P02). Does not cover other laws. -/
-- "It is unlawful, with respect to attempted collection of a covered debt, for a debt collector,
-- creditor, or an attorney to send a communication that simulates legal or judicial process or that
-- gives the appearance of being authorized, issued, or approved by a governmental agency or attorney
-- when it is not."
-- Reading: "when it is not" attaches only to the appearance limb; simulation alone is enough.
def isViolation (c : Case) : Bool :=
  c.attemptedCollectionOfCoveredDebt && c.senderIsCollectorCreditorOrAttorney &&
    (c.simulatesLegalOrJudicialProcess ||
      (c.appearsAuthorizedByAgencyOrAttorney && !c.actuallyAuthorizedByAgencyOrAttorney))

/-- Maximum county jail term in months for a violation (P02); 0 if there is no violation. Does not cover whether a court actually imposes it. -/
-- "a misdemeanor punishable by imprisonment in the county jail not exceeding six months"
def maxJailMonths (c : Case) : Nat :=
  if isViolation c then 6 else 0

/-- Maximum fine in cents for a violation (P02); 0 if there is no violation. Jail and fine may be combined; this is only the fine limit. -/
-- "or by a fine not exceeding two thousand five hundred dollars ($2,500) or by both."
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 250000 else 0

#guard isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } = true
#guard isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true } = true
#guard isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true, actuallyAuthorizedByAgencyOrAttorney := true } = false
#guard isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true } = false
#guard isViolation { senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } = false
#guard isViolation { attemptedCollectionOfCoveredDebt := true, simulatesLegalOrJudicialProcess := true } = false
#guard maxJailMonths { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } = 6
#guard maxFineCents { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } = 250000
#guard maxJailMonths {} = 0
#guard maxFineCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- simulates process, all elements (P01): sender collecting covered debt sends simulated legal process
#guard (isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } == true)

-- false appearance of agency approval (P01): appears authorized when it is not
#guard (isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true } == true)

-- appearance but actually authorized (P01): 'when it is not' fails; nothing simulated
#guard (isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true, actuallyAuthorizedByAgencyOrAttorney := true } == false)

-- neither simulation nor appearance (P01): no prohibited content
#guard (isViolation { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true } == false)

-- not attempted collection of covered debt (P01): only applies to attempted collection of covered debt
#guard (isViolation { senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } == false)

-- sender not collector creditor or attorney (P01): only listed senders are covered
#guard (isViolation { attemptedCollectionOfCoveredDebt := true, appearsAuthorizedByAgencyOrAttorney := true } == false)

-- jail max for violation (P01 P02): not exceeding six months
#guard (maxJailMonths { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } == 6)

-- fine max for violation (P01 P02): $2,500 = 250000 cents
#guard (maxFineCents { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } == 250000)

-- fine max for appearance violation (P01 P02): $2,500
#guard (maxFineCents { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true } == 250000)

-- jail max for appearance violation (P01 P02): six months
#guard (maxJailMonths { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true } == 6)

-- no violation no jail (P02): no violation
#guard (maxJailMonths { attemptedCollectionOfCoveredDebt := true, senderIsCollectorCreditorOrAttorney := true, appearsAuthorizedByAgencyOrAttorney := true, actuallyAuthorizedByAgencyOrAttorney := true } == 0)

-- no violation no fine (P02): no violation
#guard (maxFineCents { senderIsCollectorCreditorOrAttorney := true, simulatesLegalOrJudicialProcess := true } == 0)

-- default case no fine (P02): no violation
#guard (maxFineCents {} == 0)

end CaliforniaLaw.CIV.S1788_16
