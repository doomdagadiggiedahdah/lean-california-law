/-!
# Commercial Code § 8501

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) “Securities account” means an account to which a financial asset is or may be credited in accordance with an agreement under which the person maintaining the account undertakes to treat the person for whom the account is maintained as entitled to exercise the rights that comprise the financial asset.

**P02** (b) Except as otherwise provided in subdivisions (d) and (e), a person acquires a security entitlement if a securities intermediary does any of the following:

**P03** (1) Indicates by book entry that a financial asset has been credited to the person’s securities account.

**P04** (2) Receives a financial asset from the person or acquires a financial asset for the person and, in either case, accepts it for credit to the person’s securities account.

**P05** (3) Becomes obligated under other law, regulation, or rule to credit a financial asset to the person’s securities account.

**P06** (c) If a condition of subdivision (b) has been met, a person has a security entitlement even though the securities intermediary does not itself hold the financial asset.

**P07** (d) If a securities intermediary holds a financial asset for another person, and the financial asset is registered in the name of, payable to the order of, or specially endorsed to the other person, and has not been endorsed to the securities intermediary or in blank, the other person is treated as holding the financial asset directly rather than as having a security entitlement with respect to the financial asset.

**P08** (e) Issuance of a security is not establishment of a security entitlement.
-/

/-!
## Choices made where the text is open

- Whether the account must be a securities account (P01) for a (b) event to create an entitlement: read as yes, because (b) says "the person's securities account".
- (d) applies when the asset is registered in the person's name AND has not been endorsed to the intermediary or in blank; read as both needed for the person to be treated as holding directly.
- P06 says the intermediary's own holding is irrelevant; the field intermediaryHoldsAsset is deliberately ignored.
-/

/-!
## Points a checker marked as unclear or missing

- The model requires isSecuritiesAccount, reading the P01 definition into 'the person's securities account' in P03-P05. That is a fair reading.
- P04's 'receives or acquires AND accepts for credit' is a single pre-combined Bool (receivedAndAcceptedForCredit). A case of receipt without acceptance cannot be stated separately, though it is correctly not an entitlement.
- P07's three alternatives (registered in the name, payable to the order, specially endorsed) and 'held for the other person' are merged into one Bool, so the facts cannot test them individually.
-/

namespace CaliforniaLaw.COM.S8501

/-- Facts about whether one person acquired a security entitlement in one financial asset. -/
structure Case where
  /-- The account is a securities account: a financial asset is or may be credited to it
      under an agreement by which the intermediary treats the account holder as entitled
      to exercise the rights comprising the financial asset (P01). -/
  isSecuritiesAccount : Bool := false
  /-- The securities intermediary indicated by book entry that the financial asset was
      credited to the person's securities account (P03). -/
  bookEntryCredit : Bool := false
  /-- The intermediary received the financial asset from the person, or acquired it for
      the person, and accepted it for credit to the person's securities account (P04). -/
  receivedAndAcceptedForCredit : Bool := false
  /-- The intermediary became obligated under other law, regulation or rule to credit the
      financial asset to the person's securities account (P05). -/
  obligatedToCredit : Bool := false
  /-- The intermediary itself holds the financial asset. Does not change the answer (P06). -/
  intermediaryHoldsAsset : Bool := false
  /-- The intermediary holds the financial asset for the person, and it is registered in
      the person's name, payable to the person's order, or specially endorsed to the
      person (P07). -/
  heldForPersonAndInPersonsName : Bool := false
  /-- The asset has been endorsed to the intermediary or in blank (P07). -/
  endorsedToIntermediaryOrBlank : Bool := false
  /-- The only event is the issuance of a security (P08). -/
  onlyIssuanceOfSecurity : Bool := false
  deriving DecidableEq, Repr

/-- True if the person acquires a security entitlement under this section (P02-P08).
    It does not cover the rights that follow from having one. -/
-- (a) "Securities account" means an account to which a financial asset is or may be
-- credited ... (b) "Except as otherwise provided in subdivisions (d) and (e), a person
-- acquires a security entitlement if a securities intermediary does any of the
-- following: (1) Indicates by book entry that a financial asset has been credited to
-- the person's securities account. (2) Receives a financial asset from the person or
-- acquires a financial asset for the person and, in either case, accepts it for credit
-- to the person's securities account. (3) Becomes obligated under other law,
-- regulation, or rule to credit a financial asset to the person's securities account."
-- (c) "... a person has a security entitlement even though the securities intermediary
-- does not itself hold the financial asset." (so intermediaryHoldsAsset is ignored)
-- (d) "... the other person is treated as holding the financial asset directly rather
-- than as having a security entitlement" (registered in the person's name AND not
-- endorsed to the intermediary or in blank).
-- (e) "Issuance of a security is not establishment of a security entitlement."
-- Reading: the account must be a securities account, since (b) speaks of "the person's
-- securities account". Any one of the three events suffices ("any of").
def acquiresSecurityEntitlement (c : Case) : Bool :=
  let eventHappened := c.bookEntryCredit || c.receivedAndAcceptedForCredit || c.obligatedToCredit
  let heldDirectly := c.heldForPersonAndInPersonsName && !c.endorsedToIntermediaryOrBlank
  c.isSecuritiesAccount && eventHappened && !heldDirectly && !c.onlyIssuanceOfSecurity

#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, bookEntryCredit := true } = true
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, receivedAndAcceptedForCredit := true } = true
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, obligatedToCredit := true } = true
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true } = false
#guard acquiresSecurityEntitlement { bookEntryCredit := true } = false
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, bookEntryCredit := true, intermediaryHoldsAsset := true } = true
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, bookEntryCredit := true, heldForPersonAndInPersonsName := true } = false
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, bookEntryCredit := true, heldForPersonAndInPersonsName := true, endorsedToIntermediaryOrBlank := true } = true
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, bookEntryCredit := true, onlyIssuanceOfSecurity := true } = false
#guard acquiresSecurityEntitlement { isSecuritiesAccount := true, bookEntryCredit := true, endorsedToIntermediaryOrBlank := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P02): no condition of (b) met
#guard (acquiresSecurityEntitlement {} == false)

-- book entry credit (P02 P03): (b)(1)
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, intermediaryHoldsAsset := true} == true)

-- received and accepted for credit (P02 P04): (b)(2)
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, receivedAndAcceptedForCredit := true, intermediaryHoldsAsset := true} == true)

-- obligated to credit (P02 P05): (b)(3)
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, obligatedToCredit := true, intermediaryHoldsAsset := true} == true)

-- book entry, intermediary does not hold asset (P03 P06): entitlement even though intermediary does not itself hold the asset
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, intermediaryHoldsAsset := false} == true)

-- obligated, intermediary does not hold asset (P05 P06): (c)
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, obligatedToCredit := true, intermediaryHoldsAsset := false} == true)

-- credited to an account that is not a securities account (P01 P03): (b) requires crediting to the person's securities account
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := false, bookEntryCredit := true} == false)

-- securities account but no (b) event (P02): no condition of (b) met
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, intermediaryHoldsAsset := true} == false)

-- registered in person's name, not endorsed (P02 P07): person holds directly, not a security entitlement
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, intermediaryHoldsAsset := true, heldForPersonAndInPersonsName := true, endorsedToIntermediaryOrBlank := false} == false)

-- registered in person's name but endorsed in blank (P03 P07): (d) exception needs no endorsement to intermediary or in blank
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, intermediaryHoldsAsset := true, heldForPersonAndInPersonsName := true, endorsedToIntermediaryOrBlank := true} == true)

-- obligated, in person's name, not endorsed (P05 P07): (d) overrides (b)
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, obligatedToCredit := true, heldForPersonAndInPersonsName := true, endorsedToIntermediaryOrBlank := false} == false)

-- endorsed in blank, not in person's name (P03 P07): (d) not met
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, heldForPersonAndInPersonsName := false, endorsedToIntermediaryOrBlank := true} == true)

-- only issuance of a security (P08): issuance is not establishment of an entitlement
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, onlyIssuanceOfSecurity := true} == false)

-- issuance flagged with book entry (P02 P08): (b) is subject to (e)
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, onlyIssuanceOfSecurity := true} == false)

-- all three (b) events (P03 P04 P05): any one suffices
#guard (acquiresSecurityEntitlement {isSecuritiesAccount := true, bookEntryCredit := true, receivedAndAcceptedForCredit := true, obligatedToCredit := true} == true)

end CaliforniaLaw.COM.S8501
