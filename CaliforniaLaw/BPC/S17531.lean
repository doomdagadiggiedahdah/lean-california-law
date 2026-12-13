/-!
# Business and Professions Code § 17531

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 8 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** It is unlawful for any person, firm, or corporation, in any newspaper, magazine, circular, form letter or any open publication, published, distributed, or circulated in this state, including over the Internet, or on any billboard, card, label, or other advertising medium, or by means of any other advertising device, to advertise, call attention to or give publicity to the sale of any merchandise, which merchandise is secondhand or used merchandise, or which merchandise is defective in any manner, or which merchandise consists of articles or units or parts known as
“seconds,” or blemished merchandise, or which merchandise has been rejected by the manufacturer thereof as not first class, unless there is conspicuously displayed directly in connection with the name and description of that merchandise and each specified article, unit, or part thereof, a direct and unequivocal statement, phrase, or word which will clearly indicate that the merchandise or each article, unit, or part thereof so advertised is secondhand, used, defective, or consists of “seconds” or is blemished merchandise, or has been rejected by the manufacturer thereof, as the case may be.

**P02** Any violation of this section is a misdemeanor punishable by imprisonment in the county jail not exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500), or by both that imprisonment and fine.
-/

/-!
## Choices made where the text is open

- Whether the disclosure must match the specific condition (e.g. "used" for used goods) is folded into the single conspicuouslyDisclosed field; a statement of the wrong condition is left to a person.
- "Conspicuously", "directly in connection with" and "unequivocal" are for a court; they are one yes/no field.
- Jail time and the combination of jail and fine are not modelled; maxFineCents gives only the fine ceiling.
-/

/-!
## Points a checker marked as unclear or missing

- maxFineCents returns the $2,500 cap only. The jail cap of six months and the fine-plus-jail combination (P02) are not modelled, and the doc says so.
- conditionConspicuouslyDisclosed is one Bool. The facts cannot say that a disclosure exists but names the wrong condition (P01 'as the case may be'). They also cannot say it covers some specified articles, units, or parts but not all of them.
- There is no field for the actor being a person, firm, or corporation (P01). This is effectively universal, so it is unlikely to change an answer.
-/

namespace CaliforniaLaw.BPC.S17531

/-- Facts about one advertisement (BPC 17531). -/
structure Case where
  /-- The advertisement is published, distributed or circulated in California in a covered medium (newspaper, magazine, circular, form letter, open publication, Internet, billboard, card, label, other advertising device) (P01). -/
  inCoveredMedium : Bool := false
  /-- The advertisement advertises, calls attention to or gives publicity to the sale of merchandise (P01). -/
  advertisesSale : Bool := false
  /-- The merchandise is secondhand or used (P01). -/
  isSecondhandOrUsed : Bool := false
  /-- The merchandise is defective in any manner (P01). -/
  isDefective : Bool := false
  /-- The merchandise consists of "seconds" or is blemished (P01). -/
  isSecondsOrBlemished : Bool := false
  /-- The merchandise was rejected by the manufacturer as not first class (P01). -/
  isRejectedByManufacturer : Bool := false
  /-- A direct and unequivocal statement of the merchandise's condition is conspicuously displayed directly in connection with the name and description of the merchandise and each specified article, unit or part (P01). -/
  conditionConspicuouslyDisclosed : Bool := false
  deriving DecidableEq, Repr

/- "It is unlawful for any person ... in any newspaper, magazine, ... or other advertising medium ... to
advertise, call attention to or give publicity to the sale of any merchandise, which merchandise is
secondhand or used merchandise, or which merchandise is defective in any manner, or which merchandise
consists of ... "seconds," or blemished merchandise, or which merchandise has been rejected by the
manufacturer thereof as not first class, unless there is conspicuously displayed directly in connection
with the name and description of that merchandise ... a direct and unequivocal statement ..."
The "or"s among the conditions mean any one suffices; "unless" attaches to the whole prohibition. -/
/-- Whether the advertisement violates the section (P01): it is an advertisement of sale in a covered medium of merchandise in at least one listed condition, without the required conspicuous disclosure. Does NOT cover whether anyone is prosecuted or convicted. -/
def isUnlawful (c : Case) : Bool :=
  c.inCoveredMedium && c.advertisesSale &&
    (c.isSecondhandOrUsed || c.isDefective || c.isSecondsOrBlemished || c.isRejectedByManufacturer) &&
    !c.conditionConspicuouslyDisclosed

/- "Any violation of this section is a misdemeanor punishable by imprisonment in the county jail not
exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500), or by both."
-/
/-- The maximum fine in cents that can be imposed for a violation (P02): 250000 if the advertisement is unlawful, otherwise 0. Does NOT cover jail time (up to six months) or fine and jail together. -/
def maxFineCents (c : Case) : Nat :=
  if isUnlawful c then 250000 else 0

#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, isSecondhandOrUsed := true } == true
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, isDefective := true } == true
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, isSecondsOrBlemished := true } == true
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, isRejectedByManufacturer := true } == true
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true, isSecondhandOrUsed := true, conditionConspicuouslyDisclosed := true } == false
#guard isUnlawful { inCoveredMedium := true, advertisesSale := true } == false
#guard isUnlawful { advertisesSale := true, isDefective := true } == false
#guard isUnlawful { inCoveredMedium := true, isDefective := true } == false
#guard maxFineCents { inCoveredMedium := true, advertisesSale := true, isDefective := true } == 250000
#guard maxFineCents { inCoveredMedium := true, advertisesSale := true, isDefective := true, conditionConspicuouslyDisclosed := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- used, undisclosed (P01): used merchandise without disclosure
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isSecondhandOrUsed := true } == true)

-- defective, undisclosed (P01): defective merchandise without disclosure
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isDefective := true } == true)

-- seconds, undisclosed (P01): seconds or blemished
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isSecondsOrBlemished := true } == true)

-- rejected by manufacturer, undisclosed (P01): rejected as not first class
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isRejectedByManufacturer := true } == true)

-- used, disclosed (P01): required disclosure made
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isSecondhandOrUsed := true, conditionConspicuouslyDisclosed := true } == false)

-- new first-class goods (P01): no listed condition
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true } == false)

-- not in covered medium (P01): not a covered publication or device
#guard (isUnlawful { advertisesSale := true, isSecondhandOrUsed := true } == false)

-- not advertising sale (P01): must advertise sale
#guard (isUnlawful { inCoveredMedium := true, isDefective := true } == false)

-- several conditions undisclosed (P01): any listed condition suffices
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isDefective := true, isSecondsOrBlemished := true } == true)

-- several conditions disclosed (P01): disclosed
#guard (isUnlawful { inCoveredMedium := true, advertisesSale := true, isDefective := true, isRejectedByManufacturer := true, conditionConspicuouslyDisclosed := true } == false)

-- fine for violation (P02): $2,500 = 250000 cents
#guard (maxFineCents { inCoveredMedium := true, advertisesSale := true, isSecondhandOrUsed := true } == 250000)

-- fine for defective violation (P02): $2,500
#guard (maxFineCents { inCoveredMedium := true, advertisesSale := true, isDefective := true } == 250000)

-- no fine when disclosed (P02): not unlawful
#guard (maxFineCents { inCoveredMedium := true, advertisesSale := true, isSecondhandOrUsed := true, conditionConspicuouslyDisclosed := true } == 0)

-- no fine for new goods (P02): not unlawful
#guard (maxFineCents { inCoveredMedium := true, advertisesSale := true } == 0)

-- fine not 1 cent over (P02): cap is exactly 250000
#guard (maxFineCents { inCoveredMedium := true, advertisesSale := true, isRejectedByManufacturer := true } != 250001)

-- disclosure only, nothing else (P01): no advertisement
#guard (isUnlawful { conditionConspicuouslyDisclosed := true } == false)

end CaliforniaLaw.BPC.S17531
