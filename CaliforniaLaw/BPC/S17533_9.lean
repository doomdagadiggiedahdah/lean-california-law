/-!
# Business and Professions Code § 17533.9

Status: **passed**

## The law

Stats. 2010, Ch. 178, Sec. 14 (SB 1115, 2009-10 session). In force from 2012-01-01.

**P01** It shall be unlawful for any person, firm, corporation, or association, in any newspaper, magazine, circular, form letter, or open publication, published, distributed, or circulated in this state, including over the Internet, or on any billboard, card, label, or other advertising medium, or by means of any other advertising device, to advertise the sale of tear gas, tear gas devices, and tear gas weapons, as defined in Sections 17240 and 17250 of the Penal
Code, unless there is conspicuously displayed or stated in connection with the name and description of that tear gas, or those tear gas weapons or devices, a direct and unequivocal statement that will clearly indicate that possession or transportation of tear gas and tear gas weapons or devices is prohibited by law unless specifically exempted or permitted pursuant to the authority contained in Division 11 (commencing with Section 22810) of Title 3 of Part 6 of the Penal Code.
-/

/-!
## Choices made where the text is open

- Whether a statement is "conspicuous", "direct and unequivocal" and "clearly" indicates the prohibition is a judgment for a court; the header gives them as yes/no facts and I require both to be true.
- The tear gas definitions (Penal Code 17240 and 17250) are outside this section and come in as one yes/no fact.
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'published, distributed, or circulated in this state' grammatically attaches to the publication list. Billboards, cards, labels and other devices have no stated location qualifier. The code requires one combined 'covered medium in California' fact, which is a fair reading of the section's in-state scope.
- The statement must be 'in connection with the name and description' of the product. The code folds this into statementConspicuous, which is acceptable.
-/

namespace CaliforniaLaw.BPC.S17533_9

/-- Facts about an advertisement for tear gas (BPC 17533.9). -/
structure Case where
  /-- P01: true if the ad advertises the sale of tear gas, tear gas devices or tear gas weapons as defined in Penal Code 17240 and 17250 (defined elsewhere; one yes/no). -/
  advertisesTearGasSale : Bool := false
  /-- P01: true if the ad is in a newspaper, magazine, circular, form letter, open publication, billboard, card, label, other advertising medium or device, including the Internet, published, distributed or circulated in California. -/
  inCoveredMediumInCalifornia : Bool := false
  /-- P01: true if a statement is displayed or stated in connection with the name and description of the item, and it is conspicuous. -/
  statementConspicuous : Bool := false
  /-- P01: true if the statement is direct and unequivocal and clearly indicates that possession or transportation of tear gas and tear gas weapons or devices is prohibited by law unless specifically exempted or permitted under Division 11 of Title 3 of Part 6 of the Penal Code. -/
  statementDirectAndClear : Bool := false
  deriving DecidableEq, Repr

/-- Whether the advertisement is unlawful under this section (P01). Does not cover penalties. -/
/- "It shall be unlawful ... to advertise the sale of tear gas, tear gas devices, and tear gas weapons ... unless there is conspicuously displayed or stated in connection with the name and description of that tear gas ... a direct and unequivocal statement that will clearly indicate that possession or transportation ... is prohibited by law unless specifically exempted or permitted ..."
   Unlawful when a covered ad for a sale lacks a statement that is both conspicuous and direct/clear. -/
def adUnlawful (c : Case) : Bool :=
  c.advertisesTearGasSale && c.inCoveredMediumInCalifornia &&
    !(c.statementConspicuous && c.statementDirectAndClear)

#guard adUnlawful { advertisesTearGasSale := true, inCoveredMediumInCalifornia := true } == true
#guard adUnlawful { advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementConspicuous := true, statementDirectAndClear := true } == false
#guard adUnlawful { advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementConspicuous := true } == true
#guard adUnlawful { advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementDirectAndClear := true } == true
#guard adUnlawful { inCoveredMediumInCalifornia := true } == false
#guard adUnlawful { advertisesTearGasSale := true } == false
#guard adUnlawful {} == false
#guard adUnlawful { advertisesTearGasSale := true, statementConspicuous := true, statementDirectAndClear := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no statement (P01): required statement missing
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementConspicuous := false, statementDirectAndClear := false} == true)

-- full statement (P01): conspicuous, direct statement present
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementConspicuous := true, statementDirectAndClear := true} == false)

-- conspicuous but unclear (P01): statement must be direct and unequivocal
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementConspicuous := true, statementDirectAndClear := false} == true)

-- clear but not conspicuous (P01): statement must be conspicuous
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := true, statementConspicuous := false, statementDirectAndClear := true} == true)

-- not tear gas (P01): only tear gas ads covered
#guard (adUnlawful {advertisesTearGasSale := false, inCoveredMediumInCalifornia := true, statementConspicuous := false, statementDirectAndClear := false} == false)

-- not in covered medium (P01): not published in this state
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := false, statementConspicuous := false, statementDirectAndClear := false} == false)

-- neither (P01): not covered
#guard (adUnlawful {advertisesTearGasSale := false, inCoveredMediumInCalifornia := false} == false)

-- not tear gas, with statement (P01): not covered
#guard (adUnlawful {advertisesTearGasSale := false, inCoveredMediumInCalifornia := true, statementConspicuous := true, statementDirectAndClear := true} == false)

-- out of state, unclear statement (P01): not covered
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := false, statementConspicuous := true, statementDirectAndClear := false} == false)

-- out of state with full statement (P01): not covered
#guard (adUnlawful {advertisesTearGasSale := true, inCoveredMediumInCalifornia := false, statementConspicuous := true, statementDirectAndClear := true} == false)

-- defaults (P01): no tear gas ad
#guard (adUnlawful {} == false)

-- not tear gas, statement not conspicuous (P01): not covered
#guard (adUnlawful {advertisesTearGasSale := false, inCoveredMediumInCalifornia := true, statementConspicuous := false, statementDirectAndClear := true} == false)

end CaliforniaLaw.BPC.S17533_9
