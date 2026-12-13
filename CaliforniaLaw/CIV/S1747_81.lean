/-!
# Civil Code § 1747.81

Status: **passed**

## The law

Stats. 1974, Ch. 1252. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) If a card issuer has determined in the normal course of business that it will issue a card to a married woman, the card shall be issued bearing either the maiden name or married name of the woman, as the woman may direct.

**P02** (b) Card issuers may require that a married woman requesting a card in her maiden name open a new account in that name.
-/

/-!
## Choices made where the text is open

- P02 "requesting a card in her maiden name" is read as directing the maiden name; it does not require that the issuer has decided to issue the card.
- If she gives no direction, the rule returns NameChoice.none; the text does not say which name the issuer then uses.
- "Determined in the normal course of business" is a yes/no fact; whether the issuer's refusal could itself be challenged is not addressed.
- P02 says "may require": the rule says the issuer is allowed (1), not that the issuer does require it.
-/

/-!
## Points a checker marked as unclear or missing

- when she gives no direction, the code returns none (no requirement). The section is silent on that case, so this is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1747_81

/-- Which name the woman directs be put on the card (P01). -/
inductive NameChoice where
  /-- She has given no direction. -/
  | none
  /-- Maiden name. -/
  | maiden
  /-- Married name. -/
  | married
  deriving DecidableEq, Repr

/-- Facts about a card request (CIV 1747.81). -/
structure Case where
  /-- The applicant is a married woman (P01). -/
  marriedWoman : Bool := false
  /-- The card issuer has determined in the normal course of business that it will issue her a card (P01). -/
  issuerWillIssueCard : Bool := false
  /-- The name she directs on the card (P01). -/
  directedName : NameChoice := NameChoice.none
  deriving DecidableEq, Repr

/-- The name the card must bear: the directed name if she is a married woman and the issuer will issue a card; otherwise NameChoice.none (no requirement from this section). -/
-- "If a card issuer has determined in the normal course of business that it will issue a card
-- to a married woman, the card shall be issued bearing either the maiden name or married name
-- of the woman, as the woman may direct."
def requiredCardName (c : Case) : NameChoice :=
  if c.marriedWoman && c.issuerWillIssueCard then c.directedName else NameChoice.none

/-- 1 if the issuer may require her to open a new account in her maiden name (P02): she is a married woman requesting a card in her maiden name; else 0. -/
-- "Card issuers may require that a married woman requesting a card in her maiden name open a
-- new account in that name."
-- Reading: married woman and she directs the maiden name. Whether the issuer will issue is
-- not a condition here.
def mayRequireNewAccount (c : Case) : Nat :=
  if c.marriedWoman && c.directedName == NameChoice.maiden then 1 else 0

#guard requiredCardName { marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.maiden } = NameChoice.maiden
#guard requiredCardName { marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.married } = NameChoice.married
#guard requiredCardName { marriedWoman := true, issuerWillIssueCard := true } = NameChoice.none
#guard requiredCardName { marriedWoman := false, issuerWillIssueCard := true, directedName := NameChoice.maiden } = NameChoice.none
#guard requiredCardName { marriedWoman := true, issuerWillIssueCard := false, directedName := NameChoice.maiden } = NameChoice.none
#guard mayRequireNewAccount { marriedWoman := true, directedName := NameChoice.maiden } = 1
#guard mayRequireNewAccount { marriedWoman := true, directedName := NameChoice.married } = 0
#guard mayRequireNewAccount { marriedWoman := false, directedName := NameChoice.maiden } = 0
#guard mayRequireNewAccount { marriedWoman := true } = 0
#guard mayRequireNewAccount { marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.maiden } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- married woman directs maiden (P01): card bears name as she directs
#guard (decide (requiredCardName {marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.maiden} = NameChoice.maiden))

-- married woman directs married (P01): card bears name as she directs
#guard (decide (requiredCardName {marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.married} = NameChoice.married))

-- married woman no direction (P01): no direction given
#guard (decide (requiredCardName {marriedWoman := true, issuerWillIssueCard := true} = NameChoice.none))

-- issuer not issuing (P01): rule applies only if issuer determined it will issue
#guard (decide (requiredCardName {marriedWoman := true, issuerWillIssueCard := false, directedName := NameChoice.maiden} = NameChoice.none))

-- not married woman (P01): rule applies only to married women
#guard (decide (requiredCardName {marriedWoman := false, issuerWillIssueCard := true, directedName := NameChoice.maiden} = NameChoice.none))

-- neither (P01): neither condition met
#guard (decide (requiredCardName {directedName := NameChoice.married} = NameChoice.none))

-- not married, not issuing, married name (P01): no requirement
#guard (decide (requiredCardName {marriedWoman := false, issuerWillIssueCard := false, directedName := NameChoice.married} = NameChoice.none))

-- new account maiden (P02): married woman requesting maiden name card
#guard (mayRequireNewAccount {marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.maiden} == 1)

-- new account maiden, issuer not yet decided (P02): P02 depends only on the request in maiden name
#guard (mayRequireNewAccount {marriedWoman := true, issuerWillIssueCard := false, directedName := NameChoice.maiden} == 1)

-- new account married name (P02): not requesting maiden name
#guard (mayRequireNewAccount {marriedWoman := true, issuerWillIssueCard := true, directedName := NameChoice.married} == 0)

-- new account no direction (P02): not requesting maiden name
#guard (mayRequireNewAccount {marriedWoman := true, issuerWillIssueCard := true} == 0)

-- new account not married (P02): P02 covers married women
#guard (mayRequireNewAccount {marriedWoman := false, issuerWillIssueCard := true, directedName := NameChoice.maiden} == 0)

end CaliforniaLaw.CIV.S1747_81
