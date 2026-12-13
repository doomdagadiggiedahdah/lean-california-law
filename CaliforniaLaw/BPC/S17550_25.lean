/-!
# Business and Professions Code § 17550.25

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 2 (AB 918, 1993-94 session). In force from 1996-01-01.

**P01** (a) All sellers of travel who are participants shall comply with Article 2.7 (commencing with Section 17550.35) prior to engaging in those sales.

**P02** (b) Any seller of travel that is not a participant who is doing business with persons located in California shall make a clear and conspicuous disclosure, both orally and in writing, that the seller of travel is not a participant in the Travel Consumer Restitution Fund.

**P03** Any seller of travel doing business from any location in
California with persons located outside California shall make a clear and conspicuous disclosure, both orally and in writing, that the transaction is not covered by the Travel Consumer Restitution Fund.

**P04** Any seller of travel required by the provisions of this article to have a trust account or bond shall make a clear and conspicuous disclosure of the existence of the trust account or of the issuer and amount of the bond.
-/

/-!
## Choices made where the text is open

- P03 does not say whether it applies only to non-participants. I apply it to any seller doing business from California with persons outside California, participant or not.
- P01: I read "shall comply prior to engaging in those sales" as a duty on every participant; the compliance itself is in another article and not modelled.
- P02 and P03 can both apply to one seller; I treat them as independent duties.
- "Orally and in writing" and "clear and conspicuous" are not modelled; the rules only say whether a disclosure is required.
-/

/-!
## Points a checker marked as unclear or missing

- P03 applies to every seller, participant or not, doing business from California with persons outside it. The code follows the plain words.
- how the disclosures are made (clear and conspicuous, oral and written) is not modelled. Only whether each duty applies is modelled.
-/

namespace CaliforniaLaw.BPC.S17550_25

/-- Facts about one seller of travel. -/
structure Case where
  /-- The seller is a participant in the Travel Consumer Restitution Fund (P01, P02). -/
  isParticipant : Bool := false
  /-- The seller does business with persons located in California (P02). -/
  doesBusinessWithPersonsInCalifornia : Bool := false
  /-- The seller does business from a location in California with persons located outside California (P03). -/
  doesBusinessFromCaliforniaWithPersonsOutside : Bool := false
  /-- The seller is required by this article to have a trust account or bond (P04). -/
  requiredToHaveTrustAccountOrBond : Bool := false
  deriving DecidableEq, Repr

/-- Must the seller comply with Article 2.7 (Section 17550.35 on) before engaging in sales? (P01). -/
/- "(a) All sellers of travel who are participants shall comply with Article 2.7 (commencing with Section
   17550.35) prior to engaging in those sales." -/
def mustComplyWithArticle2_7 (c : Case) : Bool :=
  c.isParticipant

/-- Must the seller disclose, orally and in writing, that it is not a Fund participant? (P02). -/
/- "(b) Any seller of travel that is not a participant who is doing business with persons located in California
   shall make a clear and conspicuous disclosure, both orally and in writing, that the seller of travel is not
   a participant in the Travel Consumer Restitution Fund." -/
def mustDiscloseNotParticipant (c : Case) : Bool :=
  !c.isParticipant && c.doesBusinessWithPersonsInCalifornia

/-- Must the seller disclose, orally and in writing, that the transaction is not covered by the Fund? (P03). -/
/- "Any seller of travel doing business from any location in California with persons located outside California
   shall make a clear and conspicuous disclosure, both orally and in writing, that the transaction is not covered
   by the Travel Consumer Restitution Fund." Not limited to non-participants (see the open points above). -/
def mustDiscloseNotCovered (c : Case) : Bool :=
  c.doesBusinessFromCaliforniaWithPersonsOutside

/-- Must the seller disclose the trust account's existence or the bond's issuer and amount? (P04). -/
/- "Any seller of travel required by the provisions of this article to have a trust account or bond shall make a
   clear and conspicuous disclosure of the existence of the trust account or of the issuer and amount of the bond." -/
def mustDiscloseTrustOrBond (c : Case) : Bool :=
  c.requiredToHaveTrustAccountOrBond

#guard mustComplyWithArticle2_7 { isParticipant := true } = true
#guard mustComplyWithArticle2_7 {} = false
#guard mustDiscloseNotParticipant { doesBusinessWithPersonsInCalifornia := true } = true
#guard mustDiscloseNotParticipant { doesBusinessWithPersonsInCalifornia := true, isParticipant := true } = false
#guard mustDiscloseNotParticipant {} = false
#guard mustDiscloseNotParticipant { isParticipant := false } = false
#guard mustDiscloseNotCovered { doesBusinessFromCaliforniaWithPersonsOutside := true } = true
#guard mustDiscloseNotCovered { doesBusinessFromCaliforniaWithPersonsOutside := true, isParticipant := true } = true
#guard mustDiscloseNotCovered {} = false
#guard mustDiscloseTrustOrBond { requiredToHaveTrustAccountOrBond := true } = true
#guard mustDiscloseTrustOrBond {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- participant must comply with 2.7 (P01): all participants shall comply
#guard (mustComplyWithArticle2_7 {isParticipant := true} == true)

-- non-participant need not comply (P01): P01 applies only to participants
#guard (mustComplyWithArticle2_7 {doesBusinessWithPersonsInCalifornia := true, requiredToHaveTrustAccountOrBond := true} == false)

-- participant with all other facts (P01): participant
#guard (mustComplyWithArticle2_7 {isParticipant := true, doesBusinessWithPersonsInCalifornia := true, doesBusinessFromCaliforniaWithPersonsOutside := true, requiredToHaveTrustAccountOrBond := true} == true)

-- non-participant dealing with Californians (P02): not participant and doing business with persons in California
#guard (mustDiscloseNotParticipant {doesBusinessWithPersonsInCalifornia := true} == true)

-- participant dealing with Californians (P02): only non-participants
#guard (mustDiscloseNotParticipant {isParticipant := true, doesBusinessWithPersonsInCalifornia := true} == false)

-- non-participant not dealing with Californians (P02): no business with persons located in California
#guard (mustDiscloseNotParticipant {doesBusinessFromCaliforniaWithPersonsOutside := true} == false)

-- non-participant nothing (P02): no business with persons in California
#guard (mustDiscloseNotParticipant {} == false)

-- from California to outsiders (P03): any seller doing business from California with persons outside
#guard (mustDiscloseNotCovered {doesBusinessFromCaliforniaWithPersonsOutside := true} == true)

-- participant from California to outsiders (P03): P03 says any seller of travel, participant or not
#guard (mustDiscloseNotCovered {isParticipant := true, doesBusinessFromCaliforniaWithPersonsOutside := true} == true)

-- only Californian customers (P03): no business with persons outside California
#guard (mustDiscloseNotCovered {doesBusinessWithPersonsInCalifornia := true} == false)

-- trust account or bond required (P04): required to have trust account or bond
#guard (mustDiscloseTrustOrBond {requiredToHaveTrustAccountOrBond := true} == true)

-- participant required to have bond (P04): any seller so required
#guard (mustDiscloseTrustOrBond {isParticipant := true, requiredToHaveTrustAccountOrBond := true} == true)

-- not required to have trust/bond (P04): not required by the article
#guard (mustDiscloseTrustOrBond {doesBusinessWithPersonsInCalifornia := true, doesBusinessFromCaliforniaWithPersonsOutside := true} == false)

-- non-participant with both kinds of customers (P02 P03): both disclosures required
#guard (mustDiscloseNotParticipant {doesBusinessWithPersonsInCalifornia := true, doesBusinessFromCaliforniaWithPersonsOutside := true} && mustDiscloseNotCovered {doesBusinessWithPersonsInCalifornia := true, doesBusinessFromCaliforniaWithPersonsOutside := true})

end CaliforniaLaw.BPC.S17550_25
