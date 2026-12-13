/-!
# Labor Code § 1110

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No agreement, combination, or contract, by or between two or more persons to do or procure to be done, or not to do or procure not to be done, any act in contemplation or furtherance of any trade dispute between employers and employees in the State is criminal, if the same act committed by one person would not be punishable as a crime.

**P02** This chapter does not authorize violence, or threats thereof.
-/

/-!
## Choices made where the text is open

- P02: Do violence or threats remove the protection for the whole agreement, or only for the violent part of it? I took the plainest reading: any violence or threats means the section does not protect the agreement.
- P01: "In force" date is unknown (1937 to 1939); not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says the chapter does not authorize violence or threats. The code treats this as removing P01's protection completely, even where the same act by one person would not be a crime. Reading P02 as only denying authorization while P01 still applies is also possible; the code's choice is a fair one.
- The facts don't separate 'in contemplation or furtherance of a trade dispute' from 'between employers and employees in the State'. One flag covers both, which is acceptable.
-/

namespace CaliforniaLaw.LAB.S1110

/-- Facts about an agreement between persons in a trade dispute. -/
structure Case where
  /-- Number of persons party to the agreement, combination or contract (P01). -/
  numPersons : Nat := 2
  /-- The agreement is to do or not do an act in contemplation or furtherance of a trade dispute between employers and employees in California (P01). -/
  inTradeDispute : Bool := true
  /-- The same act, if committed by one person, would be punishable as a crime (P01). -/
  actPunishableIfByOnePerson : Bool := false
  /-- The agreement or act involves violence or threats of violence (P02). -/
  involvesViolenceOrThreats : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section makes the agreement not criminal merely because it is an agreement of several persons (true = the section protects it). Violence or threats are not authorized (P02). Does NOT cover whether the underlying act is otherwise a crime. -/
-- P01: "No agreement, combination, or contract, by or between two or more persons to do or
-- procure to be done, or not to do or procure not to be done, any act in contemplation or
-- furtherance of any trade dispute between employers and employees in the State is criminal,
-- if the same act committed by one person would not be punishable as a crime."
-- P02: "This chapter does not authorize violence, or threats thereof."
-- Plainest reading: violence or threats remove the protection entirely (see the open points above).
def notCriminalByAgreement (c : Case) : Bool :=
  decide (c.numPersons ≥ 2) && c.inTradeDispute && !c.actPunishableIfByOnePerson
    && !c.involvesViolenceOrThreats

#guard notCriminalByAgreement {} = true
#guard notCriminalByAgreement { numPersons := 2 } = true
#guard notCriminalByAgreement { numPersons := 1 } = false
#guard notCriminalByAgreement { numPersons := 0 } = false
#guard notCriminalByAgreement { numPersons := 3 } = true
#guard notCriminalByAgreement { inTradeDispute := false } = false
#guard notCriminalByAgreement { actPunishableIfByOnePerson := true } = false
#guard notCriminalByAgreement { involvesViolenceOrThreats := true } = false
#guard notCriminalByAgreement { numPersons := 5, involvesViolenceOrThreats := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two persons, trade dispute, act not a crime alone (P01): agreement of two persons in a trade dispute is not criminal if the act by one person would not be a crime
#guard (notCriminalByAgreement {} == true)

-- one person only (P01): section covers agreements by two or more persons
#guard (notCriminalByAgreement {numPersons := 1} == false)

-- zero persons (P01): below two or more persons
#guard (notCriminalByAgreement {numPersons := 0} == false)

-- three persons (P01): two or more persons
#guard (notCriminalByAgreement {numPersons := 3} == true)

-- ten persons (P01): two or more persons
#guard (notCriminalByAgreement {numPersons := 10} == true)

-- not in a trade dispute (P01): must be in contemplation or furtherance of a trade dispute
#guard (notCriminalByAgreement {inTradeDispute := false} == false)

-- not in a trade dispute, five persons (P01): trade dispute required regardless of number
#guard (notCriminalByAgreement {numPersons := 5, inTradeDispute := false} == false)

-- act punishable if done by one person (P01): protection only if the same act by one person would not be punishable
#guard (notCriminalByAgreement {actPunishableIfByOnePerson := true} == false)

-- violence involved (P02): chapter does not authorize violence or threats
#guard (notCriminalByAgreement {involvesViolenceOrThreats := true} == false)

-- violence and punishable act (P01 P02): both conditions fail
#guard (notCriminalByAgreement {involvesViolenceOrThreats := true, actPunishableIfByOnePerson := true} == false)

-- one person and punishable act (P01): neither condition met
#guard (notCriminalByAgreement {numPersons := 1, actPunishableIfByOnePerson := true} == false)

-- all conditions explicitly met (P01 P02): all requirements satisfied
#guard (notCriminalByAgreement {numPersons := 2, inTradeDispute := true, actPunishableIfByOnePerson := false, involvesViolenceOrThreats := false} == true)

end CaliforniaLaw.LAB.S1110
