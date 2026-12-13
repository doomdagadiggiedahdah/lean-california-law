/-!
# Civil Code § 1747.80

Status: **passed**

## The law

Stats. 2007, Ch. 568, Sec. 14 (AB 14, 2007-08 session). In force from 2008-01-01.

**P01** (a) No card issuer shall refuse to issue a credit card to any person solely because of any characteristic listed or defined in subdivision (b) or (e) of Section 51.

**P02** (b) Any card issuer who willfully violates this section is liable for each and every offense for the actual damages, and two hundred fifty dollars ($250) in addition thereto, suffered by any person denied a credit card solely for the reasons set forth in subdivision (a).

**P03** In addition, that person may petition
the court to order the card issuer to issue him or her a credit card upon the terms, conditions, and standards as the card issuer normally utilizes in granting credit to other individuals.
-/

/-!
## Choices made where the text is open

- Does the P03 petition right require a willful violation (as read here, "that person" is the person in P02), or can any person refused solely for a Section 51 characteristic petition?
- Contents of Section 51(b) and (e) are not in this section; the header takes them as a given fact.
- Whether a person refused solely for a Section 51 characteristic but not willfully may petition: P03's "that person" may refer to a person denied solely for the reasons in (a), regardless of willfulness.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'that person may petition' — code requires a willful violation (ties 'that person' back to P02's willful-violation sentence). A reading where any solely-Section-51 refusal supports the petition is possible, but the code's reading is fair.
- P02 'each and every offense' — code treats each refusal (Denial) as a separate offense, adding actual damages + $250 per refusal; fair reading.
- The model does not distinguish different persons or card issuers; all denials are assumed to be by the issuer under consideration, which does not change the computed answers as defined.
-/

namespace CaliforniaLaw.CIV.S1747_80

/-- One refusal to issue a credit card. -/
structure Denial where
  /-- The card issuer refused to issue a credit card to the person. (P01) -/
  refused : Bool := true
  /-- The refusal was solely because of a characteristic listed or defined in Section 51(b) or (e). (P01, P02) -/
  solelyBecauseOfSection51Characteristic : Bool := false
  /-- The issuer willfully violated the section. (P02) -/
  willful : Bool := false
  /-- Actual damages suffered by the person, in cents. (P02) -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts: all refusals by a card issuer being considered. -/
structure Case where
  /-- Each refusal is a separate offense. (P02) -/
  denials : List Denial := []
  deriving DecidableEq, Repr

-- Helper. "No card issuer shall refuse to issue a credit card to any person solely because of
-- any characteristic listed or defined in subdivision (b) or (e) of Section 51." and
-- "Any card issuer who willfully violates this section ..."
def qualifies (d : Denial) : Bool :=
  d.refused && d.solelyBecauseOfSection51Characteristic && d.willful

-- "liable for each and every offense for the actual damages, and two hundred fifty dollars
-- ($250) in addition thereto, suffered by any person denied a credit card solely for the reasons
-- set forth in subdivision (a)."
/-- Total liability in cents: for each willful, solely-protected-characteristic refusal, actual damages plus $250 (25000 cents). Does NOT cover attorney fees or the court-ordered issuance. -/
def totalLiabilityCents (c : Case) : Nat :=
  (c.denials.filter qualifies).foldl (fun a d => a + d.actualDamagesCents + 25000) 0

-- "In addition, that person may petition the court to order the card issuer to issue him or her
-- a credit card upon the terms, conditions, and standards as the card issuer normally utilizes..."
-- Reading: "that person" is a person liable-to under (b), so willfulness is required.
/-- True if some denied person may petition the court to order the issuer to issue a card on the issuer's normal terms (a willful refusal solely for a Section 51 characteristic). -/
def mayPetitionForCard (c : Case) : Bool :=
  c.denials.any qualifies

#guard totalLiabilityCents {} == 0
#guard totalLiabilityCents { denials := [{ solelyBecauseOfSection51Characteristic := true, willful := true }] } == 25000
#guard totalLiabilityCents { denials := [{ solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 1 }] } == 25001
#guard totalLiabilityCents { denials := [{ solelyBecauseOfSection51Characteristic := true, willful := false, actualDamagesCents := 500 }] } == 0
#guard totalLiabilityCents { denials := [{ solelyBecauseOfSection51Characteristic := false, willful := true, actualDamagesCents := 500 }] } == 0
#guard totalLiabilityCents { denials := [{ refused := false, solelyBecauseOfSection51Characteristic := true, willful := true }] } == 0
#guard totalLiabilityCents { denials := [{ solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 100 }, { solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 200 }] } == 50300
#guard mayPetitionForCard {} == false
#guard mayPetitionForCard { denials := [{ solelyBecauseOfSection51Characteristic := true, willful := true }] } == true
#guard mayPetitionForCard { denials := [{ solelyBecauseOfSection51Characteristic := true, willful := false }] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no denials (P02): no offense
#guard (totalLiabilityCents {} == 0)

-- one willful denial, no actual damages (P01 P02): $250 in addition to actual damages of 0
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := true, willful := true}]} == 25000)

-- one willful denial, $100 damages (P01 P02): 10000 + 25000
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 10000}]} == 35000)

-- not willful (P02): liability only for willful violation
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := true, willful := false, actualDamagesCents := 10000}]} == 0)

-- not solely protected characteristic (P01 P02): must be solely because of characteristic
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := false, willful := true, actualDamagesCents := 10000}]} == 0)

-- no refusal (P01 P02): no card refused
#guard (totalLiabilityCents {denials := [{refused := false, solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 10000}]} == 0)

-- two willful denials (P02): each offense: 25100 + 25200
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 100}, {solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 200}]} == 50300)

-- one qualifying, one not (P02): only the willful one counts: 1000 + 25000
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 1000}, {solelyBecauseOfSection51Characteristic := true, willful := false, actualDamagesCents := 5000}]} == 26000)

-- three, middle not solely (P02): 25001 + 25002
#guard (totalLiabilityCents {denials := [{solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 1}, {solelyBecauseOfSection51Characteristic := false, willful := true, actualDamagesCents := 99999}, {solelyBecauseOfSection51Characteristic := true, willful := true, actualDamagesCents := 2}]} == 50003)

-- petition: qualifying denial (P03): person denied willfully and solely for the characteristic
#guard (mayPetitionForCard {denials := [{solelyBecauseOfSection51Characteristic := true, willful := true}]} == true)

-- petition: no denials (P03): nobody denied
#guard (mayPetitionForCard {} == false)

-- petition: not solely (P03): not denied solely for the reasons in (a)
#guard (mayPetitionForCard {denials := [{solelyBecauseOfSection51Characteristic := false, willful := true}]} == false)

-- petition: not refused (P03): no denial
#guard (mayPetitionForCard {denials := [{refused := false, solelyBecauseOfSection51Characteristic := true, willful := true}]} == false)

-- petition: one of several qualifies (P03): some denied person may petition
#guard (mayPetitionForCard {denials := [{solelyBecauseOfSection51Characteristic := false, willful := true}, {solelyBecauseOfSection51Characteristic := true, willful := true}]} == true)

end CaliforniaLaw.CIV.S1747_80
