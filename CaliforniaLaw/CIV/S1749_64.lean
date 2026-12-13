/-!
# Civil Code § 1749.64

Status: **passed**

## The law

Stats. 1999, Ch. 586, Sec. 1 (SB 926, 1999-00 session). In force from 2000-07-01.

**P01** Notwithstanding any other provision of law, no club card issuer shall request in a supermarket club card application, or require as a condition of obtaining a supermarket club card, that an applicant provide a driver’s license number or a social security account number.

**P02** This section shall not be construed to prohibit a club card issuer from requesting a driver’s license number or a social security account number for a supermarket club card that can also be used as identification for check cashing purposes or to debit the checking or
savings account of the cardholder.

**P03** However, no club card issuer shall, as a condition of obtaining a supermarket club card, require a cardholder to obtain a supermarket club card that can also be used as identification for check cashing purposes or to debit the checking or savings account of the cardholder.
-/

/-!
## Choices made where the text is open

- P02 only says the section does not prohibit a request for a driver's license or social security number for a check-cashing/debit card. I did not extend it to requiring the number as a condition of getting that card, so that stays a violation. Is that the right reading?
- P03: I read the exception in P02 as not touching P03; forcing a check-cashing/debit card on an applicant is always a violation.
- P01 "Notwithstanding any other provision of law": nothing else is modelled.
- A card that can also be used for check cashing or debit, where the issuer *requires* (not just requests) a DL/SSN as a condition: P02 protects only "requesting", so whether requiring stays prohibited under P01 is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 protects only 'requesting' a driver's license number or SSN for a card that also works for check cashing or account debit. The code still treats *requiring* the number as a condition of getting that kind of card as a violation. That fits the text, which pairs 'request' and 'require' in P01 but uses only 'requesting' in P02.
- requestedDlOrSsnInApplication combines DL and SSN into one fact. That is harmless here because either number triggers P01.
-/

namespace CaliforniaLaw.CIV.S1749_64

/-- One supermarket club card application / card program of a club card issuer (all of section CIV 1749.64). -/
structure Case where
  /-- The card is a supermarket club card (P01). -/
  isSupermarketClubCard : Bool := true
  /-- The issuer asked, in the application, for a driver's license number or a social security account number (P01). -/
  requestedDlOrSsnInApplication : Bool := false
  /-- The issuer required the applicant to give a driver's license number or social security account number as a condition of obtaining the card (P01). -/
  requiredDlOrSsnAsCondition : Bool := false
  /-- The card is one that can also be used as identification for check cashing or to debit the cardholder's checking or savings account (P02). -/
  cardAlsoUsableForCheckCashingOrDebit : Bool := false
  /-- The issuer required the cardholder to obtain a card with the check-cashing / account-debit function as a condition of obtaining a supermarket club card (P03). -/
  requiredCheckCashingOrDebitFeatureAsCondition : Bool := false
  deriving DecidableEq, Repr

/-- True if the issuer's conduct violates the section (P01 or P03, subject to the P02 permission for check-cashing/debit cards). Does NOT cover penalties or remedies. -/
-- Law P01: "no club card issuer shall request in a supermarket club card application, or require as a condition of obtaining a supermarket club card, that an applicant provide a driver's license number or a social security account number."
-- Law P02: "shall not be construed to prohibit a club card issuer from requesting a driver's license number or a social security account number for a supermarket club card that can also be used as identification for check cashing ..."
--   Plainest reading: P02 excuses only the REQUEST in the application; requiring it as a condition is still barred.
-- Law P03: "no club card issuer shall, as a condition of obtaining a supermarket club card, require a cardholder to obtain a supermarket club card that can also be used as identification for check cashing ..."
def violatesSection (c : Case) : Bool :=
  c.isSupermarketClubCard &&
    ((c.requestedDlOrSsnInApplication && !c.cardAlsoUsableForCheckCashingOrDebit)
      || c.requiredDlOrSsnAsCondition
      || c.requiredCheckCashingOrDebitFeatureAsCondition)

#guard !(violatesSection {})
#guard violatesSection { requestedDlOrSsnInApplication := true }
#guard violatesSection { requiredDlOrSsnAsCondition := true }
#guard !(violatesSection { requestedDlOrSsnInApplication := true, cardAlsoUsableForCheckCashingOrDebit := true })
#guard violatesSection { requiredDlOrSsnAsCondition := true, cardAlsoUsableForCheckCashingOrDebit := true }
#guard violatesSection { requiredCheckCashingOrDebitFeatureAsCondition := true }
#guard violatesSection { requiredCheckCashingOrDebitFeatureAsCondition := true, cardAlsoUsableForCheckCashingOrDebit := true }
#guard !(violatesSection { isSupermarketClubCard := false, requestedDlOrSsnInApplication := true })
#guard !(violatesSection { cardAlsoUsableForCheckCashingOrDebit := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defaults (P01): nothing requested or required
#guard (violatesSection {} == false)

-- DL/SSN requested in application (P01): no request in the application
#guard (violatesSection { requestedDlOrSsnInApplication := true } == true)

-- DL/SSN required as condition (P01): cannot require as a condition
#guard (violatesSection { requiredDlOrSsnAsCondition := true } == true)

-- both requested and required (P01): prohibited
#guard (violatesSection { requestedDlOrSsnInApplication := true, requiredDlOrSsnAsCondition := true } == true)

-- requested for check-cashing card (P01 P02): requesting permitted for check-cashing/debit card
#guard (violatesSection { requestedDlOrSsnInApplication := true, cardAlsoUsableForCheckCashingOrDebit := true } == false)

-- check-cashing card, nothing requested (P02): nothing prohibited
#guard (violatesSection { cardAlsoUsableForCheckCashingOrDebit := true } == false)

-- required check-cashing feature (P03): cannot require cardholder to obtain check-cashing card
#guard (violatesSection { requiredCheckCashingOrDebitFeatureAsCondition := true } == true)

-- required feature, card has feature (P03): P03 violation
#guard (violatesSection { cardAlsoUsableForCheckCashingOrDebit := true, requiredCheckCashingOrDebitFeatureAsCondition := true } == true)

-- required feature plus permitted DL request (P02 P03): P02 does not excuse the P03 violation
#guard (violatesSection { requestedDlOrSsnInApplication := true, cardAlsoUsableForCheckCashingOrDebit := true, requiredCheckCashingOrDebitFeatureAsCondition := true } == true)

-- not a supermarket card, DL requested (P01): section governs supermarket club cards only
#guard (violatesSection { isSupermarketClubCard := false, requestedDlOrSsnInApplication := true } == false)

-- not a supermarket card, DL required (P01): section governs supermarket club cards only
#guard (violatesSection { isSupermarketClubCard := false, requiredDlOrSsnAsCondition := true } == false)

-- not a supermarket card, feature required (P03): section governs supermarket club cards only
#guard (violatesSection { isSupermarketClubCard := false, requiredCheckCashingOrDebitFeatureAsCondition := true } == false)

end CaliforniaLaw.CIV.S1749_64
