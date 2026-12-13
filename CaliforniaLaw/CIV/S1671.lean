/-!
# Civil Code § 1671

Status: **passed**

## The law

Stats. 1977, Ch. 198. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) This section does not apply in any case where another statute expressly applicable to the contract prescribes the rules or standard for determining the validity of a provision in the contract liquidating the damages for the breach of the contract.

**P02** (b) Except as provided in subdivision (c), a provision in a contract liquidating the damages for the breach of the contract is valid unless the party seeking to invalidate the provision establishes that the provision was unreasonable under the circumstances existing at the time the contract was made.

**P03** (c) The validity of a liquidated damages provision shall be determined under subdivision (d) and not under subdivision (b) where the liquidated damages are sought to be recovered from either:

**P04** (1) A party to a contract for the retail purchase, or rental, by such party of personal property or services, primarily for the party’s personal, family, or household purposes; or

**P05** (2) A party to a lease of real property for use as a dwelling by the party or those dependent upon the party for support.

**P06** (d) In the cases described in subdivision (c), a provision in a contract liquidating damages for the breach of the contract is void except that the parties to such a contract may agree therein upon an amount which shall be presumed to be the amount of damage sustained by
a breach thereof, when, from the nature of the case, it would be impracticable or extremely difficult to fix the actual damage.
-/

/-!
## Choices made where the text is open

- In subdivision (d), I require both impracticability and an agreed amount stated in the contract for ValidPresumedAmount. Otherwise the provision is Void. Please confirm.
- Where (d) applies and the exception is met, I return ValidPresumedAmount without testing reasonableness. The text does not add a reasonableness test there.
- Subdivision (a) says "another statute expressly applicable". Whether a particular statute qualifies is left to the caller through the otherStatuteGovernsValidity flag.
- Ordinary (non-(c)) contract where the challenger established unreasonableness: (b) says only that the provision is then not valid; it does not use the word "void", so whether the result is `Validity.Void` is not forced by the words; left out.
-/

/-!
## Points a checker marked as unclear or missing

- the code merges 'impracticable or extremely difficult' into one Bool; equivalent since either suffices.
- the (c) fields encode only that damages are sought FROM the consumer/tenant party; if damages are sought from the other party, the user must set the fields false — the structure cannot represent the direction separately, but the field docs put the burden on the input.
-/

namespace CaliforniaLaw.CIV.S1671

/-- Result of testing a liquidated damages provision. -/
inductive Validity where
  /-- Section does not apply because another express statute sets the rules (P01). -/
  | SectionInapplicable
  /-- Provision is valid (P02). -/
  | Valid
  /-- Provision is void (P06). -/
  | Void
  /-- Subdivision (d) case: the agreed amount is valid and presumed to be the actual damage (P06). -/
  | ValidPresumedAmount
  deriving DecidableEq, Repr

/-- Facts about a contract with a liquidated damages provision (CIV 1671). -/
structure Case where
  /-- Another statute expressly applicable to the contract prescribes the rules or standard for validity of the provision (P01). -/
  otherStatuteGovernsValidity : Bool := false
  /-- Damages are sought from a party to a contract for the retail purchase or rental, by that party, of personal property or services primarily for personal, family or household purposes (P04). -/
  retailConsumerContract : Bool := false
  /-- Damages are sought from a party to a lease of real property for use as a dwelling by the party or those dependent on the party for support (P05). -/
  dwellingLease : Bool := false
  /-- The party seeking to invalidate the provision established that it was unreasonable under the circumstances existing when the contract was made (P02). Only matters for non-(c) cases. -/
  challengerEstablishedUnreasonable : Bool := false
  /-- From the nature of the case, it would be impracticable or extremely difficult to fix the actual damage (P06). -/
  impracticableToFixActualDamage : Bool := false
  /-- The contract itself states an agreed amount as the presumed amount of damage (P06). -/
  partiesAgreedAmountInContract : Bool := false
  deriving DecidableEq, Repr

/-- Validity of the liquidated damages provision under this section. Does NOT cover the amount recoverable or other defenses. -/
-- (a) "This section does not apply in any case where another statute expressly applicable to
-- the contract prescribes the rules or standard for determining the validity of a provision..."
-- (b) "Except as provided in subdivision (c), a provision ... is valid unless the party seeking
-- to invalidate the provision establishes that the provision was unreasonable under the
-- circumstances existing at the time the contract was made."
-- (c) "The validity ... shall be determined under subdivision (d) and not under subdivision (b)
-- where the liquidated damages are sought to be recovered from either: (1) retail ... or
-- (2) a party to a lease of real property for use as a dwelling..."
-- (d) "... is void except that the parties ... may agree therein upon an amount which shall be
-- presumed to be the amount of damage sustained by a breach thereof, when, from the nature of
-- the case, it would be impracticable or extremely difficult to fix the actual damage."
-- Reading: the (d) exception needs BOTH an agreed amount in the contract AND impracticability.
def provisionValidity (c : Case) : Validity :=
  if c.otherStatuteGovernsValidity then Validity.SectionInapplicable
  else if c.retailConsumerContract || c.dwellingLease then
    if c.impracticableToFixActualDamage && c.partiesAgreedAmountInContract
    then Validity.ValidPresumedAmount else Validity.Void
  else if c.challengerEstablishedUnreasonable then Validity.Void
  else Validity.Valid

#guard provisionValidity {} == Validity.Valid
#guard provisionValidity { challengerEstablishedUnreasonable := true } == Validity.Void
#guard provisionValidity { otherStatuteGovernsValidity := true } == Validity.SectionInapplicable
#guard provisionValidity { otherStatuteGovernsValidity := true, retailConsumerContract := true } == Validity.SectionInapplicable
#guard provisionValidity { retailConsumerContract := true } == Validity.Void
#guard provisionValidity { dwellingLease := true } == Validity.Void
#guard provisionValidity { retailConsumerContract := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true } == Validity.ValidPresumedAmount
#guard provisionValidity { dwellingLease := true, impracticableToFixActualDamage := true } == Validity.Void
#guard provisionValidity { dwellingLease := true, partiesAgreedAmountInContract := true } == Validity.Void
#guard provisionValidity { dwellingLease := true, challengerEstablishedUnreasonable := true } == Validity.Void
#guard provisionValidity { impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true } == Validity.Valid

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other statute governs (P01): section does not apply
#guard (provisionValidity {otherStatuteGovernsValidity := true} == Validity.SectionInapplicable)

-- other statute governs, dwelling lease (P01 P05): (a) excludes the whole section
#guard (provisionValidity {otherStatuteGovernsValidity := true, dwellingLease := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true} == Validity.SectionInapplicable)

-- other statute governs, retail, challenger proved unreasonable (P01): (a) excludes the whole section
#guard (provisionValidity {otherStatuteGovernsValidity := true, retailConsumerContract := true, challengerEstablishedUnreasonable := true} == Validity.SectionInapplicable)

-- ordinary contract, not challenged successfully (P02): valid unless challenger establishes unreasonableness
#guard (provisionValidity {} == Validity.Valid)

-- ordinary contract, (d) facts present, not established unreasonable (P02): (b) governs, not (d)
#guard (provisionValidity {impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true} == Validity.Valid)

-- retail, impracticable and agreed amount (P03 P04 P06): (d) exception met
#guard (provisionValidity {retailConsumerContract := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true} == Validity.ValidPresumedAmount)

-- retail, impracticable but no agreed amount (P04 P06): void unless parties agreed an amount
#guard (provisionValidity {retailConsumerContract := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := false} == Validity.Void)

-- retail, agreed amount but damage not hard to fix (P04 P06): exception needs impracticability
#guard (provisionValidity {retailConsumerContract := true, impracticableToFixActualDamage := false, partiesAgreedAmountInContract := true} == Validity.Void)

-- retail, nothing more (P04 P06): (b) does not apply; void under (d)
#guard (provisionValidity {retailConsumerContract := true} == Validity.Void)

-- dwelling lease, both (d) conditions (P05 P06): (d) exception met
#guard (provisionValidity {dwellingLease := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true} == Validity.ValidPresumedAmount)

-- dwelling lease, neither (P05 P06): void under (d)
#guard (provisionValidity {dwellingLease := true} == Validity.Void)

-- retail, challenger proved unreasonable, (d) met (P03 P06): (d) not (b) governs (c) cases
#guard (provisionValidity {retailConsumerContract := true, challengerEstablishedUnreasonable := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true} == Validity.ValidPresumedAmount)

-- retail and dwelling both, (d) met (P04 P05 P06): (c) case, exception met
#guard (provisionValidity {retailConsumerContract := true, dwellingLease := true, impracticableToFixActualDamage := true, partiesAgreedAmountInContract := true} == Validity.ValidPresumedAmount)

-- dwelling lease, only impracticable (P05 P06): no agreed amount
#guard (provisionValidity {dwellingLease := true, impracticableToFixActualDamage := true} == Validity.Void)

end CaliforniaLaw.CIV.S1671
