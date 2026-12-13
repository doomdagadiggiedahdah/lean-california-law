/-!
# Commercial Code § 2204

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) A contract for sale of goods may be made in any manner sufficient to show agreement, including conduct by both parties which recognizes the existence of such a contract.

**P02** (2) An agreement sufficient to constitute a contract for sale may be found even though the moment of its making is undetermined.

**P03** (3) Even though one or more terms are left open a contract for sale does not fail for indefiniteness if the parties have intended to make a contract and there is a reasonably certain basis for giving an appropriate remedy.
-/

/-!
## Choices made where the text is open

- P01 says a contract "may be made in any manner sufficient to show agreement". I treat mannerShowsAgreement as required for a contract to exist. The text does not say what counts as "sufficient"; that is left to a court.
- P03 is read as a safe harbour: when terms are open, intent and a reasonably certain remedy basis are both required. The text does not say whether failing them always means no contract. I took the plainest reading, which is that it does.
- P02 is treated as having no effect on the result (an undetermined moment of making does not defeat the contract).
- Dealings that are not a sale of goods (isSaleOfGoods = false): the section only addresses contracts for sale of goods and does not say what the result is otherwise.
- Terms open, intent and remedy basis present, but nothing else shows agreement: unclear whether the parties' intent under P03 is enough to count as agreement under P01.
-/

/-!
## Points a checker marked as unclear or missing

- P03 only says the contract 'does not fail' when both conditions hold. It does not say the contract must fail when either is missing. The code returns false in that case, which is a fair reading of a function that asks whether a contract exists and does not fail for indefiniteness.
- isSaleOfGoods = false returns false. The section is silent on contracts that are not sales of goods. Returning false is a scope choice, not a contradiction.
-/

namespace CaliforniaLaw.COM.S2204

/-- Facts about a claimed contract for sale of goods. -/
structure Case where
  /-- True if the dealings are a contract for sale of goods. P01 -/
  isSaleOfGoods : Bool := true
  /-- True if the parties' conduct or other manner of dealing is sufficient to show agreement, including conduct by both parties recognizing the existence of a contract. P01 -/
  mannerShowsAgreement : Bool := false
  /-- True if the exact moment the agreement was made is undetermined. P02 -/
  momentOfMakingUndetermined : Bool := false
  /-- True if one or more terms are left open. P03 -/
  someTermsOpen : Bool := false
  /-- True if the parties intended to make a contract. P03 -/
  partiesIntendedContract : Bool := false
  /-- True if there is a reasonably certain basis for giving an appropriate remedy. P03 -/
  reasonablyCertainRemedyBasis : Bool := false
  deriving DecidableEq, Repr

/-- Whether a contract for sale exists and does not fail for indefiniteness (P01-P03). Does NOT cover statute of frauds or other validity defenses. -/
/- P01: "A contract for sale of goods may be made in any manner sufficient to show agreement,
   including conduct by both parties which recognizes the existence of such a contract."
   P02: "An agreement ... may be found even though the moment of its making is undetermined."
   (so momentOfMakingUndetermined has no effect)
   P03: "Even though one or more terms are left open a contract for sale does not fail for
   indefiniteness if the parties have intended to make a contract and there is a reasonably
   certain basis for giving an appropriate remedy." (both conditions needed only if terms open) -/
def contractExists (c : Case) : Bool :=
  c.isSaleOfGoods && c.mannerShowsAgreement &&
    (!c.someTermsOpen || (c.partiesIntendedContract && c.reasonablyCertainRemedyBasis))

#guard contractExists { mannerShowsAgreement := true } == true
#guard contractExists { mannerShowsAgreement := false } == false
#guard contractExists { mannerShowsAgreement := true, isSaleOfGoods := false } == false
#guard contractExists { mannerShowsAgreement := true, momentOfMakingUndetermined := true } == true
#guard contractExists { mannerShowsAgreement := true, someTermsOpen := true } == false
#guard contractExists { mannerShowsAgreement := true, someTermsOpen := true, partiesIntendedContract := true } == false
#guard contractExists { mannerShowsAgreement := true, someTermsOpen := true, reasonablyCertainRemedyBasis := true } == false
#guard contractExists { mannerShowsAgreement := true, someTermsOpen := true, partiesIntendedContract := true, reasonablyCertainRemedyBasis := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conduct shows agreement (P01): any manner sufficient to show agreement
#guard (contractExists {mannerShowsAgreement := true} == true)

-- nothing shows agreement (P01): no agreement shown
#guard (contractExists {mannerShowsAgreement := false} == false)

-- agreement, moment undetermined (P01 P02): undetermined moment does not defeat
#guard (contractExists {mannerShowsAgreement := true, momentOfMakingUndetermined := true} == true)

-- no agreement, moment undetermined (P01 P02): still no agreement
#guard (contractExists {mannerShowsAgreement := false, momentOfMakingUndetermined := true} == false)

-- open terms, intent and remedy basis (P01 P03): does not fail for indefiniteness
#guard (contractExists {mannerShowsAgreement := true, someTermsOpen := true, partiesIntendedContract := true, reasonablyCertainRemedyBasis := true} == true)

-- open terms, intent, no remedy basis (P01 P03): remedy basis needed
#guard (contractExists {mannerShowsAgreement := true, someTermsOpen := true, partiesIntendedContract := true, reasonablyCertainRemedyBasis := false} == false)

-- open terms, remedy basis, no intent (P01 P03): intent needed
#guard (contractExists {mannerShowsAgreement := true, someTermsOpen := true, partiesIntendedContract := false, reasonablyCertainRemedyBasis := true} == false)

-- open terms, neither (P01 P03): both conditions missing
#guard (contractExists {mannerShowsAgreement := true, someTermsOpen := true} == false)

-- no open terms, no intent/basis flags (P01 P03): P03 conditions only matter if terms are open
#guard (contractExists {mannerShowsAgreement := true, someTermsOpen := false, partiesIntendedContract := false, reasonablyCertainRemedyBasis := false} == true)

-- undetermined moment and open terms satisfied (P01 P02 P03): all conditions met
#guard (contractExists {mannerShowsAgreement := true, momentOfMakingUndetermined := true, someTermsOpen := true, partiesIntendedContract := true, reasonablyCertainRemedyBasis := true} == true)

-- undetermined moment, open terms, no basis (P01 P02 P03): fails for indefiniteness
#guard (contractExists {mannerShowsAgreement := true, momentOfMakingUndetermined := true, someTermsOpen := true, partiesIntendedContract := true, reasonablyCertainRemedyBasis := false} == false)

-- no agreement, no open terms (P01 P03): no agreement shown
#guard (contractExists {mannerShowsAgreement := false, someTermsOpen := false} == false)

end CaliforniaLaw.COM.S2204
